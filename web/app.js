import {
  Room,
  RoomEvent,
  Track,
} from "https://cdn.jsdelivr.net/npm/livekit-client@2.16.1/+esm";
import {
  compose,
  createAnalyser,
  drawMira,
  expressionFor,
  moodFromText,
  mouthShape,
} from "./mira.js";

const canvas = document.querySelector("#stage");
const ctx = canvas.getContext("2d");
const caption = document.querySelector("#caption");
const statusEl = document.querySelector("#status");
const talkButton = document.querySelector("#talk");
const screenButton = document.querySelector("#screen");

const scene = {
  agentState: "idle",
  mood: "neutral",
  moodUntil: 0,
  speakingLevel: 0,
  userLevel: 0,
  flap: 0,
  blink: false,
  nextBlink: performance.now() + 2400,
  connected: false,
};

let room = null;
let audioContext = null;
const remoteAnalysers = new Map();
let localAnalyser = null;

function resize() {
  const dpr = Math.min(2, window.devicePixelRatio || 1);
  canvas.width = Math.floor(canvas.clientWidth * dpr);
  canvas.height = Math.floor(canvas.clientHeight * dpr);
}
window.addEventListener("resize", resize);
resize();

function currentMood(now) {
  return now < scene.moodUntil ? scene.mood : "neutral";
}

function frame(now) {
  const speaking = scene.speakingLevel > 0.02;
  const userTalking = !speaking && scene.userLevel > 0.03;
  if (now > scene.nextBlink) {
    scene.blink = true;
    scene.nextBlink = now + 2800 + Math.random() * 2600;
    setTimeout(() => { scene.blink = false; }, 140);
  }
  const face = expressionFor({
    agentState: scene.agentState,
    mood: currentMood(now),
    speaking,
    userTalking,
    blink: scene.blink,
  });
  if (speaking) face.mouth = mouthShape(scene.speakingLevel, scene.flap);
  const body = speaking && scene.speakingLevel > 0.05 && scene.flap > 0.5 ? "bop" : "idle";
  const breathe = !speaking && Math.floor(now / 700) % 2 === 1 ? "bop" : body;
  return compose(speaking ? body : breathe, face);
}

function tick(now) {
  const rows = frame(now);
  drawMira(ctx, rows, canvas.width, canvas.height, {
    sparkle: scene.speakingLevel > 0.09 ? now / 700 : 0,
  });
  requestAnimationFrame(tick);
}
requestAnimationFrame(tick);

function setStatus(text) {
  statusEl.textContent = text;
}

function ensureAudio() {
  if (!audioContext) audioContext = new AudioContext();
  if (audioContext.state === "suspended") audioContext.resume();
  return audioContext;
}

function watchRemote(track, participant) {
  if (track.kind !== Track.Kind.Audio) return;
  if (String(participant.identity).startsWith("percept-")) return;
  const meter = createAnalyser(ensureAudio(), track.mediaStreamTrack);
  remoteAnalysers.set(track.sid, meter);
  track.on("ended", () => {
    meter.close();
    remoteAnalysers.delete(track.sid);
  });
}

function agentParticipant() {
  if (!room) return null;
  return [...room.remoteParticipants.values()].find((participant) =>
    String(participant.identity).startsWith("agent")
  ) ?? null;
}

function readAgentState() {
  const participant = agentParticipant();
  scene.agentState = participant?.attributes?.["lk.agent.state"] ?? (scene.connected ? "listening" : "idle");
}

async function connect() {
  talkButton.disabled = true;
  setStatus("Connecting…");
  const response = await fetch("/token");
  if (!response.ok) throw new Error(await response.text());
  const { url, token } = await response.json();
  room = new Room();
  room.on(RoomEvent.TrackSubscribed, (track, _publication, participant) => {
    if (track.kind === Track.Kind.Audio) {
      track.attach();
      watchRemote(track, participant);
    }
  });
  room.on(RoomEvent.TrackUnsubscribed, (track) => {
    track.detach();
    const meter = remoteAnalysers.get(track.sid);
    if (meter) {
      meter.close();
      remoteAnalysers.delete(track.sid);
    }
  });
  room.on(RoomEvent.ParticipantAttributesChanged, readAgentState);
  room.on(RoomEvent.ParticipantConnected, readAgentState);
  room.on(RoomEvent.TranscriptionReceived, (segments, participant) => {
    const identity = participant?.identity ?? "";
    if (!identity.startsWith("agent")) return;
    const text = segments.map((segment) => segment.text).join(" ").trim();
    if (!text) return;
    caption.textContent = text;
    scene.mood = moodFromText(text);
    scene.moodUntil = performance.now() + 4500;
  });
  room.on(RoomEvent.Disconnected, () => {
    scene.connected = false;
    scene.agentState = "idle";
    talkButton.disabled = false;
    talkButton.setAttribute("aria-pressed", "false");
    screenButton.disabled = true;
    setStatus("Disconnected.");
  });
  await room.connect(url, token);
  await room.startAudio();
  await room.localParticipant.setMicrophoneEnabled(true);
  const mic = room.localParticipant.getTrackPublication(Track.Source.Microphone);
  if (mic?.track) localAnalyser = createAnalyser(ensureAudio(), mic.track.mediaStreamTrack);
  scene.connected = true;
  readAgentState();
  screenButton.disabled = false;
  talkButton.textContent = "Listening";
  talkButton.setAttribute("aria-pressed", "true");
  setStatus("Talk. She answers out loud.");
  caption.textContent = "Mira is here.";
  sampleAudio();
}

function sampleAudio() {
  let speech = 0;
  for (const meter of remoteAnalysers.values()) speech = Math.max(speech, meter.level());
  scene.flap = scene.flap * 0.4 + Math.random() * Math.min(1, speech * 8) * 0.6;
  scene.speakingLevel = scene.speakingLevel * 0.62 + speech * 0.38;
  if (localAnalyser) {
    const heard = localAnalyser.level();
    scene.userLevel = scene.userLevel * 0.6 + heard * 0.4;
  }
  if (room) requestAnimationFrame(sampleAudio);
}

talkButton.addEventListener("click", () => {
  connect().catch((error) => {
    console.error(error);
    talkButton.disabled = false;
    setStatus(error.message || "Could not connect.");
  });
});

screenButton.addEventListener("click", async () => {
  if (!room) return;
  const publication = room.localParticipant.getTrackPublication(Track.Source.ScreenShare);
  const enabled = !publication || publication.isMuted;
  await room.localParticipant.setScreenShareEnabled(enabled);
  screenButton.setAttribute("aria-pressed", enabled ? "true" : "false");
  screenButton.textContent = enabled ? "Stop sharing" : "Share screen";
});
