#!/usr/bin/env bash
# Baut /e/OS-T (Android 13) für das Galaxy Tab S2 8.0 LTE (SM-T719, gts28velte)
# mit dem offiziellen /e/OS-Build-Container und deinen Repos aus local_manifests/.
#
# Aufruf (im geklonten Repo):  scripts/build.sh
# Ergebnis:  zips/gts28velte/e-*-UNOFFICIAL-gts28velte.zip
# Protokoll: logs/gts28velte/
#
# Quellcode, ccache, Zips und Logs landen standardmäßig neben diesem Repo-Inhalt.
# Anderer Ort (z. B. eine große zweite Platte):  WORK_DIR=/mnt/big/eos scripts/build.sh
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-$REPO_DIR}"
mkdir -p "$WORK_DIR"/{src,ccache,zips,logs}
BRANCH_NAME="${BRANCH_NAME:-v4.5-t}"   # /e/OS-Version, Android 13 ("-t")
IMAGE="registry.gitlab.e.foundation:5000/e/os/docker-lineage-cicd:community"

free_gb=$(df -BG --output=avail "$WORK_DIR" | tail -1 | tr -dc '0-9')
if [ "$free_gb" -lt 250 ]; then
  echo "Nur ${free_gb} GB frei in $WORK_DIR. Für Quellcode und Build werden etwa 250-300 GB gebraucht." >&2
  exit 1
fi

# Lokale Ergänzungen (overlay/) in den Quellbaum kopieren, z. B. vendor/t719-local/libbfqio.
# repo sync lässt diese Ordner in Ruhe, weil sie zu keinem Projekt gehören.
SRC_SUBDIR="$(echo "${BRANCH_NAME##*-}" | tr '[:lower:]' '[:upper:]')"   # v4.5-t -> T
if [ -d "$REPO_DIR/overlay" ]; then
  mkdir -p "$WORK_DIR/src/$SRC_SUBDIR"
  cp -a "$REPO_DIR/overlay/." "$WORK_DIR/src/$SRC_SUBDIR/"
fi
# adb-Schlüssel des Entwicklungsrechners (nicht in Git, siehe overlay/vendor/extra/product.mk)
if [ -f "$REPO_DIR/local/adbkey.pub" ]; then
  mkdir -p "$WORK_DIR/src/$SRC_SUBDIR/vendor/extra"
  cp "$REPO_DIR/local/adbkey.pub" "$WORK_DIR/src/$SRC_SUBDIR/vendor/extra/adbkey.pub"
else
  rm -f "$WORK_DIR/src/$SRC_SUBDIR/vendor/extra/adbkey.pub"
fi

docker pull "$IMAGE"

exec docker run --rm \
  --name eos-t719-build \
  -v "$WORK_DIR/src:/srv/src" \
  -v "$WORK_DIR/zips:/srv/zips" \
  -v "$WORK_DIR/logs:/srv/logs" \
  -v "$WORK_DIR/ccache:/srv/ccache" \
  -v "$REPO_DIR/local_manifests:/srv/local_manifests:ro" \
  -v "$REPO_DIR/userscripts:/srv/userscripts:ro" \
  -v "$REPO_DIR/patches:/srv/patches:ro" \
  -e "BRANCH_NAME=$BRANCH_NAME" \
  -e "DEVICE=gts28velte" \
  -e "DEVICE_LIST=gts28velte" \
  -e "REPO=https://gitlab.e.foundation/e/os/android.git" \
  -e "INCLUDE_PROPRIETARY=false" \
  -e "RELEASE_TYPE=UNOFFICIAL" \
  -e "CCACHE_SIZE=50G" \
  -e "GIT_CONFIG_COUNT=1" -e "GIT_CONFIG_KEY_0=safe.directory" -e "GIT_CONFIG_VALUE_0=*" \
  -e "CLEAN_AFTER_BUILD=false" \
  -e "USER_NAME=daexel" \
  --entrypoint /bin/bash \
  "$IMAGE" \
  -c 'git config --global --add safe.directory "*" && exec /root/init.sh'
# safe.directory: Der Container arbeitet als root, die Quellen gehören dem aufrufenden Nutzer.
# Die Umgebungsvariablen oben reichen nicht, weil der Android-Build Hilfsprogramme mit
# bereinigter Umgebung startet (z. B. "repo manifest" für build-manifest.xml); HOME und damit
# /root/.gitconfig bleiben dabei erhalten.
