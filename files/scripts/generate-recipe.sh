#!/bin/bash
set -euo pipefail

DES=("base" "cosmic" "silverblue" "kinoite")
GPUS=("nvidia-open" "nvidia")
CHANNELS=("latest" "gts")

OUT="recipes/variants"
mkdir -p "$OUT"

make_fedora() {
  local de=$1 gpu=$2 channel=$3
  local name="fedora-${de}-${gpu}" file="fedora-${de}-${gpu}"
  [ "$channel" = "gts" ] && file="${name}-gts"

  {
    echo "name: ${name}"
    echo "description: BlueBuild ${name} with Universal Blue NVIDIA akmods (${channel})."
    echo "base-image: ghcr.io/blue-build/base-images/${name}"
    echo "image-version: ${channel}"
    if [ "$channel" = "gts" ]; then
      echo "alt-tags:"
      echo "  - gts"
    fi

    echo
    echo "modules:"
    echo "  - type: script"
    echo "    env:"
    echo "      DRIVER: ${gpu}"
    echo "      MULTILIB: '0'"
    echo "    scripts:"
    echo "      - nvidia-akmods.sh"
    echo "  - type: files"
    echo "    files:"
    echo "      - source: base"
    echo "        destination: /"
    echo "  - type: justfiles"
    echo "    include:"
    echo "      - 30-secureboot.just"
    echo "  - type: initramfs"
    echo "  - type: signing"
  } > "${OUT}/${file}.yml"
}

for de in "${DES[@]}"; do
  for gpu in "${GPUS[@]}"; do
    for channel in "${CHANNELS[@]}"; do
      make_fedora "$de" "$gpu" "$channel"
    done
  done
done
