#!/bin/bash
# Builds and runs tests/core_test.cpp (the analysis core, no GameMaker). Mac or Linux:  bash tests/run.sh [file [min max [json]]]
set -e
cd "$(dirname "$0")/.."
S=source/GMBeat_gml/extensions/GMBeat/source
T=$S/third_party
O=${TMPDIR:-/tmp}/gmbeat_core; mkdir -p $O
CXX=${CXX:-c++}; CC=${CC:-cc}
F="-O2 -ffp-contract=off -fno-fast-math $DEBUG"
$CC $F -c $T/kissfft/kiss_fft.c -I$T/kissfft -o $O/kiss_fft.o
$CXX -std=c++17 $F -Wall -Wextra -I$S/src/core -I$T/kissfft -I$T/miniaudio -I$T/stb_vorbis $S/src/core/*.cpp tests/core_test.cpp $O/kiss_fft.o -o $O/core_test -lpthread -lm
$O/core_test "$@"
