# Access violation при уничтожении TTempFileSystemFileSource с FPC 3.3.1

* Double Commander: 1.3.0 alpha, trunk `c9e07284c`, x86_64 Linux
* FPC: 3.3.1-51479bbf (trunk)
* Lazarus: 5.99 (trunk), GTK3

## Суть

На FPC 3.3.1 trunk Double Commander падает с access violation при
уничтожении `TTempFileSystemFileSource`. `TFileSource.Destroy` изменяет
отрицательный `RefCount` (`-1`) через `InterLockedIncrement` и
`InterLockedDecrement`, что вызывает повторный `Destroy`.

## Как повторить

1. Собрать Double Commander 1.3.0 trunk с FPC 3.3.1-51479bbf и
   Lazarus 5.99 (GTK3), с включённым debug-логом.
2. Выполнить сценарий, создающий и уничтожающий временные file source.
3. Наблюдать access violation.

## Ожидалось

`TTempFileSystemFileSource` создаётся и уничтожается штатно, без
access violation.

## Фактически

Перед падением в логе повторяются строки:

```text
Creating TTempFileSystemFileSource
Destroying TTempFileSystemFileSource when refcount=-1
Destroying TTempFileSystemFileSource when refcount=-1
Error: RefCount <> 0 for TTempFileSystemFileSource
```

## Предлагаемое исправление

Не изменять отрицательный `RefCount` в `TFileSource.Destroy`, а только
удалять экземпляр из `FileSourceManager`. Для `RefCount > 0` сохранить
прежнее предупреждение и работу со счётчиком.

Патч: `PATCH.diff` в этом каталоге.
