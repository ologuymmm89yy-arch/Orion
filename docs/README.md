# Orion Documentation

Русскоязычный статический сайт с инструкциями по Arch Linux и OrionOS.

## Локальный запуск

Нужен Node.js 20 или новее:

```bash
npm ci
npm run dev
```

Открой адрес, который покажет VitePress. Для проверки production-сборки:

```bash
npm run build
npm run preview
```

## Публикация на Render

Создай **Static Site** и укажи:

- Root Directory: `docs`
- Build Command: `bash render-build.sh`
- Publish Directory: `.vitepress/dist`

Render будет собирать и публиковать сайт при обновлении подключённой ветки.
Храни видео на видеохостинге, а не в assets Render-сайта. Когда найдёшь ролик,
замени заглушку, указав YouTube ID:

```md
<VideoPlaceholder
  title="Создание виртуальной машины"
  video-id="YOUTUBE_VIDEO_ID"
/>
```

Компонент использует privacy-enhanced плеер YouTube.

Старые материалы: [Orion UI API](https://github.com/ologuymmm89yy-arch/Orion/blob/main/Documentation.md) и
[прежняя памятка по preview OrionOS](ORIONOS.md).
