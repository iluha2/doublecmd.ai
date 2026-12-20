#!/usr/bin/env bash
# Build the portable Double Commander GTK3 directory and tar.xz archive.
# The script packages existing binaries; it does not build them.
set -euo pipefail

AI_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BASE=$(dirname "$AI_DIR")

DC_SRC=${DC_SRC:-$BASE/doublecmd}
PLUGINS_RELEASE=${PLUGINS_RELEASE:-$BASE/plugins/release}
DIST=${DIST:-$AI_DIR/dist}
OUT_DIR=${OUT_DIR:-$BASE}
PKG_NAME=${PKG_NAME:-doublecmd-1.3.0-gtk3.x86_64}

DST=$DIST/doublecmd

if [ ! -x "$DC_SRC/doublecmd" ]; then
  echo "Built binary not found: $DC_SRC/doublecmd" >&2
  echo "Build Double Commander first or set DC_SRC." >&2
  exit 1
fi

rm -rf "$DST"
mkdir -p "$DST"/plugins/wcx/{base64,cpio,deb,rpm,unrar,zip,sevenzip} \
         "$DST"/plugins/wdx/{scripts,rpm_wdx,deb_wdx,audioinfo} \
         "$DST"/plugins/wfx/{ftp,samba} \
         "$DST"/plugins/wlx/wlxmplayer \
         "$DST"/plugins/dsx/dsxlocate \
         "$DST"/{settings,doc,scripts}

cd "$DC_SRC"
cp -a doublecmd doublecmd.help doublecmd.zdli pinyin.tbl default "$DST"/
cp -a language pixmaps highlighters doublecmd.sh doublecmd.png "$DST"/
cp -a doc/*.txt "$DST"/doc/
cp -a scripts/*.py "$DST"/scripts/
: > "$DST"/settings/doublecmd.inf

install -m 644 plugins/wcx/base64/base64.wcx "$DST"/plugins/wcx/base64/
install -m 644 plugins/wcx/cpio/cpio.wcx "$DST"/plugins/wcx/cpio/
install -m 644 plugins/wcx/deb/deb.wcx "$DST"/plugins/wcx/deb/
install -m 644 plugins/wcx/rpm/rpm.wcx "$DST"/plugins/wcx/rpm/
cp -a plugins/wcx/unrar/language "$DST"/plugins/wcx/unrar/
install -m 644 plugins/wcx/unrar/unrar.wcx "$DST"/plugins/wcx/unrar/
cp -a plugins/wcx/zip/language "$DST"/plugins/wcx/zip/
install -m 644 plugins/wcx/zip/zip.wcx "$DST"/plugins/wcx/zip/
cp -a plugins/wcx/sevenzip/language "$DST"/plugins/wcx/sevenzip/
install -m 644 plugins/wcx/sevenzip/sevenzip.wcx "$DST"/plugins/wcx/sevenzip/

install -m 644 plugins/wdx/rpm_wdx/rpm_wdx.wdx plugins/wdx/rpm_wdx/rpm_wdx.lng "$DST"/plugins/wdx/rpm_wdx/
install -m 644 plugins/wdx/deb_wdx/deb_wdx.wdx plugins/wdx/deb_wdx/deb_wdx.lng "$DST"/plugins/wdx/deb_wdx/
install -m 644 plugins/wdx/scripts/* "$DST"/plugins/wdx/scripts/
install -m 644 plugins/wdx/audioinfo/audioinfo.wdx plugins/wdx/audioinfo/audioinfo.lng "$DST"/plugins/wdx/audioinfo/

cp -a plugins/wfx/ftp/language "$DST"/plugins/wfx/ftp/
install -m 644 plugins/wfx/ftp/ftp.wfx plugins/wfx/ftp/src/ftp.ico "$DST"/plugins/wfx/ftp/
install -m 644 plugins/wfx/samba/samba.wfx "$DST"/plugins/wfx/samba/

install -m 644 plugins/wlx/wlxmplayer/wlxmplayer.wlx "$DST"/plugins/wlx/wlxmplayer/
install -m 644 plugins/dsx/DSXLocate/dsxlocate.dsx "$DST"/plugins/dsx/dsxlocate/

# Plugins from the separate doublecmd/plugins repository.
if [ -d "$PLUGINS_RELEASE" ]; then
  cp -a "$PLUGINS_RELEASE"/. "$DST"/plugins/
else
  echo "Warning: $PLUGINS_RELEASE not found — plugins were not added." >&2
fi

cp -a "$AI_DIR/BUILD-INFO.md" "$DST"/BUILD-INFO.md
chmod +x "$DST"/doublecmd.sh "$DST"/doublecmd

mkdir -p "$OUT_DIR"
tar -cJf "$OUT_DIR/$PKG_NAME.tar.xz" -C "$DIST" doublecmd
echo "Created $OUT_DIR/$PKG_NAME.tar.xz"
sha256sum "$OUT_DIR/$PKG_NAME.tar.xz"
