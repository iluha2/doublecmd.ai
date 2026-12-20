# Double Commander не запускается с FPC 3.3.1: путь к IPC-pipe вне GetTempDir

* Double Commander: 1.3.0 alpha, trunk `c9e07284c`, x86_64 Linux
* FPC: 3.3.1-51479bbf (trunk)
* Lazarus: 5.99 (trunk), GTK3

## Суть

В текущем FPC trunk `TSimpleIPC` требует, чтобы путь к Unix IPC-pipe
находился внутри `GetTempDir`, а Double Commander создаёт pipe в
`XDG_RUNTIME_DIR`.

## Как повторить

1. Собрать Double Commander 1.3.0 trunk с FPC 3.3.1-51479bbf и
   Lazarus 5.99 (GTK3).
2. Запустить Double Commander.
3. Наблюдать падение при запуске.

## Ожидалось

Double Commander запускается и создаёт IPC-pipe в приватном каталоге,
защищённом от других пользователей и подмены symlink.

## Фактически

Запуск завершается с ошибкой:

```text
EIPCError: Server ID "/run/user/1000/doublecmd.pipe"
does not resolve to a file below /tmp/.private/<user>/
```

## Предлагаемое исправление

Вместо патчинга FPC разместить pipe в приватном подкаталоге
`GetTempDir`: `GetTempDir/doublecmd-<uid>`, права 0700, проверка через
`lstat`, что это не symlink и владелец — текущий пользователь. Так
сохраняются свойства безопасности `XDG_RUNTIME_DIR` (DC ушёл из `/tmp`
в 2019 году, Bug #2276).

Патч: `PATCH.diff` в этом каталоге.
