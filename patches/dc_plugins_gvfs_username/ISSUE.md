# gvfs plugin cannot open sftp connection with saved username when GVfs authenticates by SSH key

* Double Commander: 1.3.0 alpha, trunk `c9e07284c`, x86_64 Linux
* Double Commander plugins: master `005071c`
* GVfs: 1.58.5 (OpenSSH-based sftp backend)

## Summary

A saved gvfs connection with a username different from the local user
fails to open with `Permission denied` when the GVfs sftp backend can
authenticate with an SSH key without asking for a username. The plugin
supplies `UserName` only from the `ask-password` callback, which is not
called in this case, so the username is dropped.

## Steps to reproduce

1. Configure a gvfs connection with `Host=sftp://ascps-sql`,
   `UserName=root`, where `ssh root@ascps-sql` works by key but the local
   user has no access.
2. Open the connection in Double Commander.

## Expected

The connection opens as `root` (equivalent to
`gio mount sftp://root@ascps-sql`).

## Actual

```text
NetworkConnect: Host = sftp://ascps-sql
(II) NetworkConnect: opening URI 'sftp://ascps-sql'
...
(EE) Error mounting location: Доступ запрещён
g_error_to_TVFSResult: code = 14
```

## Proposed fix

For `sftp://` URIs include the configured username in the URI passed to
GVfs, preserving a username already present in `Host` and skipping
`anonymous` login. Other schemes (notably `smb://`) must keep using the
`ask-password` credentials callback, because embedding a username in an
SMB URI breaks authentication.

Patch: `PATCH.diff` in this directory.
