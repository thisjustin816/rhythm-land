#!/bin/sh
# Build the pinned RGBDS and SuperFamiconv into a directory (default:
# ./toolchain), then print the PATH that uses them.
set -eu

RGBDS=v0.5.2
SUPERFAMICONV=f4b4254

mkdir -p "${1:-toolchain}"
cd "${1:-toolchain}"
root=$PWD

[ -d rgbds ] || git clone -q --depth 1 -b "$RGBDS" https://github.com/gbdev/rgbds.git
make -C rgbds -j"$(nproc)" >/dev/null

[ -d superfamiconv ] || git clone -q https://github.com/Optiroc/SuperFamiconv.git superfamiconv
git -C superfamiconv checkout -q "$SUPERFAMICONV"
make -C superfamiconv -j"$(nproc)" >/dev/null

echo "PATH=$root/rgbds:$root/superfamiconv/bin:\$PATH"
