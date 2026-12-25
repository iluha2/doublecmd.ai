# dc_plugins_gvfs_mount_context — mount GVfs connections on a private GMainContext

Target: Double Commander plugins (`../plugins`). Base: `master` `005071c`.

## Problem

`vfs_handle_mount()` created its nested loop with
`g_main_loop_new(NULL, FALSE)` and ran it on the default GLib main context
from whichever WFX worker thread happened to connect a network resource.
Double Commander (GTK3) waits for messages with
`g_main_context_iteration(NULL, TRUE)` on the main thread. Running the
default context in a worker conflicts with the GTK loop: the UI hangs,
the main thread blocks trying to acquire the default context, and worker
threads block in `TThread.Synchronize` while plugin callbacks try to show
password prompts or error message boxes, producing a deadlock.

## Fix

Create a private `GMainContext` for each mount operation, push it as the
thread-default context, run the temporary `GMainLoop` on it, then pop and
unref it. Password/question callbacks and the completion callback are
delivered on that private loop without touching the GTK main context.

## Verification

The patched plugin was rebuilt with `make -C wfx/gvfs/src clean all` and
tested with the WFX harness against the real GVfs backends:

- sftp `ascps-sql` mounts and lists `/`;
- smb `ascps-backup` mounts (using the saved credentials via
  `ask-password`) and lists the share root;
- the mount operation no longer iterates the default GLib context on any
  background thread.

Interactive GUI verification of the SMB reconnect path was stopped to
avoid further interfering with the VPN connection; no background test
processes or SMB mounts were left running.
