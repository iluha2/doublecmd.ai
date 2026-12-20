#!/usr/bin/env bash
# Install system-wide build dependencies for Double Commander GTK3 and the
# plugins. The package names and package manager are ALT Linux specific
# (tested target: ALT Workstation K 11.5 / p11, x86_64).
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: sudo ./install-system-deps.sh [--dry-run] [--no-update]

Install system-wide build dependencies for Double Commander GTK3 and the
plugins on ALT Linux using apt-get.

Options:
  --dry-run    only simulate the installation, do not change the system
  --no-update  skip `apt-get update`
  -h, --help   show this help

Note: this script is ALT Linux only. Package names are ALT-specific
(e.g. libdbus-devel, rust-cargo, gstreamer1.0-devel).
EOF
}

DRY_RUN=0
NO_UPDATE=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --no-update) NO_UPDATE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

# ALT package names are used below; bail out on other distributions.
if ! grep -Eq '^ID="?altlinux"?$' /etc/os-release 2>/dev/null; then
  echo "This script supports ALT Linux only (package names are ALT-specific)." >&2
  exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

# Top-level packages only; apt-get pulls the remaining -devel dependencies
# (KF6 submodules, Qt6/QML runtime libraries, etc.) automatically.
PACKAGES=(
  # Base toolchain and utilities
  gcc
  gcc-c++
  make
  pkg-config
  git
  python3
  tar
  xz
  # CMake and Rust
  cmake
  ninja-build
  rust
  # upx is used by wlx/fileinfo/build.sh
  upx
  # Double Commander components (unversioned .so provide -ldbus-1/-lsqlite3)
  libdbus-devel
  libsqlite3-devel
  libxml2-devel
  # Plugins: GTK2, GStreamer, libmpv, Qt6, KF6, abseil, ECM
  extra-cmake-modules
  libgtk+2-devel
  gstreamer1.0-devel
  gst-plugins1.0-devel
  libmpv-devel
  qt6-base-devel
  qt6-declarative-devel
  libabseil-cpp-devel
  kf6-kconfig-devel
  kf6-ktexteditor-devel
  kf6-kparts-devel
  kf6-kio-devel
)

if [ "$NO_UPDATE" -eq 0 ]; then
  echo "==> apt-get update"
  apt-get update
fi

echo "==> Installing packages (${#PACKAGES[@]}):"
printf '  %s\n' "${PACKAGES[@]}"

if [ "$DRY_RUN" -eq 1 ]; then
  apt-get -s install "${PACKAGES[@]}"
  echo "Dry run completed; no packages were installed."
  exit 0
fi

apt-get install -y "${PACKAGES[@]}"

if [ -x "$SCRIPT_DIR/check-system-deps.sh" ]; then
  "$SCRIPT_DIR/check-system-deps.sh"
fi

echo "System dependencies installed."
