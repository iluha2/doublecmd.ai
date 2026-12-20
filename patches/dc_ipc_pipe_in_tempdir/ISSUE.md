# Double Commander fails to start with FPC 3.3.1: IPC pipe path is outside GetTempDir

* Double Commander: 1.3.0 alpha, trunk `c9e07284c`, x86_64 Linux
* FPC: 3.3.1-51479bbf (trunk)
* Lazarus: 5.99 (trunk), GTK3

## Summary

With current FPC trunk, Double Commander fails to start because
`TSimpleIPC` requires the Unix IPC pipe path to resolve inside
`GetTempDir`, while Double Commander creates its pipe in
`XDG_RUNTIME_DIR`.

## Steps to reproduce

1. Build Double Commander 1.3.0 trunk with FPC 3.3.1-51479bbf and
   Lazarus 5.99 (GTK3).
2. Start Double Commander.
3. Observe the startup failure.

## Expected

Double Commander starts and creates its IPC pipe in a private directory
protected from other users and symlink attacks.

## Actual

Startup fails with:

```text
EIPCError: Server ID "/run/user/1000/doublecmd.pipe"
does not resolve to a file below /tmp/.private/<user>/
```

## Proposed fix

Instead of patching FPC, place the pipe in a private per-user
subdirectory of `GetTempDir`: `GetTempDir/doublecmd-<uid>`, mode 0700,
verified with `lstat` to reject symlinks and foreign owners. This keeps
the security properties of `XDG_RUNTIME_DIR` (DC moved out of `/tmp` in
2019, Bug #2276).

Patch: `PATCH.diff` in this directory.
