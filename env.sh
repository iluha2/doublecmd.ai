# Build environment for Double Commander GTK3 + plugins on the fpcup build.
# System-wide build dependencies (CMake, Rust, Qt6/KF6/GStreamer/etc.) are
# installed by install-system-deps.sh (ALT Linux).
# Usage: . /path/to/doublecmd.ai/env.sh
AI_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd)
AI=${AI:-$AI_DIR}
FPCUP=${FPCUP:-/opt/fpcup/gtk3_trunk-trunk}

export AI FPCUP
export PATH="$FPCUP/fpc/bin/x86_64-linux:$FPCUP/fpc/bin:$FPCUP/lazarus:$PATH"
