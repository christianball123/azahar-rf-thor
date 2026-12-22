#!/usr/bin/env bash
# select-patches.sh <azahar-rf clone, at the version to build> <FeralAI checkout> <output folder>
# Makes patches that fit this Azahar RF: all of FeralAI's newest (else the copies kept in
# patches/feral), followed by the ones of this repository (patches/1*.patch).
# If they do not fit as they are, they are put on patches/BASE, a version they are known to fit,
# and git moves them to the version wanted: a real three-way merge.
set -euo pipefail
src=$(realpath "$1"); feral=$(realpath "$2"); mkdir -p "$3"; out=$(realpath "$3")
here=$(dirname "$(realpath "$0")")
export GIT_AUTHOR_NAME=build GIT_AUTHOR_EMAIL=build@localhost
export GIT_COMMITTER_NAME=build GIT_COMMITTER_EMAIL=build@localhost
want=$(git -C "$src" rev-parse HEAD)
known=$(cat "$here/patches/BASE")
git -C "$src" cat-file -e "$known^{commit}" 2> /dev/null || git -C "$src" fetch -q origin "$known"

put() { # <folder with FeralAI's patches> <version to put them on>
  [ -n "$(ls "$1"/*.patch 2> /dev/null)" ] || return 1
  git -C "$src" checkout -q --force --detach "$2" || return 1
  local p
  for p in "$1"/*.patch "$here"/patches/1*.patch; do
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
elif echo "The patches kept here:"; try "$here/patches/feral"; then :
else echo "None of them fit this Azahar RF"; exit 1; fi
rm -f "${out:?}"/*.patch
git -C "$src" format-patch -q --full-index --binary -o "$out" "$want"
made=$(git -C "$src" rev-parse 'HEAD^{tree}')
git -C "$src" checkout -q --force --detach "$want"
for p in "$out"/*.patch; do git -C "$src" apply --index "$p"; done
[ "$(git -C "$src" write-tree)" = "$made" ]
echo "Patches fit ${want:0:9}"
