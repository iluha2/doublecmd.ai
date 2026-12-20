# Access violation when destroying TTempFileSystemFileSource with FPC 3.3.1

* Double Commander: 1.3.0 alpha, trunk `c9e07284c`, x86_64 Linux
* FPC: 3.3.1-51479bbf (trunk)
* Lazarus: 5.99 (trunk), GTK3

## Summary

On FPC 3.3.1 trunk, Double Commander crashes with an access violation
when a `TTempFileSystemFileSource` is destroyed. `TFileSource.Destroy`
modifies a negative `RefCount` (`-1`) with `InterLockedIncrement` and
`InterLockedDecrement`, which triggers `Destroy` a second time.

## Steps to reproduce

1. Build Double Commander 1.3.0 trunk with FPC 3.3.1-51479bbf and
   Lazarus 5.99 (GTK3), with debug logging enabled.
2. Use a scenario that creates and destroys temporary file sources.
3. Observe the access violation.

## Expected

`TTempFileSystemFileSource` is created and destroyed normally without an
access violation.

## Actual

The log contains repeating lines before the crash:

```text
Creating TTempFileSystemFileSource
Destroying TTempFileSystemFileSource when refcount=-1
Destroying TTempFileSystemFileSource when refcount=-1
Error: RefCount <> 0 for TTempFileSystemFileSource
```

## Proposed fix

Do not modify a negative `RefCount` in `TFileSource.Destroy`; just remove
the instance from `FileSourceManager`. For `RefCount > 0`, keep the
existing warning and reference-count handling.

Patch: `PATCH.diff` in this directory.
