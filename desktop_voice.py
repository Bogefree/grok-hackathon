"""Join Mira's LiveKit room from the desktop pet and report her voice to it.

Prints one JSON object per line. Playback of her voice is handled by LiveKit.
Commands on stdin: mute, unmute.
"""

from __future__ import annotations

import array
import asyncio
import json
import math
import os
import queue
import re
import secrets
import sys
import threading
import time
from pathlib import Path

import numpy as np
import sounddevice as sd
from dotenv import load_dotenv
from livekit import rtc
from livekit.api import AccessToken, VideoGrants
from livekit.protocol.agent_dispatch import RoomAgentDispatch
from livekit.protocol.room import RoomConfiguration
from livekit.rtc._proto import track_pb2
from livekit.rtc._proto.room_pb2 import TrackPublishOptions

ROOT = Path(__file__).resolve().parent
load_dotenv(ROOT / ".env.local", override=True)

AGENT_NAME = "mira"
DEPLOYMENT = "mira"


def token_for(room_name: str) -> str:
    grants = VideoGrants(room_join=True, room=room_name, can_publish=True, can_subscribe=True)
    dispatch = RoomAgentDispatch(agent_name=AGENT_NAME, deployment=DEPLOYMENT)
    return (
        AccessToken(os.environ["LIVEKIT_API_KEY"], os.environ["LIVEKIT_API_SECRET"])
        .with_identity("you")
        .with_name("You")
        .with_grants(grants)
        .with_room_config(RoomConfiguration(agents=[dispatch]))
        .to_jwt()
    )


MOVES = (
    ("aside", ("out of the way", "make some space", "make space", "in the way", "move aside", "step aside", "move over")),
    ("spin", ("spin", "twirl", "turn around", "pirouette")),
    ("dance", ("dance", "disco", "groove", "boogie")),
    ("walk", ("walk", "stroll")),
    ("sit", ("sit down", "have a seat", "sit")),
    ("wave", ("wave",)),
    ("backflip", ("backflip", "back flip", "somersault")),
    ("jump", ("jump", "hop")),
)
MOVE_SECONDS = {
    "spin": 3.4,
    "dance": 5.6,
    "walk": 6.0,
    "sit": 4.0,
    "wave": 2.6,
    "jump": 1.4,
    "backflip": 2.4,
    "aside": 2.0,
}


def requested_move(text: str) -> str:
    line = text.lower()
    for name, phrases in MOVES:
        for phrase in phrases:
            if re.search(rf"\b{re.escape(phrase)}\b", line):
                return name
    return ""


def mood_from(text: str) -> str:
    line = text.lower()
    if "?" in line:
        return "question"
    if any(word in line for word in ("haha", "love", "nice", "glad", "great", "fun")):
        return "pleased"
    if any(word in line for word in ("sorry", "oh no", "worried")):
        return "concerned"
    return "neutral"


def rms(frame: rtc.AudioFrame) -> float:
    count = frame.samples_per_channel * frame.num_channels
    raw = bytes(frame.data[: count * 2])
    if len(raw) < 2:
        return 0.0
    samples = array.array("h")
    samples.frombytes(raw[: len(raw) - (len(raw) % 2)])
    if not samples:
        return 0.0
    total = 0.0
    for sample in samples:
        value = sample / 32768.0
        total += value * value
    return math.sqrt(total / len(samples))


async def main() -> None:
    missing = [name for name in ("LIVEKIT_URL", "LIVEKIT_API_KEY", "LIVEKIT_API_SECRET") if not os.getenv(name)]
    if missing:
        print(json.dumps({"status": f"missing {', '.join(missing)}"}), flush=True)
        return

    state = {
        "mouth": 0.0,
        "state": "connecting",
        "mood": "neutral",
        "caption": "",
        "status": "connecting",
        "mic": 0.0,
        "animation": "",
    }
    move = {"name": "", "until": 0.0}

    room = rtc.Room()
    muted = {"value": False}
    playback: queue.Queue = queue.Queue(maxsize=64)

    def play_audio() -> None:
        with sd.RawOutputStream(samplerate=48000, channels=1, dtype="int16") as speaker:
            while True:
                chunk = playback.get()
                if chunk is None:
                    return
                speaker.write(chunk)

    threading.Thread(target=play_audio, daemon=True).start()

    async def pump(track: rtc.Track) -> None:
        stream = rtc.AudioStream(track, sample_rate=48000, num_channels=1)
        try:
            async for event in stream:
                level = rms(event.frame)
                state["mouth"] = state["mouth"] * 0.55 + level * 0.45
                count = event.frame.samples_per_channel * event.frame.num_channels
                payload = np.frombuffer(bytes(event.frame.data[: count * 2]), dtype=np.int16).copy()
                try:
                    playback.put_nowait(payload)
                except queue.Full:
                    pass
        finally:
            await stream.aclose()

    @room.on("track_subscribed")
    def on_track(track: rtc.Track, _publication: rtc.RemoteTrackPublication, participant: rtc.RemoteParticipant) -> None:
        if track.kind != rtc.TrackKind.KIND_AUDIO:
            return
        if participant.identity.startswith("percept-"):
            return
        asyncio.create_task(pump(track))

    @room.on("participant_attributes_changed")
    def on_attributes(_changed: dict, participant: rtc.Participant) -> None:
        if not participant.identity.startswith("agent"):
            return
        agent_state = participant.attributes.get("lk.agent.state")
        if agent_state:
            state["state"] = agent_state
            state["status"] = "live"

    @room.on("transcription_received")
    def on_transcription(segments, participant, _publication) -> None:
        if participant is None:
            return
        text = " ".join(segment.text.strip() for segment in segments if segment.text.strip())
        if not text:
            return
        if participant.identity == "you":
            found = requested_move(text)
            if found:
                move["name"] = found
                move["until"] = time.monotonic() + MOVE_SECONDS[found]
        elif participant.identity.startswith("agent"):
            state["caption"] = text
            state["mood"] = mood_from(text)

    @room.on("disconnected")
    def on_disconnected(_reason) -> None:
        state["status"] = "disconnected"
        state["state"] = "idle"

    async def report() -> None:
        while True:
            if state["mouth"] < 0.012:
                state["mouth"] = 0.0
            state["animation"] = move["name"] if time.monotonic() < move["until"] else ""
            print(json.dumps(state), flush=True)
            await asyncio.sleep(0.05)

    async def commands() -> None:
        loop = asyncio.get_running_loop()
        reader = asyncio.StreamReader()
        protocol = asyncio.StreamReaderProtocol(reader)
        await loop.connect_read_pipe(lambda: protocol, sys.stdin)
        while True:
            line = await reader.readline()
            if not line:
                return
            command = line.decode().strip()
            if command == "mute":
                muted["value"] = True
                state["status"] = "muted"
            elif command == "unmute":
                muted["value"] = False
                state["status"] = "live"

    async def accept_mic(reader: asyncio.StreamReader, source: rtc.AudioSource) -> None:
        try:
            while True:
                data = await reader.readexactly(960)
                if muted["value"]:
                    data = bytes(960)
                frame = rtc.AudioFrame(data, 48000, 1, 480)
                state["mic"] = round(rms(frame), 4)
                await source.capture_frame(frame)
        except (asyncio.IncompleteReadError, ConnectionError):
            return

    room_name = f"mira-{secrets.token_hex(3)}"
    source = rtc.AudioSource(48000, 1, queue_size_ms=200)
    try:
        async def client(reader: asyncio.StreamReader, _writer: asyncio.StreamWriter) -> None:
            await accept_mic(reader, source)

        server = await asyncio.start_server(client, "127.0.0.1", 0)
        sockets = server.sockets or []
        state["audioPort"] = sockets[0].getsockname()[1] if sockets else 0
        await room.connect(os.environ["LIVEKIT_URL"], token_for(room_name))
        track = rtc.LocalAudioTrack.create_audio_track("mic", source)
        options = TrackPublishOptions()
        options.source = track_pb2.TrackSource.SOURCE_MICROPHONE
        await room.local_participant.publish_track(track, options)
        state["status"] = "live"
        state["state"] = "listening"
        async with server:
            await asyncio.gather(report(), commands(), server.serve_forever())
    except Exception as error:
        print(json.dumps({"status": str(error), "state": "idle", "mouth": 0, "mood": "neutral", "caption": "", "audioPort": 0}), flush=True)
        raise
    finally:
        playback.put(None)
        await room.disconnect()


if __name__ == "__main__":
    asyncio.run(main())
