#!/bin/sh
# launch.sh [light|dark]
# Start a separate kitty window running nvim (full tier) in the given mode, with
# remote control on its own socket so keys.sh and shot.sh can drive it.
# It never touches your own kitty: only processes started with this socket are
# stopped (a previous review window), and the socket is only this one.
MODE=${1:-light}
S=/tmp/kt-review.sock
pkill -f "listen-on unix:$S" 2>/dev/null; sleep 1; rm -f "$S"
cd "$(dirname "$0")/../.." || exit 1
NVIM_THEME=$MODE NVIM_TIER=full /Applications/kitty.app/Contents/MacOS/kitty \
  --override allow_remote_control=socket-only --listen-on "unix:$S" \
  --override initial_window_width=150c --override initial_window_height=45c \
  --override include="$HOME/.config/kitty/theme-$MODE.conf" \
  --override shell_integration=disabled --override cursor_trail=0 \
  --override confirm_os_window_close=0 \
  -d "$PWD" nvim >/tmp/kt-review.log 2>&1 &
sleep 4
