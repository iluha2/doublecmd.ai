# Double Commander 1.3.0 alpha — GTK3 (trunk build)

Build materials for Double Commander with GTK3 and plugins.

- Built on 2026-12-20 on ALT Workstation K 11.5 (x86_64).
- Sources are forks in sibling directories:
  - `../doublecmd` — `master` `89493a6d1` (2026-12-20), based on upstream `c9e07284c`, Revision 13865;
  - `../plugins` — `master` `005071c` (2026-12-20), based on upstream `605a29bf` (2026-09-06).
- Toolchain: fpcup builds
  `/opt/fpcup/gtk3_trunk-trunk` (release) and
  `/opt/fpcup/gtk3_trunk-trunk_dbg` (debug).

## Components

| Component | Version / revision | Directory |
|---|---|---|
| Double Commander | 1.3.0 alpha, trunk `89493a6d1` (based on `c9e07284c`, + IPC and refcount fixes) | `../doublecmd` |
| Double Commander plugins | master `005071c` (based on `605a29bf`, 2026-09-06, + diskdir fix) | `../plugins` |
| Lazarus | 5.99.0.0 (trunk, fpcup) | `/opt/fpcup/gtk3_trunk-trunk/lazarus` |
| Free Pascal | 3.3.1-51479bbf (2026-12-20, trunk, fpcup) | `/opt/fpcup/gtk3_trunk-trunk/fpc` |
| GTK | 3.24.52 (GTK3 widgetset) | system |

The archives are produced by `package-portable.sh` and
`package-plugins.sh`; by default they are written to the parent directory
`../` (override with `OUT_DIR`). The archive created by `plugins/build.sh`
(`plugins-<date>-<arch>.tar.gz`) is moved to the same parent directory by
the top-level `build.sh`.

## How it was built

The build environment is `env.sh`. It adds the wrapper scripts
`build/bin/fpc` and `build/bin/lazbuild` (which pass
`-Fl<sysroot>/usr/lib64`), local `cmake` and Rust to `PATH`, and points
`pkg-config` at the local sysroot.

```sh
. env.sh
cd ../doublecmd
./build.sh components gtk3
./build.sh doublecmd gtk3
```

Double Commander is built with `lazbuild` from the fpcup build, GTK3
widgetset, release mode. The `units/x86_64-linux-gtk3` directory is removed
before a clean build: old `.ppu` files can cause
`Fatal: Internal error 200611031` after changing the FPC/Lazarus version.

### System dependencies (ALT Linux only)

`install-system-deps.sh` and `check-system-deps.sh` install and verify the
system-wide build dependencies. **They are written for ALT Linux only**:
the package names and `apt-get` usage follow ALT conventions (target
tested: ALT Workstation K 11.5 / p11, x86_64). On other distributions use
the equivalent packages of that distribution; the install script refuses
to run on non-ALT systems.

```sh
sudo ./install-system-deps.sh
./check-system-deps.sh
```

The install script installs the base toolchain, CMake, ninja, Rust
(`rust`, which pulls `rustc` and `rust-cargo`), upx, `libdbus-devel`,
`libsqlite3-devel`, `libxml2-devel`, `extra-cmake-modules`,
`libgtk+2-devel`, `gstreamer1.0-devel`, `gst-plugins1.0-devel`,
`libmpv-devel`, `qt6-base-devel`, `qt6-declarative-devel`,
`libabseil-cpp-devel` and the KF6 development packages
(`kf6-kconfig-devel`, `kf6-ktexteditor-devel`, `kf6-kparts-devel`,
`kf6-kio-devel`); apt-get resolves the remaining transitive dependencies.
The check script verifies the commands, `pkg-config` modules, Qt6/KF6/ECM
CMake configs and unversioned `libdbus-1.so`/`libsqlite3.so` libraries.

The local copies under `build/` (sysroot, CMake, Rust, RPM cache,
`syslibs`) are still used by `env.sh` and `env-dbg.sh` until the build
with system dependencies is verified; they can be removed afterwards.

### Local sysroot for development packages

Qt6/KF6/GStreamer/libmpv/libxml2 development packages are downloaded
without root:

```sh
apt-get -o Dir::Cache=$PWD/aptcache \
        -o Dir::Cache::archives=$PWD/aptcache/archives \
        -d install -y gstreamer1.0-devel gst-plugins1.0-devel libxml2-devel \
        qt6-base-devel qt6-declarative-devel libmpv-devel extra-cmake-modules \
        kf6-ktexteditor-devel kf6-kconfig-devel kf6-kparts-devel kf6-kio-devel \
        libabseil-cpp-devel
```

RPMs are extracted into `build/sysroot`, after which:

- `/usr/...` paths in `.pc` and `CMake` files are rewritten to
  `<sysroot>/usr/...`;
- missing runtime libraries (already present on the system) are supplied
  as symbolic links from `/usr/lib64`;
- `PKG_CONFIG_SYSROOT_DIR` is not used so that system `.pc` files
  (GTK2, GLib) keep pointing to system headers.

### Debug build and IDE

The debug IDE uses the profile
`/opt/fpcup/gtk3_trunk-trunk_dbg/config_lazarus`:

```sh
/opt/fpcup/gtk3_trunk-trunk_dbg/lazarus/lazarus \
  --pcp=/opt/fpcup/gtk3_trunk-trunk_dbg/config_lazarus \
  ../doublecmd/src/doublecmd.lpi
```

(or the `Lazarus dbg.desktop` shortcut). The only change to the IDE
environment settings is the installation of the design-time packages
`KASComp`, `GifView`, `viewerpackage` (required by the `fmain` form). The
compiler in the environment is the standard
`/opt/fpcup/gtk3_trunk-trunk_dbg/fpc/bin/x86_64-linux/fpc.sh`, and the
active default debugger is `Standard FpDebug`. Everything related to
building and debugging DC is configured at the project level:

- `../doublecmd/src/doublecmd.lpi`: `<Libraries Value="../../doublecmd.ai/build/syslibs"/>`
  was added to every `SearchPaths` block (the `build/syslibs` directory
  contains symlinks to `libdbus-1.so` and `libsqlite3.so`), so `-Fl` is
  not needed in the IDE settings or wrappers. After installing
  `libdbus-devel` and `libsqlite3-devel` system-wide, this entry and the
  wrappers are no longer needed and can be removed.
- `Debug` and `Debug + HeapTrc` modes use `DebugInfoType=dsDwarf3`: the
  FPC 3.3.1 debug build with `-gw2` (`dsDwarf2Set`) fails to link with
  `undefined reference to DBG2_$SYSTEM_$$_IUNKNOWN`. Lazarus passes `-gw3`
  from `dsDwarf3`.
- `../doublecmd/src/doublecmd.lps` (a local session file ignored by git)
  selects the Standard GDB backend at the project level by UID
  `{F1FD9E1B-B01E-43D3-9DCC-5D319D3B0A58}` (the global
  `debuggeroptions.xml` is unchanged) and defines the `Debug DC` run mode:
  `--config-dir=<ai>/build/debug-run/cfg`, working directory
  `../doublecmd`. `build/debug-run/cfg` contains an isolated config with
  `gvfs.ini`/`iluha-deb`; `gvfs.wfx` is in
  `../doublecmd/plugins/wfx/gvfs/`.

Building the debug DC without wrappers, from a clean environment:

```sh
cd ../doublecmd/src
env -i HOME="$HOME" USER="$USER" PATH=/usr/local/bin:/usr/bin:/bin \
  /opt/fpcup/gtk3_trunk-trunk_dbg/lazarus/lazbuild \
  --pcp=/opt/fpcup/gtk3_trunk-trunk_dbg/config_lazarus \
  --build-mode=Debug doublecmd.lpi
```

Verified on 2026-12-20: log `dist/build-debug-project-only.log`, compiler
is the standard `fpc.sh`, final link options include `-gw3` and
`-Fl.../build/syslibs`; `../doublecmd/doublecmd` is built with DWARF
(`with debug_info`). The wrappers `build/bin-dbg/{fpc,lazbuild}` were
removed, and `env-dbg.sh` no longer adds `build/bin-dbg` to `PATH`.

### Plugins

```sh
. env.sh
cd ../plugins
./build.sh
```

`plugins/build.sh` builds everything except `logviewer.wlx`: upstream
installs `logviewer_wlx.wlx`, while CMake produces `logviewer.wlx`. After
the build, copy the file manually:

```sh
install -m644 wlx/logview/build/logviewer.wlx release/wlx/logview/
```

`fileinfo` is built without `upx` (the utility is not installed) —
`build.sh` exits with code 127 during compression, but the binary has
already been created.

## Local patches

FPC and Lazarus are used without local patches. All fixes caused by FPC
trunk behaviour are made in Double Commander or the plugins. The active
patches live in `patches/<slug>/` (`PATCH.diff`, `README.md`,
`ISSUE.md`, `ISSUE.ru.md`).

### DC: IPC pipe in GetTempDir

`patches/dc_ipc_pipe_in_tempdir/PATCH.diff` (applied in `../doublecmd` by
commit `82dd08f57`)

In FPC trunk (2026-12-20) `PipeFileName` in
`packages/fcl-process/src/unix/simpleipc.inc` requires the IPC pipe path
to be inside `GetTempDir`. Double Commander kept the pipe in
`XDG_RUNTIME_DIR` (`/run/user/<uid>/doublecmd.pipe`), so startup failed
with:

```text
EIPCError: Server ID "/run/user/1000/doublecmd.pipe"
does not resolve to a file below /tmp/.private/<user>/
```

DC intentionally moved from `/tmp` to `XDG_RUNTIME_DIR` back in 2019
(Bug #2276 "Insecure use of /tmp"): `XDG_RUNTIME_DIR` is a private
per-user directory (0700), protected from symlink/FIFO substitution and
cleaned up on session exit. Therefore the patch does not just move the
pipe to `GetTempDir`; it creates a private subdirectory `doublecmd-<uid>`
with mode 0700 there, verifies via `lstat` that it is not a symlink and is
owned by the current user (fixing permissions to 0700 if needed), and
places the pipe inside it:

```pascal
Result:= IncludeTrailingPathDelimiter(ExpandFileName(GetTempDir)) +
         'doublecmd-' + IntToStr(fpGetUID) + PathDelim + FileName;
```

The patch file changes `../doublecmd/src/platform/unix/upipeserver.pas`.
After applying the patch, remove `../doublecmd/units/x86_64-linux-gtk3`
and rebuild DC. The pipe is created at
`/tmp/.private/<user>/doublecmd-<uid>/doublecmd.pipe` (or under
`$TMP`/`$TMPDIR` if set), the directory is `0700`, the pipe is `0600`.
If a symlink is substituted for the directory, DC exits with `EIPCError`
and the symlink target is not touched.

### DC: TFileSource refcount on FPC 3.3.1

`patches/dc_filesource_refcount/PATCH.diff` (applied in `../doublecmd` by
commit `7c2842423`)

On FPC 3.3.1 trunk `_Release` sets `frefcount := -1` before calling
`Destroy`, while `TFileSource.Destroy` called
`InterLockedIncrement(frefcount)`/`InterLockedDecrement(frefcount)`, which
triggered `Destroy` a second time. The log before the crash contained:

```text
Destroying TTempFileSystemFileSource when refcount=-1
Destroying TTempFileSystemFileSource when refcount=-1
Error: RefCount <> 0 for TTempFileSystemFileSource
```

The patch checks `RefCount > 0` and does not touch the counter when
`RefCount` is negative, so `FileSourceManager.Remove(Self)` does not
trigger a recursive `Destroy`. The patch changes
`../doublecmd/src/filesources/ufilesource.pas`. Verified on the debug
binary: the `TTempFileSystemFileSource` create/destroy cycle passes
without an access violation.

### Historical FPC patches (removed, not applied)

The `fpc-trunk-simpleipc-unix-serverid.patch` patch was removed: current
FPC trunk (`51479bbf`) no longer rejects `/ \ :` in
`TSimpleIPC.CheckServerID` on Unix (fixed upstream in commit `acfc281e`,
2026-12-05). The intermediate `fpc-trunk-ipc-allow-xdg-runtime-dir.patch`
was also removed: the `dc_ipc_pipe_in_tempdir/PATCH.diff` DC patch is
used instead of patching FPC. Changes in
`/opt/fpcup/gtk3_trunk-trunk` were reverted.

### Plugins: diskdir and FPC 3.3.1

`patches/dc_plugins_diskdir_fpc331/PATCH.diff` (applied in `../plugins` by
commit `9cc17c4`)

FPC trunk removed the obsolete `LocalToEpoch`/`EpochToLocal` functions
from `DateUtils`. In `wcx/diskdir/src/diskdir.dpr` they are replaced with:

- `DateTimeToUnix(EncodeDateTime(...), False)`;
- `DecodeDateTime(UnixToDateTime(P, False), ...)`.

The `DateUtils` unit was added as well. The patch is applied to
`../plugins`.

## Plugins from the doublecmd/plugins repository

Built from master snapshot `005071c` (based on `605a29bf`, 2026-09-06). Contents:

- **WCX:** `diskdir`
- **WDX:** `crx_wdx`, `exif`, `mediainfo`, `ooinfo`, `ooxml`, `similarity`,
  `translitwdx`, `xpi_wdx`
- **WFX:** `gvfs`, `rclone`
- **WLX:** `fileinfo`, `gstplayer`, `logview`, `mpv_wayland`, `kate`

How they were built:

1. FPC plugins (`diskdir`, `exif`, `ooinfo`, `ooxml`, `similarity`,
   `xpi_wdx`, `gvfs`, `rclone`) — via `lazbuild`/`make` with FPC 3.3.1.
2. `crx_wdx` — Rust; local `rustup` in `build/rust`.
3. `fileinfo`, `gstplayer` — `gcc` + GTK2; for `gstplayer`, GStreamer 1.0
   headers from the local sysroot.
4. `logview`, `mpv_wayland`, `kate` — CMake + Qt6/KF6 from the sysroot.
   `logview` downloads `re2` via `FetchContent` during configuration.
5. `mediainfo`, `translitwdx` — Lua scripts, no compilation required.

Runtime dependencies of the Qt plugins on the target system:

- `logview` — Qt6, libabseil;
- `mpv_wayland` — Qt6, `libmpv`;
- `kate` — Qt6, KF6 TextEditor/Parts/XmlGui;
- `gstplayer` — GStreamer 1.0, GTK2.

### Plugin build notes

- `fileinfo` is built without `upx`; the binary is not compressed.
- Upstream `build.sh` expects `logviewer_wlx.wlx` for `logview`, while
  CMake produces `logviewer.wlx`; the package contains the actually built
  `logviewer.wlx`.
- Absolute `/usr/libexec/kf6` paths in the KF6 CMake configs were fixed in
  the local sysroot. This is a sysroot change, not a plugin source change.
- Built Qt plugins have no RPATH and do not contain the sysroot path.

## Known upstream issue (does not affect startup)

When exiting DC trunk built with Lazarus 5.99, the log receives an
`EAccessViolation` from LCL (`TControl.Destroy`, releasing
`FAccessibleObject` with GTK3) and from `DCDebug` during finalization.
The process exits with code 0 and the window closes normally. This is a
mismatch between recent Lazarus/FPC trunk versions and DC, not a build
failure.

## Verification and artifacts

Starting `dist/doublecmd/doublecmd` with a separate `--config-dir` reaches
the main window; there is no `EIPCError`.

Checksums of the ready archives are recorded in `SESSION-NOTES.md` so
that `BUILD-INFO.md`, which is included in the archives, does not need to
be changed.
