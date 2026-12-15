#!/usr/bin/env bash
# select-patches.sh <azahar-rf checkout> <FeralAI checkout> <output folder>
# Picks patches that apply to this Azahar RF: FeralAI's newest, else the copies kept here,
# each followed by the patches of this repository (0010 and up).
set -euo pipefail
src=$(realpath "$1"); feral=$(realpath "$2"); mkdir -p "$3"; out=$(realpath "$3")
here=$(dirname "$(realpath "$0")")
try() {
  rm -f "${out:?}"/*.patch
  [ -n "$(ls "$1"/000*.patch 2> /dev/null)" ] || return 1
  cp "$1"/000*.patch "$out"/ && cp "$here"/patches/00[1-9]*.patch "$out"/ || return 1
  git -C "$src" reset -q --hard
  local p
  for p in "$out"/*.patch; do
    git -C "$src" apply --3way --index "$p" || { echo "does not apply: ${p##*/}"; return 1; }
  done
}
if try "$feral/patches"; then echo "Using FeralAI's newest patches"
elif try "$here/patches"; then echo "Using the patches kept here"
else echo "::error::The patches do not apply to this Azahar RF"; exit 1; fi
