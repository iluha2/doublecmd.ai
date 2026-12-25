# Double Commander GTK3 — build materials

Working directory for building Double Commander (trunk) with GTK3 and plugins.
The sources live in sibling forks:

- `../doublecmd` — Double Commander;
- `../plugins` — the `doublecmd/plugins` repository.

## Contents

| File / directory | Purpose |
|---|---|
| `BUILD-INFO.md` | component versions, build commands, local patches, known issues |
| `SESSION-NOTES.md` | detailed build log and archive checksums |
| `env.sh` | build environment: fpcup FPC/Lazarus, system CMake/Rust and libraries |
| `env-dbg.sh` | debug build environment using `/opt/fpcup/gtk3_trunk-trunk_dbg` |
| `build.sh` | build DC GTK3 and plugins from the sibling forks |
| `install-system-deps.sh` | install system-wide build dependencies (ALT Linux only) |
| `check-system-deps.sh` | verify installed system-wide build dependencies (ALT Linux only) |
| `package-portable.sh` | create the portable directory `dist/doublecmd` and write the tar.xz to `OUT_DIR` (default: parent directory) |
| `package-plugins.sh` | pack `plugins/release` into a separate tar.xz in `OUT_DIR` (default: parent directory) |
| `patches/` | active patches required for building and running on FPC trunk |
| `build/` | `debug-run/cfg` isolated debug run configuration (not in git); local toolchains removed |
| `dist/` | ready-made directories, archives and build logs |

## Quick start

1. Prepare the environment (FPC/Lazarus, system or local dependencies) as
   described in `BUILD-INFO.md`. On ALT Linux, system-wide dependencies can
   be installed with `sudo ./install-system-deps.sh` and checked with
   `./check-system-deps.sh`; these scripts use ALT package names and
   `apt-get` and are intended for ALT Linux only.
2. Build DC and plugins:

   ```sh
   ./build.sh
   ```

3. Build the portable package and the plugins archive:

   ```sh
   ./package-portable.sh
   ./package-plugins.sh
   ```

The packaging scripts do not build FPC, Lazarus, DC or the plugins — they
only package existing build results. Source paths can be overridden with
the `DC_SRC` and `PLUGINS_SRC` variables; the output directory for the
archives is set with `OUT_DIR` (default: the parent directory,
`/home/iluha/_work/lazarus/_forks/DoubleCmd/`). `./build.sh` also moves
the `plugins/plugins-<date>-<arch>.tar.gz` archive created by
`plugins/build.sh` from the plugins directory into the parent directory.

## Ready artifacts (2026-12-20; refreshed 2026-12-25 with the gvfs fix)

Stored in the parent directory `../`:

- `doublecmd-1.3.0-gtk3.x86_64.tar.xz` — portable DC + all plugins;
- `doublecmd-plugins-master-005071c-x86_64-linux.tar.xz` — plugins only;
- `plugins-26.12.20-x86_64-linux.tar.gz` — archive created by
  `plugins/build.sh` and moved to `../`.

Checksums are in `SESSION-NOTES.md`.
