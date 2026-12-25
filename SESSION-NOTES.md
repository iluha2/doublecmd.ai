# Session log: Double Commander GTK3 + plugins build

A brief record of what was done on 2026-12-02, which decisions were made,
and which problems were encountered. The materials were moved to this
directory on 2026-12-20.

## Result of the previous build

- Double Commander: 1.3.0 alpha, trunk, commit `ac5ef6e`.
- Lazarus: 5.99.0.0 (main), built as `lazbuild`, LCL GTK3.
- Free Pascal: 3.3.1 (trunk), built from the GitHub mirror.
- Plugins: master snapshot of `doublecmd/plugins`, commit `605a29bf`
  (2026-09-06), 16 plugins.
- A portable directory and two archives were built (hashes below).

## Why GitHub mirrors

`svn.freepascal.org` did not resolve, so FPC trunk was taken from GitHub:
`https://github.com/fpc/FPCSource.git`. Lazarus came from GitLab, branch
`main`. Double Commander came from
`https://github.com/doublecmd/doublecmd.git`. Plugins came from
`https://github.com/doublecmd/plugins.git`.

## Building FPC and Lazarus

Bootstrap: the official FPC 3.2.2 x86_64 binary from SourceForge,
extracted locally. Root was not used.

```sh
make -j12 all PP=$PWD/build/fpc-bootstrap/bin/ppcx64
make install INSTALL_PREFIX=$PWD/build/fpc-trunk
```

Lazarus:

```sh
make -j12 lazbuild
```

`lazbuild` was invoked through the `build/bin/lazbuild` wrapper with
`--lazarusdir=<Lazarus directory>`.

## Required FPC patch

After the build DC crashed with:

```text
EIPCError: Characters / \ and : not allowed in server ID
```

Cause: in FPC trunk `TSimpleIPC.CheckServerID` rejected `/`, `\`, `:` on
all platforms, while on Unix ServerID is a pipe path. The patch allowed
those characters on Unix. After patching, `packages/fcl-process` was
rebuilt and the units were installed.

Later, on 2026-12-05, an equivalent fix appeared in FPC trunk (commit
`acfc281e`). The patch is no longer needed for current FPC trunk.

## Building Double Commander

```sh
./build.sh components gtk3
./build.sh doublecmd gtk3
./build.sh plugins gtk3
```

Verified:

- the binary links against `libgtk-3.so.0` and `libgdk-3.so.0`;
- the GUI starts;
- the version is determined from logs/`BUILD-INFO.md`, because DC does
  not support `--version`/`--help`: it prints information and starts the
  GUI.

## Packaging

`install/linux/install.sh` was not used: it handles the `*.so*` mask
poorly. The portable directory was assembled manually and then packed
into tar.xz. The packaging script is `package-portable.sh`.

## Building plugins

Built:

- WCX: `diskdir`;
- WDX: `crx_wdx`, `exif`, `ooinfo`, `ooxml`, `similarity`, `xpi_wdx`,
  `mediainfo`, `translitwdx`;
- WFX: `gvfs`, `rclone`;
- WLX: `fileinfo`, `gstplayer`, `logview`, `mpv_wayland`, `kate`.

Problems and solutions:

| Problem | Solution |
|---|---|
| `diskdir`: `LocalToEpoch`/`EpochToLocal` not found in FPC 3.3.1 | patch to `DateTimeToUnix`/`UnixToDateTime` + `DateUtils` |
| `crx_wdx`: no `cargo` | local `rustup` (minimal profile), built with `cargo build --release` |
| `gstplayer`: no GStreamer headers | GStreamer dev packages extracted into the local sysroot |
| `logview`, `mpv_wayland`, `kate`: no `cmake` | local CMake 4.5.1 |
| Qt6/KF6 dev packages missing | downloaded via `apt-get -d` and extracted into the local sysroot without root |
| `logview`: missing `absl` | added `libabseil-cpp-devel` |
| `mpv_wayland`: `mpv/client.h` not found | `mpv.pc` rewritten for the local sysroot |
| `mpv_wayland`: `-lmpv` not found | added `-L<sysroot>/usr/lib64` |
| `mpv_wayland`: RUNPATH points to build directory | rebuilt with `-DCMAKE_SKIP_RPATH=ON` |
| `kate`: missing KF6Parts/KF6KIO/Qt6Qml | added the corresponding dev packages |
| `kate`: CMake looks for `/usr/libexec/kf6/kconfig_compiler_kf6` | KF6 CMake config paths fixed to the local sysroot |
| `fileinfo`: no `upx` | built without compression |
| `logview`: build.sh expects `logviewer_wlx.wlx` | the actual `logviewer.wlx` is used |

## Historical artifacts and hashes

These files were produced in the previous session, but are no longer
present in the old directory `/home/iluha/_work/1`. The hashes are kept
for reference.

```text
bbf8002396bb3af89b03a255bb0c6c8c403f81236c5ec0d29539b89e577ed997  doublecmd-1.3.0-gtk3.x86_64.tar.xz
ccda3954151b4690524517777a5564e7c3138bc817f2770802894de346909715  doublecmd-plugins-master-605a29b-x86_64-linux.tar.xz
17b4a26531af5429b8cb7973b2344e17f12a112ebd5eb740515b6b0432a3e0bf  dist/doublecmd/doublecmd
```

## Known exit issue

When closing DC, the log receives an `EAccessViolation` from LCL
(`TControl.Destroy`, GTK3 accessibility) and from `DCDebug` during
finalization. The window closes normally and the process exits with code
0. This is not a build failure.

## Build of 2026-12-20

A rebuild in the new `doublecmd.ai` directory using the ready fpcup
builds:

- `/opt/fpcup/gtk3_trunk-trunk` — FPC `3.3.1-51479bbf`, Lazarus `5.99`;
- `/opt/fpcup/gtk3_trunk-trunk_dbg` — debug variant.

What changed compared to the previous session:

- The `../doublecmd` fork was first updated to upstream `c8da70d6a`, but
  at the owner's request (only the owner commits) was reset to
  `origin/master` `c9e07284c`; the final build used `c9e07284c`
  (Revision 13865).
- A new conflict with FPC trunk appeared: `PipeFileName` requires the
  IPC pipe to be inside `GetTempDir`, while DC uses `XDG_RUNTIME_DIR`.
  Instead of patching FPC, DC was fixed:
  `patches/dc_ipc_pipe_in_tempdir/PATCH.diff` moves the pipe to the
  private subdirectory `GetTempDir/doublecmd-<uid>` (0700, ownership and
  symlink checks via `lstat`), preserving the security properties of
  `XDG_RUNTIME_DIR` (DC left `/tmp` in 2019, Bug #2276). FPC and Lazarus
  remain unmodified (the early FPC patch was reverted, units restored).
- Moving the IPC fix to DC meant `fpc/bin/etc/fpc.cfg` no longer needed
  to be touched: direct `fpc` invocation is no longer used, and the file
  was deleted.
- Qt6/KF6/GStreamer/libmpv/libxml2 dev packages were extracted into
  `build/sysroot`; `/usr/...` paths in `.pc` and CMake files were
  rewritten to the sysroot, and missing runtime libraries were linked
  from the system.
- `PKG_CONFIG_SYSROOT_DIR` is not used: system GTK2/GLib `.pc` files
  must stay on system paths.

Gotchas:

- After changing FPC/units, old `.ppu` files remained in
  `../doublecmd/units/x86_64-linux-gtk3`, and the compiler failed with
  `Fatal: Internal error 200611031` in `udefaultplugins.pas`. Removing
  the units directory and doing a full rebuild fixes it.
- In `plugins/build.sh`, `logview` still installs `logviewer_wlx.wlx`;
  the actual `logviewer.wlx` is copied manually.
- `fileinfo` makes `build.sh` exit with code 127 because `upx` is
  missing, but the binary has already been built.

Verification: the portable DC starts and reaches the main window, no
`EIPCError`; the pipe is created at
`/tmp/.private/iluha/doublecmd-1000/doublecmd.pipe` (directory 0700,
pipe 0600) and removed on exit. With `TMPDIR` set to a separate directory
(with `TMP`/`TEMP` unset), the `doublecmd-1000` directory is created with
0700; if a symlink is substituted for it, DC fails with `EIPCError` and
the symlink target is not touched. Termination via `SIGTERM` still logs
the known `EAccessViolation` from LCL/DCDebug.

New artifacts (rebuilt on 2026-12-20 after the source commits and
translation of the packaging documentation; archives are written to the
parent directory `../` by default):

```text
a39974edefc1c5b7b299bf5437d7f1e76f40804aedb727115a8d399c2f0d244c  doublecmd-1.3.0-gtk3.x86_64.tar.xz
3e449c611afb70048204da06d5466d51381f0f8d8d7fdf4e775ca87084c3bbc9  doublecmd-plugins-master-005071c-x86_64-linux.tar.xz
```

## Debug IDE and project settings (2026-12-20)

- In the `/opt/fpcup/gtk3_trunk-trunk_dbg` environment only the packages
  `KASComp`, `GifView`, `viewerpackage` were installed (via
  `lazbuild --add-package` and rebuilding the IDE). Global settings were
  restored: `CompilerFilename` in `environmentoptions.xml` is
  `/opt/fpcup/gtk3_trunk-trunk_dbg/fpc/bin/x86_64-linux/fpc.sh`;
  in `debuggeroptions.xml`, `FpDebug` is active and `Standard GDB` is
  inactive (`/usr/bin/gdb` is available). Temporary wrappers
  `build/bin-dbg/{fpc,lazbuild}` were removed, and `build/bin-dbg` was
  removed from `PATH` in `env-dbg.sh`.
- DC project settings:
  - `../doublecmd/src/doublecmd.lpi` — all `SearchPaths` blocks have
    `<Libraries Value="../../doublecmd.ai/build/syslibs"/>`; `Debug` and
    `Debug + HeapTrc` modes use `DebugInfoType=dsDwarf3`.
  - `../doublecmd/src/doublecmd.lps` (ignored by `.gitignore`) — selects
    the project-level `Standard GDB` backend by UID
    `{F1FD9E1B-B01E-43D3-9DCC-5D319D3B0A58}` and the `Debug DC` run mode
    with
    `--config-dir=/home/iluha/_work/lazarus/_forks/DoubleCmd/doublecmd.ai/build/debug-run/cfg`,
    working directory
    `/home/iluha/_work/lazarus/_forks/DoubleCmd/doublecmd`. The
    `build/debug-run/cfg` config contains `gvfs.ini`/`iluha-deb`;
    `gvfs.wfx` was copied into `../doublecmd/plugins/wfx/gvfs/`.
- Verified: `env -i HOME=... PATH=/usr/local/bin:/usr/bin:/bin
  lazbuild --pcp=... --build-mode=Debug doublecmd.lpi` builds and links
  `../doublecmd/doublecmd` with the standard `fpc.sh`, parameters `-gw3`
  and `-Fl.../build/syslibs` (log `dist/build-debug-project-only.log`).
  The IDE with `--pcp` opens `src/doublecmd.lpi` without missing
  packages/components errors and closes without errors.
- `patches/dc_filesource_refcount/PATCH.diff` was applied to
  `../doublecmd`, and the debug binary was rebuilt from a clean
  environment (`dist/build-debug-project-only.log`, rc=0, 2026-12-20
  19:00). The user confirmed that the access violation with
  `TTempFileSystemFileSource` (`refcount=-1`) is fixed.
- Changes committed and pushed (2026-12-20):
  - `../doublecmd` `master`: `82dd08f57` (IPC pipe in `GetTempDir`),
    `7c2842423` (`TFileSource` refcount), `89493a6d1` (project settings
    in `src/doublecmd.lpi`);
  - `../plugins` `master`: `9cc17c4` (`diskdir`/FPC 3.3.1), `005071c`
    (`.gitignore`).
- The `patches/` directory was restructured after the example
  `/home/iluha/_work/ai/fpc_laz_update/_ai/patches/`: one directory per
  patch (`dc_ipc_pipe_in_tempdir`, `dc_filesource_refcount`,
  `dc_plugins_diskdir_fpc331`), containing `PATCH.diff`, `README.md`,
  `ISSUE.md` and `ISSUE.ru.md`; references in `build.sh`,
  `BUILD-INFO.md` and `SESSION-NOTES.md` were updated.

## Next steps

1. When changing FPC/Lazarus, delete `../doublecmd/units/x86_64-linux-gtk3`.
2. Do not patch FPC/Lazarus: handle FPC trunk specifics in DC and plugins
   (`patches/dc_ipc_pipe_in_tempdir/PATCH.diff`,
   `patches/dc_filesource_refcount/PATCH.diff`,
   `patches/dc_plugins_diskdir_fpc331/PATCH.diff`).
3. Run `./package-portable.sh` and `./package-plugins.sh`.

## Migration to system dependencies (2026-12-20)

The user installed the ALT Linux packages from `install-system-deps.sh`.
Verification with `check-system-deps.sh`: all commands, `pkg-config`
modules, Qt6/KF6/ECM CMake config files and unversioned
`/usr/lib64/libdbus-1.so`, `/usr/lib64/libsqlite3.so` are present.

Installed toolchain versions: CMake 3.31.7, ninja 1.12.2, rustc/cargo
1.97.0, UPX 3.96, GCC 13.2.1; `pkg-config` reports `dbus-1` 1.16.0,
`sqlite3` 3.53.3, `gtk+-2.0` 2.24.33, `gstreamer-1.0` /
`gstreamer-video-1.0` 1.26.10, `libxml-2.0` 2.12.10, `mpv` 2.5.0,
`absl_strings` 20250127.

Changes and verification:

- `../doublecmd/src/doublecmd.lpi`: removed all
  `<Libraries Value="../../doublecmd.ai/build/syslibs"/>` entries; system
  `libdbus-devel` and `libsqlite3-devel` provide the linker names.
  Committed and pushed as `f21102352` (`master`).
- `env.sh` and `env-dbg.sh` now only prepend the fpcup FPC/Lazarus
  binaries to `PATH`; all local sysroot/CMake/Rust/PKG_CONFIG/wrapper
  settings were removed.
- Debug DC build from a clean environment (without any local toolchain
  directory) succeeds: log `dist/system-debug-build.log`, `-gw3`, no
  local `-Fl` path, ELF with `with debug_info` (84 MB).
- Full release build via `./build.sh` from a clean environment succeeds:
  logs `dist/build-components.log`, `dist/build-doublecmd.log`,
  `dist/build-plugins.log`; no references to `build/sysroot`,
  `build/cmake`, `build/rust`, `build/syslibs` or `build/bin`. All 14
  binary plugins (including `logviewer.wlx`, `rich_editor_qt.wlx`,
  `mpv_wayland.wlx`, `gstreamer`/`fileinfo.wlx64`) and both Lua plugins
  are in `plugins/release`; `ldd` reports no missing libraries and no
  RPATH/RUNPATH into `build/`.
- `doublecmd.ai/build.sh` now refreshes the upstream
  `plugins-<date>-<arch>.tar.gz` archive after copying `logviewer.wlx`,
  so the archive is complete, and lists `.wlx64` in the final output.
- `upx` 3.96 still prints `bad DT_GNU_HASH` for `fileinfo.wlx64`; the
  uncompressed plugin binary is built and packaged normally.
- Removed the local toolchain/dependency cache: `build/sysroot`,
  `build/cmake`, `build/rust`, `build/rpms`, `build/bin`, `build/syslibs`
  (about 2.1 GB) and temporary `build/testconfig*`. Only
  `build/debug-run/cfg` (336 KB) remains for the debug run mode.
- `../plugins` source tree is unchanged (`005071c`); the generated
  `wfx/rclone/src/rclone.res` change from lazbuild was restored.

Release archives were rebuilt on 2026-12-20 with system dependencies
(stored in the parent directory `../`; they supersede the earlier
checksums):

```text
dad93f9c53a8d95108106c815bf7bda9c766e2c11f6b73a1cb44b3b196561436  doublecmd-1.3.0-gtk3.x86_64.tar.xz
bb9040c52432bedef1cb94c9b6ca2471ac5f0e6061f602e6560f39ecf5237757  doublecmd-plugins-master-005071c-x86_64-linux.tar.xz
1e855c742f1615220451ee74442bd938f97431e85e94201969298a484095ad34  plugins-26.12.20-x86_64-linux.tar.gz
```

## GVfs fixes (2026-12-25)

### sftp username in URI

Opening the saved `ascps-sql` gvfs connection failed with
`Permission denied` (`g_error_to_TVFSResult: code = 14`). The connection
uses `Host=sftp://ascps-sql`, `UserName=root`; `ssh root@ascps-sql`
works by key, but GVfs 1.58.5's OpenSSH-based sftp backend connected as
the local user because it does not call `ask-password` for username when
key authentication succeeds. `gio mount sftp://root@ascps-sql` works.

`patches/dc_plugins_gvfs_username/` adds the saved username to the URI
(`wfx/gvfs/src/gvfs.c`, `NetworkConnect`). The insertion is restricted to
`sftp://` URIs: an earlier all-scheme version broke SMB authentication
(`smb://DOM-INFO%5Cconsole@nas-backup/ascps-win` skipped the credentials
callback and failed with `g_error_to_TVFSResult: code = 0`). SMB must
keep using `ask-password`; with the original URI
`smb://nas-backup/ascps-win` the patched plugin supplies the saved
username/password there and mounts the share.

Verified with the WFX test harness using the real GVfs backend:

- `ascps-sql`: logs `NetworkConnect: Host = sftp://root@ascps-sql` and
  lists `/`; explicit username in `Host` is kept; a domain username is
  percent-encoded (`sftp://DOM-INFO%5Cconsole@nonexistent.invalid`);
- `ascps-backup`: logs `NetworkConnect: Host = smb://nas-backup/ascps-win`,
  asks for credentials via `ask-password`, mounts successfully and lists
  `#recycle` and `_backup_db`.

### Private GMainContext for mount operations

`patches/dc_plugins_gvfs_mount_context/` changes `vfs_handle_mount()` to
create a private `GMainContext`, push it as thread-default, run the mount
loop on it, then pop/unref it. Previously the nested `GMainLoop` used the
default GLib context from a WFX worker thread; the GTK3 main thread
blocked in `g_main_context_iteration(NULL, TRUE)` while worker threads
blocked in `TThread.Synchronize`, causing the hang and subsequent
`EAccessViolation`. The plugin was rebuilt with
`make -C wfx/gvfs/src clean all` and verified with the harness on sftp
and smb.

The user reported VPN drops while testing SMB; further interactive GUI
tests were stopped and all test processes/mounts were cleaned up. The
SMB reconnect path in the full GUI still needs confirmation after
restarting Double Commander with the rebuilt plugin.

The fixed `gvfs.wfx` (sha256
`f450a3913591d3ecae69afb3dc56ce13c95b6de7cb37af1dc1ae66dfe11c291f`)
was installed into `../plugins/wfx/gvfs/`, `../plugins/release/wfx/gvfs/`,
`../doublecmd/plugins/wfx/gvfs/`, `/opt/doublecmd/plugins/wfx/gvfs/` and
`dist/`; the three archives in `../` and the plugins release archive were
rebuilt. New checksums:

```text
082a9ec305c67e5056ae659494db6741531bb63cdcc52e6acf98ab926f210f91  doublecmd-1.3.0-gtk3.x86_64.tar.xz
f7978e0ccbaa51cb0353b6214984f8a2593d6f4d9953d81e5fa68f3cc659a6f3  doublecmd-plugins-master-005071c-x86_64-linux.tar.xz
e5a0e80fd853dea6a84033ffb4b7fab04f81a24b457d69b2e9a3da53ecea3202  plugins-26.12.20-x86_64-linux.tar.gz
```
