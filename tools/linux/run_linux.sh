#!/bin/bash
# Builds libGMBeat.so on the Ubuntu machine (tools/linux/bt_build.sh), compiles the demo for Linux on the Windows PC (no Linux
# GameMaker needed: GameMaker's asset compiler), and runs its autotest in the Ubuntu machine's desktop with its `lxrun` helper.
#     bash tools/linux/run_linux.sh [output folder]
cd "$(dirname "$0")/../.." || exit 1
OUT="${1:-_work/linux}"; rm -rf "$OUT"; mkdir -p "$OUT"
bash tools/linux/sync.sh && timeout 900 ssh ubuntuvm 'bash ~/Github/GMBeat/tools/linux/bt_build.sh' > "$OUT/build.txt" 2>&1
grep -E "build exit|GLIBC|__EXT" "$OUT/build.txt" | head -5
E=source/GMBeat_gml/extensions/GMBeat
ssh ubuntuvm "cat ~/Github/GMBeat/$E/libGMBeat.so" > "$E/libGMBeat.so" || exit 1
W='%USERPROFILE%\gmx\lin'
ssh windowspc "(if exist $W rmdir /s /q $W) & mkdir $W\\src $W\\tools" >/dev/null 2>&1
tar cf - -C source --exclude=out --exclude=third_party --exclude=src --exclude=code_gen --exclude='*.zip' --exclude='*.dll' --exclude='*.dylib' GMBeat_gml \
  | ssh windowspc "cd /d $W\\src && tar xmf -" 2>/dev/null
# the runtime's Linux runner, from this machine's runtime when the PC's has no Linux module
LR=$(ls /c/ProgramData/GameMakerStudio2/Cache/runtimes/runtime-2024.14.4.268/linux/runner.zip 2>/dev/null)
[ -n "$LR" ] && scp -q "$LR" "windowspc:gmx/linux_runner.zip" 2>/dev/null
scp -q tools/linux/compile_on_pc.sh "windowspc:gmx/lin/tools/" 2>/dev/null
ssh windowspc '"C:\Program Files\Git\bin\bash.exe" -c "bash ~/gmx/lin/tools/compile_on_pc.sh"' 2>&1 | tail -5
ssh windowspc "type $W\\lx.tar" 2>/dev/null | ssh ubuntuvm 'rm -rf ~/run/gmbeat; mkdir -p ~/run/gmbeat && tar xf - -C ~/run/gmbeat && chmod +x ~/run/gmbeat/GMBeat && echo GMBeat > ~/run/gmbeat/.program' 2>/dev/null
timeout 1000 ssh ubuntuvm 'LXRUN_TIMEOUT=900 lxrun gmbeat GMBEAT_AUTOTEST=1 </dev/null' > "$OUT/linux.txt" 2>/dev/null
ssh ubuntuvm 'cat ~/run/gmbeat.runner.log' > "$OUT/runner.log" 2>/dev/null
cat "$OUT/linux.txt" | tail -40
ssh ubuntuvm 'rm -rf ~/run/gmbeat ~/run/gmbeat.runner.log ~/.config/GMBeat' 2>/dev/null; ssh windowspc "rmdir /s /q $W" >/dev/null 2>&1
