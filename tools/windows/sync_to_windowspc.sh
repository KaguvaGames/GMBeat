#!/bin/bash
# Copies the repo (with extgen's generated CMake files, without build outputs) from this laptop to the Windows PC, into
# %USERPROFILE%\gmx\GMBeat (WIN_DIR= another folder under the user's profile). Run tools/mac/pull_generated.sh first after an extgen run.
set -e
cd "$(dirname "$0")/../../.."
D="${WIN_DIR:-gmx}"
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=.git GMBeat \
  | ssh windowspc "cd /d %USERPROFILE% && (if not exist $D mkdir $D) && cd $D && tar xf -"
