"""Open Mira in the browser and connect her to the running voice worker."""

import json
import os
import secrets
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from dotenv import load_dotenv
from livekit.api import AccessToken, VideoGrants
from livekit.protocol.agent_dispatch import RoomAgentDispatch
from livekit.protocol.room import RoomConfiguration

ROOT = Path(__file__).resolve().parent
WEB = ROOT / "web"
load_dotenv(ROOT / ".env.local", override=True)

HOST = "127.0.0.1"
PORT = 8765
AGENT_NAME = "mira"
DEPLOYMENT = "mira"
ROOM = f"mira-{secrets.token_hex(3)}"


def participant_token() -> str:
    grants = VideoGrants(
        room_join=True,
        room=ROOM,
        can_publish=True,
        can_subscribe=True,
        can_publish_data=True,
    )
    dispatch = RoomAgentDispatch(agent_name=AGENT_NAME, deployment=DEPLOYMENT)
    return (
        AccessToken(os.environ["LIVEKIT_API_KEY"], os.environ["LIVEKIT_API_SECRET"])
        .with_identity("you")
        .with_name("You")
        .with_grants(grants)
        .with_room_config(RoomConfiguration(agents=[dispatch]))
        .to_jwt()
    )


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(WEB), **kwargs)

    def do_GET(self):
        if self.path.split("?", 1)[0] != "/token":
            return super().do_GET()
        body = json.dumps(
            {"url": os.environ["LIVEKIT_URL"], "token": participant_token()}
        ).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        if args and str(args[0]).startswith("GET /token"):
            print("GET /token")
            return
        super().log_message(fmt, *args)


def main() -> None:
    missing = [name for name in ("LIVEKIT_URL", "LIVEKIT_API_KEY", "LIVEKIT_API_SECRET") if not os.getenv(name)]
    if missing:
        raise SystemExit(f"missing {', '.join(missing)} in .env.local")
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"Mira is at http://{HOST}:{PORT}")
    print(f"Room {ROOM}, agent {AGENT_NAME}, deployment {DEPLOYMENT}")
    server.serve_forever()


if __name__ == "__main__":
    main()
