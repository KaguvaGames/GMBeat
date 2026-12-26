#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk) and makes GMBeat.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh env X='$X' OPT='$OPT' bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMBeat/source/GMBeat_gml/extensions/GMBeat/source; O=/tmp/gmbeat_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
INC="-isystem $T/kissfft -isystem $T/miniaudio -isystem $T/stb_vorbis -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
# The same beat map as on the other platforms: no fused multiply-add, no fast maths
F="${OPT:--O2} -DNDEBUG -ffp-contract=off -fno-fast-math -fvisibility=hidden -ffunction-sections -fdata-sections -ffile-prefix-map=$S=. $X"
export INC F
emcc $F -w $INC -c $T/kissfft/kiss_fft.c -o kiss_fft.o
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMBeatInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMBeat.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free,_gmbt_pump$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMBeat.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmbeat_wasm/GMBeat.wasm _work/web/
python tools/web/make_web.py _work/web/GMBeat.wasm
python tools/web/make_web.py --yy
ssh macmini 'rm -rf /tmp/gmbeat_wasm'
