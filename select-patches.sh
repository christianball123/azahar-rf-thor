#!/usr/bin/env bash
# select-patches.sh <azahar-rf clone, at the version to build> <FeralAI checkout> <output folder>
# Makes patches that fit this Azahar RF out of FeralAI's newest, else the copies kept here, each
# followed by the patches of this repository (0010 and up).
# They are first put on patches/BASE, a version they are known to fit, and git then moves them to
# the version wanted. That is a real three-way merge: changes of Azahar RF close to ours are fine.
set -euo pipefail
src=$(realpath "$1"); feral=$(realpath "$2"); mkdir -p "$3"; out=$(realpath "$3")
here=$(dirname "$(realpath "$0")")
export GIT_AUTHOR_NAME=build GIT_AUTHOR_EMAIL=build@localhost
export GIT_COMMITTER_NAME=build GIT_COMMITTER_EMAIL=build@localhost
want=$(git -C "$src" rev-parse HEAD)
known=$(cat "$here/patches/BASE")

put() { # <folder with 0001-0009> <version to put the patches on>
  [ -n "$(ls "$1"/000*.patch 2> /dev/null)" ] || return 1
  git -C "$src" checkout -q --force --detach "$2" || return 1
  local p
  for p in "$1"/000*.patch "$here"/patches/00[1-9]*.patch; do
    git -C "$src" apply --index "$p" 2> /dev/null || { echo "  on ${2:0:9}: does not fit: ${p##*/}"; return 1; }
    git -C "$src" commit -q --no-verify -m "$(basename "$p" .patch | cut -c6-)" || return 1
  done
}
try() {
  put "$1" "$want" && return 0
  put "$1" "$known" || return 1
  git -C "$src" rebase -q --onto "$want" "$known" && { echo "  merged from ${known:0:9}"; return 0; }
  echo "  conflicts in:"; git -C "$src" diff --name-only --diff-filter=U
  git -C "$src" rebase --abort
  return 1
}
if echo "FeralAI's newest patches:"; try "$feral/patches"; then :
elif echo "The patches kept here:"; try "$here/patches"; then :
else echo "None of them fit this Azahar RF"; exit 1; fi
rm -f "${out:?}"/*.patch
git -C "$src" format-patch -q --full-index --binary -o "$out" "$want"
# What the build does with them must give the same files
made=$(git -C "$src" rev-parse 'HEAD^{tree}')
git -C "$src" checkout -q --force --detach "$want"
for p in "$out"/*.patch; do git -C "$src" apply --index "$p"; done
[ "$(git -C "$src" write-tree)" = "$made" ]
echo "Patches fit ${want:0:9}"
