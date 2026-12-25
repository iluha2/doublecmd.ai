# Double Commander and plugin patches

One directory per patch. Each directory contains `PATCH.diff` (standard
`git diff -U3`, applied with `git apply -p1`), `README.md` with the
description, fix and verification, and issue drafts `ISSUE.md` (English)
and `ISSUE.ru.md` (Russian).

Active patches:

- [`dc_ipc_pipe_in_tempdir`](dc_ipc_pipe_in_tempdir/) — Double Commander:
  IPC pipe in a private `GetTempDir` subdirectory for FPC trunk.
- [`dc_filesource_refcount`](dc_filesource_refcount/) — Double Commander:
  fix double `Destroy` in `TFileSource` on FPC 3.3.1 trunk.
- [`dc_plugins_diskdir_fpc331`](dc_plugins_diskdir_fpc331/) — plugins:
  `wcx/diskdir` compatibility with FPC 3.3.1 (`DateUtils`).
- [`dc_plugins_gvfs_username`](dc_plugins_gvfs_username/) — plugins:
  `wfx/gvfs` include the saved username in sftp URIs for key-based GVfs
  authentication (SMB keeps using the `ask-password` callback).
- [`dc_plugins_gvfs_mount_context`](dc_plugins_gvfs_mount_context/) —
  plugins: `wfx/gvfs` run the mount loop on a private `GMainContext` so
  background mounts do not block the GTK main loop.

FPC and Lazarus are not patched: all fixes are made in Double Commander
and plugins. `build.sh` applies these patches before building.
