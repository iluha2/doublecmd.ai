# Build environment for Double Commander GTK3 + plugins on the fpcup build.
# Usage: . /path/to/doublecmd.ai/env.sh
AI_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd)
AI=${AI:-$AI_DIR}
FPCUP=${FPCUP:-/opt/fpcup/gtk3_trunk-trunk}
SYS=${SYS:-$AI/build/sysroot}

export AI FPCUP SYS
export PATH="$AI/build/bin:$AI/build/cmake/bin:$AI/build/rust/cargo/bin:$FPCUP/fpc/bin/x86_64-linux:$FPCUP/fpc/bin:$FPCUP/lazarus:$PATH"

# sysroot .pc/cmake files already contain the correct prefixes, so
# PKG_CONFIG_SYSROOT_DIR is not used: system GTK2/GLib .pc files must
# stay on system paths.
export PKG_CONFIG_PATH="$SYS/usr/lib64/pkgconfig:$SYS/usr/lib/pkgconfig:$SYS/usr/share/pkgconfig"
unset PKG_CONFIG_SYSROOT_DIR

export LIBRARY_PATH="$SYS/usr/lib64:$SYS/usr/lib:$AI/build/syslibs${LIBRARY_PATH:+:$LIBRARY_PATH}"
export LD_LIBRARY_PATH="$SYS/usr/lib64:$SYS/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

export CMAKE_PREFIX_PATH="$SYS/usr${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
export CMAKE_INCLUDE_PATH="$SYS/usr/include"
export CMAKE_LIBRARY_PATH="$SYS/usr/lib64:$SYS/usr/lib"

export RUSTUP_HOME="$AI/build/rust/rustup"
export CARGO_HOME="$AI/build/rust/cargo"
