# diskdir plugin fails to compile with FPC 3.3.1: LocalToEpoch/EpochToLocal not found

* Double Commander plugins: master `605a29b`, x86_64 Linux
* FPC: 3.3.1-51479bbf (trunk)
* Lazarus: 5.99 (trunk)

## Summary

The `wcx/diskdir` plugin does not compile with current FPC trunk because
the obsolete `LocalToEpoch` and `EpochToLocal` functions were removed
from `DateUtils`.

## Steps to reproduce

1. Check out the `doublecmd/plugins` repository at master `605a29b`.
2. Build the `wcx/diskdir` plugin with FPC 3.3.1-51479bbf.
3. Observe the compilation errors.

## Expected

The `diskdir` plugin builds successfully.

## Actual

Compilation fails because `LocalToEpoch` and `EpochToLocal` are not
found.

## Proposed fix

Use `DateTimeToUnix(EncodeDateTime(...), False)` in `PackTime` and
`DecodeDateTime(UnixToDateTime(P, False), ...)` in `UnpackTime`, and add
`DateUtils` to the uses clause.

Patch: `PATCH.diff` in this directory.
