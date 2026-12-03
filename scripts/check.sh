#!/usr/bin/env bash
# Schneller Test ohne vollständigen Build: Overlay kopieren, lunch und "m nothing".
# Liest alle Bauregeln ein und findet fehlende Module und Abhängigkeiten;
# dauert Minuten statt Stunden.
#
# Aufruf (im geklonten Repo):  scripts/check.sh
# Protokoll: logs/check.log
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-$REPO_DIR}"
BRANCH_NAME="${BRANCH_NAME:-v4.5-t}"
SRC_SUBDIR="$(echo "${BRANCH_NAME##*-}" | tr '[:lower:]' '[:upper:]')"   # v4.5-t -> T
IMAGE="registry.gitlab.e.foundation:5000/e/os/docker-lineage-cicd:community"
OWNER="$(id -u):$(id -g)"

if [ -d "$REPO_DIR/overlay" ]; then
  cp -a "$REPO_DIR/overlay/." "$WORK_DIR/src/$SRC_SUBDIR/"
fi
mkdir -p "$WORK_DIR/logs"

# Läuft im Container als root; danach gehört out/ wieder dem aufrufenden Nutzer.
INNER='cd "/srv/src/$SRC_SUBDIR" &&
  source build/envsetup.sh >/dev/null &&
  lunch lineage_gts28velte-userdebug >/dev/null &&
  m nothing
  rc=$?
  chown -R "$OWNER" out 2>/dev/null
  exit $rc'

if docker run --rm --name eos-t719-check \
    -v "$WORK_DIR/src:/srv/src" \
    -v "$WORK_DIR/ccache:/srv/ccache" \
    -e "SRC_SUBDIR=$SRC_SUBDIR" -e "OWNER=$OWNER" \
    -e USE_CCACHE=1 -e CCACHE_DIR=/srv/ccache \
    --entrypoint /bin/bash "$IMAGE" -c "$INNER" \
    > "$WORK_DIR/logs/check.log" 2>&1; then
  echo "CHECK OK"
else
  echo "CHECK FAILED, siehe $WORK_DIR/logs/check.log" >&2
  grep -E "error:|missing" "$WORK_DIR/logs/check.log" | sed 's/\x1b\[[0-9;]*m//g' | sort -u | head -20 >&2
  exit 1
fi
