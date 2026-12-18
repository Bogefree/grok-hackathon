#!/bin/bash
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH"
if ! pgrep -f "livekit.agents start agent.py" >/dev/null; then
  LK_NO_SKILLS_PROMPT=1 lk agent dev --no-reload --deployment mira >/tmp/mira-worker.log 2>&1 &
fi
swift build -c release
APP="$PWD/Mira.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/out/Products/Release/Mira "$APP/Contents/MacOS/Mira"
cp Support/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
osascript -e 'quit app "Mira"' >/dev/null 2>&1 || true
pkill -f "Mira.app/Contents/MacOS/Mira" >/dev/null 2>&1 || true
open "$APP"
