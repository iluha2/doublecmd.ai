# gvfs WFX plugin deadlocks GTK main loop when mounting from a worker thread

* Double Commander: 1.3.0 alpha, trunk `f21102352`, x86_64 Linux, GTK3
* Double Commander plugins: master `005071c`
* GVfs: 1.58.5

## Summary

When a saved GVfs network connection (for example SMB `ascps-backup`) is
opened from a background file-view worker thread, the plugin's
`vfs_handle_mount()` runs a nested `GMainLoop` on the default GLib main
context. The main thread's GTK loop then blocks trying to acquire the
same context, while worker threads block in `TThread.Synchronize`
waiting for the main thread to display error/password dialogs. Double
Commander appears frozen and may later log `EAccessViolation`.

## Steps to reproduce

1. Open a saved Gvfs connection whose mount blocks or fails (for example
   an SMB share over a slow VPN link), with background file listing
   enabled.
2. Wait for the mount/authentication attempt to finish or fail.

## Expected

The mount attempt runs without blocking the GTK main loop; error and
password dialogs continue to work.

## Actual

The main thread is blocked in `g_main_context_iteration(NULL, TRUE)`
inside `TGtk3WidgetSet.AppWaitMessage`; worker threads are blocked in
`TThread.Synchronize` inside `TDialogMainThread` message boxes.

## Proposed fix

Run the mount operation on a private `GMainContext` pushed with
`g_main_context_push_thread_default()`, and pop/unref it after the loop
exits.

Patch: `PATCH.diff` in this directory.
