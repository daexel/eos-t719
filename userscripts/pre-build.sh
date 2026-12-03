#!/bin/bash
# Runs in the build container after repo sync, before breakfast/brunch (docker-lineage-cicd userscript).
# Applies every patches/<project path>/*.patch to that project, in name order.
# A patch that is already applied is skipped; one that applies neither way stops the build.
set -e
[ -d /srv/patches ] || exit 0
for src in /srv/src/*/; do
  [ -d "$src/.repo" ] || continue
  find /srv/patches -name '*.patch' | sort | while read -r patch; do
    rel="${patch#/srv/patches/}"
    proj="$(dirname "$rel")"
    if git -C "$src/$proj" apply --check "$patch" 2>/dev/null; then
      git -C "$src/$proj" apply "$patch"
      echo ">> pre-build.sh: applied $rel"
    elif git -C "$src/$proj" apply -R --check "$patch" 2>/dev/null; then
      echo ">> pre-build.sh: already applied $rel"
    else
      echo ">> pre-build.sh: FAILED to apply $rel" >&2
      exit 1
    fi
  done
done
