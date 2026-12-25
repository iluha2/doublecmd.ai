#!/usr/bin/env bash
# Build Double Commander GTK3 and plugins from the sibling forks.
# Requires the prepared environment from env.sh and the patches in patches/
# (see BUILD-INFO.md). This script does not build FPC/Lazarus and does not package.
set -euo pipefail

AI_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BASE=$(dirname "$AI_DIR")
DC_SRC=${DC_SRC:-$BASE/doublecmd}
PLUGINS_SRC=${PLUGINS_SRC:-$BASE/plugins}
DIST=${DIST:-$AI_DIR/dist}
JOBS=${JOBS:-$(nproc)}

. "$AI_DIR/env.sh"

mkdir -p "$DIST"

apply_patch() {
  local repo=$1 patch=$2
  if git -C "$repo" apply --check "$patch" >/dev/null 2>&1; then
    git -C "$repo" apply "$patch"
    echo "Applied patch $(basename "$patch") in $repo"
  else
    echo "Patch $(basename "$patch") is already applied or does not apply — skipping"
  fi
}

apply_patch "$DC_SRC" \
  "$AI_DIR/patches/dc_ipc_pipe_in_tempdir/PATCH.diff"
apply_patch "$DC_SRC" \
  "$AI_DIR/patches/dc_filesource_refcount/PATCH.diff"
apply_patch "$PLUGINS_SRC" \
  "$AI_DIR/patches/dc_plugins_diskdir_fpc331/PATCH.diff"
apply_patch "$PLUGINS_SRC" \
  "$AI_DIR/patches/dc_plugins_gvfs_username/PATCH.diff"
apply_patch "$PLUGINS_SRC" \
  "$AI_DIR/patches/dc_plugins_gvfs_mount_context/PATCH.diff"

echo "=== Double Commander: components ==="
(
  cd "$DC_SRC"
  ./build.sh components gtk3 > "$DIST/build-components.log" 2>&1
)

echo "=== Double Commander: doublecmd ==="
(
  cd "$DC_SRC"
  # Stale .ppu files after an FPC/Lazarus change cause Internal error 200611031.
  rm -rf units/x86_64-linux-gtk3
  ./build.sh doublecmd gtk3 > "$DIST/build-doublecmd.log" 2>&1
)

echo "=== Plugins ==="
(
  cd "$PLUGINS_SRC"
  ./build.sh > "$DIST/build-plugins.log" 2>&1 || true
)

# Upstream build.sh installs logviewer_wlx.wlx, while CMake produces logviewer.wlx.
if [ -f "$PLUGINS_SRC/wlx/logview/build/logviewer.wlx" ]; then
  install -m 644 "$PLUGINS_SRC/wlx/logview/build/logviewer.wlx" \
    "$PLUGINS_SRC/release/wlx/logview/logviewer.wlx"
fi

# plugins/build.sh writes its archive next to the plugins repository; keep
# build outputs in the parent directory alongside the other archives.
# Refresh the archive contents first, because plugins/build.sh creates it
# before the missing logviewer.wlx is copied above.
for archive in "$PLUGINS_SRC"/plugins-*.tar.gz; do
  [ -f "$archive" ] || continue
  rm -f "$archive"
  (cd "$PLUGINS_SRC/release" && tar -czpf "$archive" *)
  mv -f "$archive" "$BASE/"
  echo "Moved $(basename "$archive") to $BASE"
done

echo "Done:"
ls -lh "$DC_SRC/doublecmd"
find "$PLUGINS_SRC/release" -type f \
  \( -name '*.wcx' -o -name '*.wdx' -o -name '*.wfx' -o -name '*.wlx' -o -name '*.wlx64' \) \
  -printf '  %p\n' | sort
