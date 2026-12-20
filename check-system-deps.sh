#!/usr/bin/env bash
# Verify system-wide build dependencies for Double Commander GTK3 and the
# plugins. The expected package layout is ALT Linux specific
# (tested target: ALT Workstation K 11.5 / p11, x86_64).
set -u

missing=0

ok() {
  printf 'ok:      %s\n' "$*"
}

fail() {
  printf 'MISSING: %s\n' "$*" >&2
  missing=1
}

check_cmd() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "command $1 ($(command -v "$1"))"
  else
    fail "command $1"
  fi
}

check_pc() {
  if pkg-config --exists "$1" 2>/dev/null; then
    ok "pkg-config $1 $(pkg-config --modversion "$1" 2>/dev/null || true)"
  else
    fail "pkg-config module $1"
  fi
}

check_file() {
  if [ -e "$1" ]; then
    ok "file $1"
  else
    fail "file $1"
  fi
}

# Toolchain, CMake, Rust and utilities.
for cmd in gcc g++ make pkg-config git python3 cmake ninja rustc cargo upx; do
  check_cmd "$cmd"
done

# pkg-config modules required by DC and plugins.
for module in \
  dbus-1 \
  sqlite3 \
  gtk+-2.0 \
  gstreamer-1.0 \
  gstreamer-video-1.0 \
  libxml-2.0 \
  mpv \
  absl_strings
do
  check_pc "$module"
done

# CMake configs for Qt6/KF6 and ECM.
for file in \
  /usr/lib64/cmake/Qt6/Qt6Config.cmake \
  /usr/lib64/cmake/Qt6Core/Qt6CoreConfig.cmake \
  /usr/lib64/cmake/Qt6Widgets/Qt6WidgetsConfig.cmake \
  /usr/lib64/cmake/Qt6Test/Qt6TestConfig.cmake \
  /usr/lib64/cmake/KF6TextEditor/KF6TextEditorConfig.cmake \
  /usr/lib64/cmake/KF6Parts/KF6PartsConfig.cmake \
  /usr/lib64/cmake/KF6Config/KF6ConfigConfig.cmake \
  /usr/lib64/cmake/KF6KIO/KF6KIOConfig.cmake \
  /usr/share/ECM/cmake/ECMConfig.cmake
do
  check_file "$file"
done

# Unversioned linker names previously provided by build/syslibs.
for lib in \
  /usr/lib64/libdbus-1.so \
  /usr/lib64/libsqlite3.so
do
  check_file "$lib"
done

if [ "$missing" -ne 0 ]; then
  echo "System dependencies are incomplete." >&2
  exit 1
fi

echo "All system dependencies are present."
