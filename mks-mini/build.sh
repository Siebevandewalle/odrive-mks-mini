#!/usr/bin/env bash
# Build the MKS ODrive MINI firmware in a container (the Dockerfile next to this script).
# Needs only Docker. Output: Firmware/build/ODriveFirmware.hex (to flash), .bin and .elf.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
image=odrive-mks-mini-build

docker build --tag "$image" "$repo/mks-mini"
# As your own user, so the build output belongs to you, not to root.
docker run --rm --volume "$repo":/src --user "$(id -u):$(id -g)" "$image"
ls -l "$repo/Firmware/build/ODriveFirmware."{hex,bin,elf}
