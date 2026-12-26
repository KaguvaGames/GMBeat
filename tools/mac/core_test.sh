#!/bin/bash
# From the laptop: sends the analysis core and tests to the Mac and runs tests/run.sh there.  bash tools/mac/core_test.sh [args]
cd "$(dirname "$0")/../.."; S=source/GMBeat_gml/extensions/GMBeat/source
tar cf - tests $S/src/core $S/third_party | ssh macmini 'mkdir -p ~/Github/GMBeat && cd ~/Github/GMBeat && rm -rf '$S/src/core' && tar xf -' && ssh macmini "DEBUG=$DEBUG bash ~/Github/GMBeat/tests/run.sh $*"
