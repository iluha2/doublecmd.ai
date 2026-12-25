# dc_plugins_gvfs_username — include the saved username in sftp GVfs URIs

Target: Double Commander plugins (`../plugins`). Base: `master` `005071c`.

## Problem

With GVfs 1.58.5 the sftp backend uses the OpenSSH client instead of
libssh2. When authentication succeeds with an SSH key it may connect
without emitting `ask-password`, so the username saved in the plugin
connection (`Connection*UserName=root`) is never applied. The URI stays
`sftp://ascps-sql`, GVfs tries the local user (`iluha`), and opening the
resource fails with `Permission denied` (`G_IO_ERROR_PERMISSION_DENIED`,
code 14):

```text
NetworkConnect: Host = sftp://ascps-sql
(II) NetworkConnect: opening URI 'sftp://ascps-sql'
...
(EE) Error mounting location: Доступ запрещён
g_error_to_TVFSResult: code = 14
```

`ssh root@ascps-sql` and `gio mount sftp://root@ascps-sql` work because
root is authorized by key.

## Fix

Add `BuildConnectionUri` and use it in `NetworkConnect` to build the URI
from `Connection->Host` and `Connection->UserName`: if the username is
non-empty, not `anonymous`, and the URI has no userinfo yet, insert the
percent-escaped username into the authority part before passing the URI
to `g_file_new_for_commandline_arg`. An explicit username already present
in `Host` is preserved.

The username is inserted **only for `sftp://` URIs**. Inserting it for
SMB breaks authentication: an attempt with
`smb://DOM-INFO%5Cconsole@nas-backup/ascps-win` made GVfs skip the
`ask-password` credentials path and failed after ~17 s with an SMB auth
error (`g_error_to_TVFSResult: code = 0`). SMB (and other backends)
request credentials through `ask-password`, where the plugin supplies the
saved username and password. The patch changes one file:
`wfx/gvfs/src/gvfs.c`.

## Applying and testing

Apply in the `../plugins` directory:

```sh
cd ../plugins
git apply --check ../doublecmd.ai/patches/dc_plugins_gvfs_username/PATCH.diff
git apply ../doublecmd.ai/patches/dc_plugins_gvfs_username/PATCH.diff
make -C wfx/gvfs/src clean all
```

Verified with the WFX test harness using the real GVfs backend:

- `ascps-sql` (`Host=sftp://ascps-sql`, `UserName=root`): the patched
  plugin logs `NetworkConnect: Host = sftp://root@ascps-sql` and lists the
  remote `/`; the old binary fails with code 14.
- explicit username (`Host=sftp://root@ascps-sql`): the URI is unchanged
  and the connection lists `/`.
- username escaping (`sftp://nonexistent.invalid`,
  `UserName=DOM-INFO\console`): logs
  `sftp://DOM-INFO%5Cconsole@nonexistent.invalid`.
- `ascps-backup` (`Host=smb://nas-backup/ascps-win`): logs
  `NetworkConnect: Host = smb://nas-backup/ascps-win` (unchanged), GVfs
  emits `ask-password`, the plugin supplies the saved username/password,
  the mount succeeds and the directory lists `#recycle` and
  `_backup_db`. This confirms the sftp-only restriction restores SMB
  authentication.
