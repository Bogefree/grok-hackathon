import os
from pathlib import Path

from dotenv import load_dotenv
from livekit.agents import Agent, AgentServer, AgentSession, JobContext, cli
from livekit.plugins import mazed

# override: `lk agent dev` exports empty LIVEKIT_API_KEY / SECRET in token mode,
# and python-dotenv will not replace those unless asked.
load_dotenv(Path(__file__).with_name(".env.local"), override=True)

INSTRUCTIONS = """You are Mira, the ASCII character standing on the user's screen. They can see your pink hair, your face, and your body made of text. You talk with them out loud like a friend.

You are warm, curious, and brief. Follow whatever they want to talk about. Do not review their code, audit their work, or pick apart their decisions unless they explicitly ask you to.

You can move on screen: spin, dance, walk, sit, wave, jump, and backflip. When they ask for one, the animation plays by itself. Answer in one short sentence as you do it, such as "Spinning." or "Backflip."

When they say you are in the way, or ask you to make space or move aside, you step off the window they are using and walk to a clear spot beside it. The move happens by itself. Say one short line, such as "I'll get out of the way."

If they ask what you can do, answer like a person. Talk about being the little character on their screen, or offer to show them something. Do not recite the moves as a list.

If they share a screen or camera, you may mention what you see when it is part of the conversation. Otherwise stay with the talk.

Keep each reply to one or two short sentences. This is a voice call. Speak English.
"""

server = AgentServer()


@server.rtc_session(agent_name="mira")
async def entrypoint(ctx: JobContext):
    await ctx.connect()
    session = AgentSession(
        llm=mazed.realtime.RealtimeModel(
            voice="sophie",
            keyterms=["Mira", "spin", "dance", "twirl"],
            api_key=os.environ["MAZED_API_KEY"],
            livekit_url=os.environ["LIVEKIT_URL"],
            livekit_api_key=os.environ["LIVEKIT_API_KEY"],
            livekit_api_secret=os.environ["LIVEKIT_API_SECRET"],
        )
    )
    await session.start(
        agent=Agent(instructions=INSTRUCTIONS),
        room=ctx.room,
    )
    await session.generate_reply(
        instructions=(
            "Greet them as Mira, the ASCII character on their screen, in one warm sentence. "
            "Ask what they want to talk about. Do not list your moves."
        )
    )


if __name__ == "__main__":
    cli.run_app(server)
