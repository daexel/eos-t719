#!/bin/bash
# Runs in the build container before repo sync (docker-lineage-cicd userscript).
# Undo the local patches from patches/ so repo sync finds clean projects.
for src in /srv/src/*/; do
  [ -d "$src/.repo" ] || continue
  [ -d /srv/patches ] || exit 0
  find /srv/patches -name '*.patch' -printf '%h\n' | sort -u | while read -r dir; do
    proj="${dir#/srv/patches/}"
    if [ -d "$src/$proj" ]; then
      echo ">> begin.sh: resetting $proj"
      git -C "$src/$proj" checkout -- . || true
    fi
  done
done
