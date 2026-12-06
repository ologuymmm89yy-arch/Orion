# Загрузка и установка OrionOS

OrionOS — экспериментальный проект. Сначала проверь образ в виртуальной
машине и сделай резервную копию важных данных.

## Скачать ISO

Актуальные релизы находятся на
[странице GitHub Releases](https://github.com/ologuymmm89yy-arch/Orion/releases/latest).
Из-за ограничения GitHub Releases каждый образ публикуется частями меньше
2 GiB. Скачай все файлы `OrionOS-x86_64.iso.part-*` и checksum либо запусти
скрипт — он скачает части, соберёт ISO и проверит SHA-256:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.sh -o download-orionos.sh
bash download-orionos.sh
```

В Windows запусти PowerShell-скрипт. По умолчанию он создаст папку в
`Downloads`; можно задать свой путь параметром `-OutputDirectory`:

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.ps1 -OutFile download-orionos.ps1
.\download-orionos.ps1 -OpenRufus
```

Скрипт проверит checksum и откроет уже установленный Rufus или его официальный
сайт. Rufus и другие сторонние программы не хранятся в репозитории Orion.

## Записать загрузочную флешку

- **Windows:** используй [официальный Rufus](https://rufus.ie/), выбери
  проверенный ISO и внимательно проверь целевую флешку. Запись удалит данные
  на ней.
- **Linux:** можно использовать GNOME Disks, если он установлен, или штатную
  команду `dd`:

```bash
lsblk -p -o NAME,TYPE,SIZE,MODEL,MOUNTPOINTS
sudo dd if=OrionOS-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Замени `/dev/sdX` на устройство всей флешки, а не раздел вроде `/dev/sdX1`.
Команда сотрёт выбранное устройство. Перепроверь его имя и отключи диски,
которые нельзя стирать. [GNOME Disks](https://apps.gnome.org/DiskUtility/)
и [Rufus](https://rufus.ie/) скачивай только с официальных сайтов.

## Установка с OrionOS ISO

Загрузи компьютер с флешки и открой **Orion Install** или запусти
`orion-install` в терминале. Установщик оставляет выбор диска и разметку
интерактивными; внимательно проверь выбранный диск и сделай резервную копию.

Для выбора программных блоков можно использовать общий терминальный интерфейс:

```bash
orion-modules list
sudo orion-modules apply gaming recovery developer
```

Полный профиль выбран по умолчанию: KDE desktop, игры, графические драйверы,
диски и восстановление, разработка и shell-инструменты. Security-блок можно
включить отдельно. Установщик добавит к Archinstall только выбранные пакеты и
действия; диск он не выбирает и не стирает автоматически. На уже установленной
системе та же команда установит пакеты и выполнит настройку блоков.

Security-блок добавляет только команды ClamAV и YARA. Для Orion File Scan и
настроенного обновления сигнатур собери ISO с `ORION_SECURITY_PROFILE=core`.
Пакеты берутся из официальных репозиториев Arch Linux, GUI-приложения — из
Flathub, а PowerShell — из официального GitHub-релиза с проверкой SHA-256.
AUR-пакеты не собираются автоматически.

## Установка без OrionOS ISO

Можно загрузиться с официального [Arch Linux installation image](https://archlinux.org/download/)
и запустить сетевой профиль OrionOS из Arch Live:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/install-online.sh -o install-online.sh
bash install-online.sh
```

Этот вариант не загружает большой ISO OrionOS, но требует загрузиться в Arch
Live и иметь подключение к интернету. Archinstall предложит выбрать диск и
настроить разметку вручную. Не запускай скрипт на системе с данными, которые
нельзя потерять, без резервной копии.

## Автоматические сборки

Сборка и публикация ISO выполняются GitHub Actions при отправке тега вида
`orionos-v*`. Рабочий процесс собирает образ на Arch Linux, делит его на
файлы меньше 2 GiB, создаёт checksum и прикрепляет файлы к GitHub Release.
Сборка документации проверяется GitHub Actions; Render может публиковать сайт
автоматически после обновления подключённой ветки.
