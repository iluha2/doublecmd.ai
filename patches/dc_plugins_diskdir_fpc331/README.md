# dc_plugins_diskdir_fpc331 — `wcx/diskdir` compatibility with FPC 3.3.1

Target: Double Commander plugins (`../plugins`). Base: `master` `605a29b`.

## Problem

FPC trunk removed the obsolete `LocalToEpoch`/`EpochToLocal` functions
from `DateUtils`, so `wcx/diskdir/src/diskdir.dpr` no longer compiles.

## Fix

In `wcx/diskdir/src/diskdir.dpr` they are replaced with:

- `DateTimeToUnix(EncodeDateTime(...), False)`;
- `DecodeDateTime(UnixToDateTime(P, False), ...)`.

The `DateUtils` unit was added as well. The patch changes one file:
`wcx/diskdir/src/diskdir.dpr`.

Status: applied and pushed to `../plugins` (`master`), commit `9cc17c4`.

## Applying and testing

Apply in the `../plugins` directory:

```sh
cd ../plugins
git apply --check ../doublecmd.ai/patches/dc_plugins_diskdir_fpc331/PATCH.diff
git apply ../doublecmd.ai/patches/dc_plugins_diskdir_fpc331/PATCH.diff
```

After applying, rebuild the `diskdir` plugin; verified as part of the
release build of all 16 plugins.
