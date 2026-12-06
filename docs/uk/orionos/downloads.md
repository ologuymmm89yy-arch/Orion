# Завантаження та встановлення OrionOS

OrionOS — експериментальний проєкт. `orionos-v2026.12.06.5-beta.1` — beta-реліз:
ISO, BIOS/UEFI-встановлювач і USB-скрипти ще не пройшли повне наскрізне
тестування. Не встановлюй його на основний комп'ютер.
[Відкрити beta-реліз](https://github.com/ologuymmm89yy-arch/Orion/releases/tag/orionos-v2026.12.06.5-beta.1).

## Завантажити ISO

Актуальні збірки доступні на
[beta-релізі OrionOS](https://github.com/ologuymmm89yy-arch/Orion/releases/tag/orionos-v2026.12.06.5-beta.1).
Через обмеження GitHub Releases на розмір одного файлу менше ніж 2 GiB образ
публікується частинами. Завантаж усі файли `OrionOS-x86_64.iso.part-*` та
checksum або скористайся платформним launcher-ом нижче, щоб завантажити й
об'єднати частини та перевірити SHA-256.

Щоб автоматично завантажити образ і записати флешку в Linux, запусти:

```bash
bash distro/usb-kit/Linux/start.sh
```

У Windows клацни правою кнопкою на `distro/usb-kit/Windows/start.bat` і вибери
**Запуск від імені адміністратора**. Скрипти завантажать частини ISO, зберуть
образ, перевірять SHA-256 та покажуть список відповідних USB-дисків. Перед
записом потрібно ввести точне підтвердження. Вибраний USB-диск буде стерто.
Ctrl+C зупинить запис, але флешка залишиться неповною.

ISO, частини, checksum і відповідний launcher зберігаються в
`Downloads/OrionOS-USB-Kit/`. Також можна вручну записати ISO через GNOME Disks
у Linux або [офіційний Rufus](https://rufus.ie/) у Windows. Сторонні програми
не зберігаються в репозиторії Orion.

## Записати завантажувальну флешку

- **Linux і Windows:** скористайся launcher-ами з `distro/usb-kit/`. Вони
  перевіряють ISO, показують доступні USB-диски та вимагають підтвердження.
- **Вручну:** використовуй GNOME Disks у Linux або
  [офіційний Rufus](https://rufus.ie/) у Windows.

Для ручного запису в Linux можна скористатися командою `dd`:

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
`orion-install` у терміналі. Orion Setup підтримує BIOS і UEFI: для BIOS він
вибирає GRUB, а для UEFI — systemd-boot. Вибери весь диск і підтверди його
стирання, щоб створити стандартну розмітку EXT4. Усі розділи та дані на
вибраному диску буде видалено; спочатку створи резервну копію.
У режимі BIOS використовується MBR, тому для дисків понад 2 ТіБ завантажуйся
в режимі UEFI.

Для вибору програмних блоків використай спільний термінальний інтерфейс:

```bash
orion-modules list
sudo orion-modules apply gaming recovery developer
```

Повний профіль вибрано за замовчуванням: KDE desktop, ігри, графічні драйвери,
диски й відновлення, розробка та shell-інструменти. Security-блок можна додати
окремо. Встановлювач додає до Archinstall лише вибрані пакети й налаштування.
На встановленій системі та сама команда встановить пакети й виконає
налаштування вибраних блоків.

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
Live та підключення до інтернету. Він запускає той самий Orion Setup, що й ISO,
і підтримує BIOS та UEFI. Диск буде розмічено лише після його вибору та
підтвердження стирання. Усі дані на ньому буде видалено, тому спочатку створи
резервну копію. У режимі BIOS використовується MBR, тому для дисків понад
2 ТіБ завантажуйся в UEFI.

## Автоматичні збірки

GitHub Actions збирає та публікує ISO після надсилання тегу `orionos-v*`.
Процес збирає образ на Arch Linux, ділить його на файли менше ніж 2 GiB,
створює checksum і додає файли до GitHub Release. GitHub Actions також
перевіряє збірку документації; Render може автоматично публікувати сайт після
оновлення підключеної гілки.
