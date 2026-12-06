# Завантаження та встановлення OrionOS

OrionOS — експериментальний проєкт. Спочатку перевір образ у віртуальній
машині та створи резервну копію важливих даних.

## Завантажити ISO

Актуальні збірки доступні на
[сторінці GitHub Releases](https://github.com/ologuymmm89yy-arch/Orion/releases/latest).
Через обмеження GitHub Releases на розмір одного файлу менше ніж 2 GiB образ
публікується частинами. Завантаж усі файли `OrionOS-x86_64.iso.part-*` та
checksum або запусти скрипт: він завантажить частини, збере ISO й перевірить
SHA-256:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.sh -o download-orionos.sh
bash download-orionos.sh
```

У Windows запусти PowerShell-скрипт. За замовчуванням він створить папку в
`Downloads`; інший шлях можна задати параметром `-OutputDirectory`:

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.ps1 -OutFile download-orionos.ps1
.\download-orionos.ps1 -OpenRufus
```

Він перевірить checksum і відкриє встановлений Rufus або його офіційний сайт.
Сторонні програми не зберігаються в репозиторії Orion.

## Записати завантажувальну флешку

- **Windows:** використовуй [офіційний Rufus](https://rufus.ie/), вибери
  перевірений ISO та уважно перевір цільову флешку. Запис видалить її дані.
- **Linux:** можна скористатися GNOME Disks, якщо він встановлений, або
  стандартною командою `dd`:

```bash
lsblk -p -o NAME,TYPE,SIZE,MODEL,MOUNTPOINTS
sudo dd if=OrionOS-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Заміни `/dev/sdX` на весь пристрій флешки, а не розділ на кшталт `/dev/sdX1`.
Команда зітре вибраний пристрій. Перевір його назву та від'єднай диски, які
не можна стирати. [GNOME Disks](https://apps.gnome.org/DiskUtility/) та
[Rufus](https://rufus.ie/) завантажуй лише з офіційних сайтів.

## Встановлення з ISO OrionOS

Завантаж комп'ютер із флешки та відкрий **Orion Install** або запусти
`orion-install` у терміналі. Вибір диска та розмітка залишаються інтерактивними;
уважно перевір диск і спочатку створи резервну копію.

Для вибору програмних блоків використай спільний термінальний інтерфейс:

```bash
orion-modules list
sudo orion-modules apply gaming recovery developer
```

Повний профіль вибрано за замовчуванням: KDE desktop, ігри, графічні драйвери,
диски й відновлення, розробка та shell-інструменти. Security-блок можна додати
окремо. Встановлювач додає до Archinstall лише вибрані пакети й налаштування;
він не вибирає та не стирає диск автоматично. На встановленій системі та сама
команда встановить пакети й виконає налаштування вибраних блоків.

Security-блок додає лише команди ClamAV і YARA. Для Orion File Scan і
налаштованого оновлення сигнатур збери ISO з `ORION_SECURITY_PROFILE=core`.
Пакети надходять з офіційних репозиторіїв Arch Linux, GUI-програми — з
Flathub, а PowerShell — з офіційного GitHub-релізу з перевіркою SHA-256.
AUR-пакети автоматично не збираються.

## Встановлення без ISO OrionOS

Завантажся з офіційного [образу встановлення Arch Linux](https://archlinux.org/download/)
і запусти мережевий профіль OrionOS з Arch Live:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/install-online.sh -o install-online.sh
bash install-online.sh
```

Цей спосіб не завантажує великий ISO OrionOS, але вимагає завантаження в Arch
Live та підключення до інтернету. Archinstall запропонує вручну вибрати диск і
налаштувати розділи. Не запускай скрипт без резервної копії даних, які потрібно
зберегти.

## Автоматичні збірки

GitHub Actions збирає та публікує ISO після надсилання тегу `orionos-v*`.
Процес збирає образ на Arch Linux, ділить його на файли менше ніж 2 GiB,
створює checksum і додає файли до GitHub Release. GitHub Actions також
перевіряє збірку документації; Render може автоматично публікувати сайт після
оновлення підключеної гілки.
