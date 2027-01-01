#!/bin/bash
# Makes a film on the Mac (show_mac.sh [work dir] [take]), after bt_run_mac.sh has built the demo: gmbeat_show/0000.raw...
# in the runner's save folder, 1920 x 1080 RGBA, 60 a second, 8 MB each. The takes are in scr_bt_film. Nothing is played. To a film:
#     ffmpeg -f image2 -c:v rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 60 -i gmbeat_show/%04d.raw -crf 18 -pix_fmt yuv420p film.mp4
D="${1:-/tmp/gmx_gmbeat}/bin/game.ios"; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/gmbeat_show"; rm -rf "$S"; L=/tmp/gmbeat_show.log; rm -f $L
open -n -a "$RT/mac/YoYo Runner.app" --env GMBEAT_SHOW="${2:-bounce}" --stdout $L --stderr $L --args -game "$D"
for i in $(seq 60); do pgrep -f "game $D" >/dev/null && break; sleep 1; done; sleep 2; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
pkill -f "game $D"; grep -A6 "ERROR" $L | head -20; grep "film:" $L | head; ls "$S" | wc -l; echo "film done"
