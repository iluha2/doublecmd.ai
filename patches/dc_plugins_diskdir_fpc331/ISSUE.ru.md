# Плагин diskdir не собирается с FPC 3.3.1: LocalToEpoch/EpochToLocal не найдены

* Double Commander plugins: master `605a29b`, x86_64 Linux
* FPC: 3.3.1-51479bbf (trunk)
* Lazarus: 5.99 (trunk)

## Суть

Плагин `wcx/diskdir` не собирается с текущим FPC trunk, потому что
устаревшие функции `LocalToEpoch` и `EpochToLocal` удалены из
`DateUtils`.

## Как повторить

1. Получить репозиторий `doublecmd/plugins` на master `605a29b`.
2. Собрать плагин `wcx/diskdir` с FPC 3.3.1-51479bbf.
3. Наблюдать ошибки компиляции.

## Ожидалось

Плагин `diskdir` собирается успешно.

## Фактически

Компиляция завершается ошибкой: `LocalToEpoch` и `EpochToLocal` не
найдены.

## Предлагаемое исправление

Использовать `DateTimeToUnix(EncodeDateTime(...), False)` в `PackTime`
и `DecodeDateTime(UnixToDateTime(P, False), ...)` в `UnpackTime`,
добавив `DateUtils` в uses.

Патч: `PATCH.diff` в этом каталоге.
