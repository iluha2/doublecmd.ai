# Плагин gvfs не открывает sftp-соединение с сохранённым пользователем, если GVfs входит по SSH-ключу

* Double Commander: 1.3.0 alpha, trunk `c9e07284c`, x86_64 Linux
* Double Commander plugins: master `005071c`
* GVfs: 1.58.5 (sftp через OpenSSH)

## Суть

Сохранённое соединение gvfs с именем пользователя, отличным от
локального, не открывается с ошибкой «Доступ запрещён», если sftp-бэкенд
GVfs входит по SSH-ключу без запроса имени пользователя. Плагин передаёт
`UserName` только через callback `ask-password`, который в этом случае не
вызывается, и имя пользователя теряется.

## Как повторить

1. Настроить соединение gvfs: `Host=sftp://ascps-sql`, `UserName=root`,
   при этом `ssh root@ascps-sql` работает по ключу, а локальный
   пользователь доступа не имеет.
2. Открыть соединение в Double Commander.

## Ожидалось

Соединение открывается как `root` (как `gio mount sftp://root@ascps-sql`).

## Фактически

```text
NetworkConnect: Host = sftp://ascps-sql
(II) NetworkConnect: opening URI 'sftp://ascps-sql'
...
(EE) Error mounting location: Доступ запрещён
g_error_to_TVFSResult: code = 14
```

## Предлагаемое исправление

Для URI `sftp://` включать настроенное имя пользователя в URI,
передаваемый в GVfs, не перезаписывая имя, уже указанное в `Host`, и не
добавляя `anonymous` для FTP. Для остальных схем (в частности `smb://`)
имя пользователя по-прежнему передаётся через callback `ask-password`:
вставка имени в SMB-URI ломает аутентификацию.

Патч: `PATCH.diff` в этом каталоге.
