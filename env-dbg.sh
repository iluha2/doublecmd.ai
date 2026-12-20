# Debug build environment for Double Commander GTK3 + plugins
# on the fpcup build /opt/fpcup/gtk3_trunk-trunk_dbg.
# System-wide build dependencies are installed by install-system-deps.sh.
# Usage: . /path/to/doublecmd.ai/env-dbg.sh
AI_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd)
AI=${AI:-$AI_DIR}
FPCUP=${FPCUP:-/opt/fpcup/gtk3_trunk-trunk_dbg}

export AI FPCUP
export PATH="$FPCUP/fpc/bin/x86_64-linux:$FPCUP/fpc/bin:$FPCUP/lazarus:$PATH"
