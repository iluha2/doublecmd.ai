# dc_filesource_refcount — double `Destroy` in `TFileSource`

Target: Double Commander (`../doublecmd`). Base: `master` `c9e07284c`.

## Problem

On FPC 3.3.1 trunk `_Release` sets `frefcount := -1` before calling
`Destroy`, while the old `TFileSource.Destroy` code with
`InterLockedIncrement(frefcount)`/`InterLockedDecrement(frefcount)` called
`Destroy` a second time. The log before the crash:

```text
Destroying TTempFileSystemFileSource when refcount=-1
Destroying TTempFileSystemFileSource when refcount=-1
Error: RefCount <> 0 for TTempFileSystemFileSource
```

## Fix

The patch changes the check to `RefCount > 0` and does not touch the
counter when `RefCount` is negative, so
`FileSourceManager.Remove(Self)` does not trigger a recursive `Destroy`.
The patch changes one file: `src/filesources/ufilesource.pas`.

Status: applied and pushed to `../doublecmd` (`master`), commit
`7c2842423`.

## Applying and testing

Apply in the `../doublecmd` directory:

```sh
cd ../doublecmd
git apply --check ../doublecmd.ai/patches/dc_filesource_refcount/PATCH.diff
git apply ../doublecmd.ai/patches/dc_filesource_refcount/PATCH.diff
```

The user confirmed on the debug binary that the
`Creating TTempFileSystemFileSource` / `Destroying ... when refcount=-1`
cycles pass without an access violation.
