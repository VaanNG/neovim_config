#!/bin/sh
# shot.sh NAME -> screenshot of the review kitty window.
# The window is raised first: macOS hands back a stale frame for a window that
# is occluded or in the background.
S=unix:/tmp/kt-review.sock
kitty @ --to $S focus-window >/dev/null 2>&1
osascript -e 'tell application "System Events" to set frontmost of (first process whose unix id is '"$(pgrep -f "listen-on $S" | head -1)"') to true' >/dev/null 2>&1
sleep 0.7
WID=$(kitty @ --to $S ls | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['platform_window_id'])")
screencapture -x -o -l$WID /tmp/shots/$1.png && echo /tmp/shots/$1.png
