#!/usr/bin/env bash
# Pack the built plugins from doublecmd/plugins into a separate tar.xz.
set -euo pipefail

AI_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BASE=$(dirname "$AI_DIR")

PLUGINS_SRC=${PLUGINS_SRC:-$BASE/plugins}
PLUGINS_RELEASE=${PLUGINS_RELEASE:-$PLUGINS_SRC/release}
DIST=${DIST:-$AI_DIR/dist}
OUT_DIR=${OUT_DIR:-$BASE}
PLUGIN_REV=${PLUGIN_REV:-$(git -C "$PLUGINS_SRC" rev-parse --short=7 HEAD 2>/dev/null || echo master)}
PKG_NAME=${PKG_NAME:-doublecmd-plugins-master-${PLUGIN_REV}-x86_64-linux}

STAGE=$DIST/doublecmd-plugins

if [ ! -d "$PLUGINS_RELEASE" ]; then
  echo "$PLUGINS_RELEASE not found — build the plugins first." >&2
  exit 1
fi

rm -rf "$STAGE"
mkdir -p "$STAGE"
cp -a "$PLUGINS_RELEASE"/. "$STAGE"/
cp -a "$AI_DIR/BUILD-INFO.md" "$STAGE"/BUILD-INFO.md

mkdir -p "$OUT_DIR"
tar -cJf "$OUT_DIR/$PKG_NAME.tar.xz" -C "$DIST" doublecmd-plugins
echo "Created $OUT_DIR/$PKG_NAME.tar.xz"
sha256sum "$OUT_DIR/$PKG_NAME.tar.xz"
