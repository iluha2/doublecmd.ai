# dc_ipc_pipe_in_tempdir — IPC pipe in `GetTempDir`

Target: Double Commander (`../doublecmd`). Base: `master` `c9e07284c`.

## Problem

In FPC trunk (2026-12-20) `PipeFileName` in
`packages/fcl-process/src/unix/simpleipc.inc` requires the IPC pipe path
to be inside `GetTempDir`. Double Commander kept the pipe in
`XDG_RUNTIME_DIR` (`/run/user/<uid>/doublecmd.pipe`), so startup failed
with:

```text
EIPCError: Server ID "/run/user/1000/doublecmd.pipe"
does not resolve to a file below /tmp/.private/<user>/
```

## Fix

The patch does not just move the pipe to `GetTempDir`; it creates a
private subdirectory `doublecmd-<uid>` with mode 0700 there, verifies via
`lstat` that it is not a symlink and is owned by the current user (fixing
permissions to 0700 if needed), and places the pipe inside it:

```pascal
Result:= IncludeTrailingPathDelimiter(ExpandFileName(GetTempDir)) +
         'doublecmd-' + IntToStr(fpGetUID) + PathDelim + FileName;
```

The patch changes one file: `src/platform/unix/upipeserver.pas`.

Status: applied and pushed to `../doublecmd` (`master`), commit
`82dd08f57`.

## Applying and testing

Apply in the `../doublecmd` directory:

```sh
cd ../doublecmd
git apply --check ../doublecmd.ai/patches/dc_ipc_pipe_in_tempdir/PATCH.diff
git apply ../doublecmd.ai/patches/dc_ipc_pipe_in_tempdir/PATCH.diff
```

After applying, remove `../doublecmd/units/x86_64-linux-gtk3` and rebuild
DC. The pipe is created at
`/tmp/.private/<user>/doublecmd-<uid>/doublecmd.pipe` (or under
`$TMP`/`$TMPDIR` if set), the directory is `0700`, the pipe is `0600`.
If a symlink is substituted for the directory, DC exits with `EIPCError`
and the symlink target is not touched.
