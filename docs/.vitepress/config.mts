import { defineConfig } from "vitepress";

type LocaleCopy = {
  base: string;
  home: string;
  source: string;
  archStart: string;
  archPackages: string;
  osAbout: string;
  osVm: string;
  osGames: string;
  osStorage: string;
  osDownloads: string;
  uiLibrary: string;
  uiStart: string;
  uiGuide: string;
  videos: string;
  footerMessage: string;
  footerCopyright: string;
};

const localeTheme = (copy: LocaleCopy) => {
  const path = (value: string) => `${copy.base}${value}`;

  return {
    nav: [
      { text: copy.home, link: path("/") },
      { text: "Arch Linux", link: path("/arch-linux/") },
      { text: "OrionOS", link: path("/orionos/") },
      { text: copy.uiLibrary, link: path("/orion-ui/") },
      { text: copy.videos, link: path("/resources/videos") },
      {
        text: copy.source,
        link: "https://github.com/ologuymmm89yy-arch/Orion",
      },
    ],
    sidebar: {
      [path("/arch-linux/")]: [
        {
          text: "Arch Linux",
          items: [
            { text: copy.archStart, link: path("/arch-linux/") },
            {
              text: copy.archPackages,
              link: path("/arch-linux/packages"),
            },
          ],
        },
      ],
      [path("/orionos/")]: [
        {
          text: "OrionOS",
          items: [
            { text: copy.osAbout, link: path("/orionos/") },
            {
              text: copy.osVm,
              link: path("/orionos/virtual-machine"),
            },
            {
              text: copy.osGames,
              link: path("/orionos/games-and-apps"),
            },
            {
              text: copy.osStorage,
              link: path("/orionos/storage-and-recovery"),
            },
            {
              text: copy.osDownloads,
              link: path("/orionos/downloads"),
            },
          ],
        },
      ],
      [path("/orion-ui/")]: [
        {
          text: copy.uiLibrary,
          items: [
            { text: copy.uiStart, link: path("/orion-ui/") },
            { text: copy.uiGuide, link: path("/orion-ui/quick-start") },
          ],
        },
      ],
    },
    footer: {
      message: copy.footerMessage,
      copyright: copy.footerCopyright,
    },
  };
};

export default defineConfig({
  lang: "ru-RU",
  title: "Orion",
  description: "Понятная документация по Arch Linux и OrionOS",
  cleanUrls: true,
  lastUpdated: false,
  srcExclude: ["README.md", "ORIONOS.md"],
  locales: {
    root: {
      label: "Русский",
      lang: "ru-RU",
      title: "Orion",
      description: "Понятная документация по Arch Linux и OrionOS",
      themeConfig: localeTheme({
        base: "",
        home: "Главная",
        source: "Исходный код",
        archStart: "Начало работы",
        archPackages: "Пакеты и обновления",
        osAbout: "О проекте",
        osVm: "Проверка в виртуальной машине",
        osGames: "Игры и приложения",
        osStorage: "Диски и восстановление",
        osDownloads: "Загрузка и установка",
        uiLibrary: "Orion UI",
        uiStart: "О библиотеке",
        uiGuide: "Быстрый старт",
        videos: "Видео",
        footerMessage: "Orion — независимый экспериментальный проект.",
        footerCopyright: "Проверяй команды и береги резервные копии.",
      }),
    },
    en: {
      label: "English",
      lang: "en-US",
      title: "Orion",
      description: "Practical guides to Arch Linux and OrionOS",
      themeConfig: localeTheme({
        base: "/en",
        home: "Home",
        source: "Source code",
        archStart: "Getting started",
        archPackages: "Packages and updates",
        osAbout: "About",
        osVm: "Testing in a virtual machine",
        osGames: "Games and apps",
        osStorage: "Storage and recovery",
        osDownloads: "Download and install",
        uiLibrary: "Orion UI",
        uiStart: "About the library",
        uiGuide: "Quick start",
        videos: "Videos",
        footerMessage: "Orion is an independent experimental project.",
        footerCopyright: "Review commands and keep backups.",
      }),
    },
    uk: {
      label: "Українська",
      lang: "uk-UA",
      title: "Orion",
      description: "Зрозуміла документація з Arch Linux та OrionOS",
      themeConfig: localeTheme({
        base: "/uk",
        home: "Головна",
        source: "Вихідний код",
        archStart: "Початок роботи",
        archPackages: "Пакети й оновлення",
        osAbout: "Про проєкт",
        osVm: "Перевірка у віртуальній машині",
        osGames: "Ігри та програми",
        osStorage: "Диски й відновлення",
        osDownloads: "Завантаження й встановлення",
        uiLibrary: "Orion UI",
        uiStart: "Про бібліотеку",
        uiGuide: "Швидкий старт",
        videos: "Відео",
        footerMessage: "Orion — незалежний експериментальний проєкт.",
        footerCopyright: "Перевіряй команди та зберігай резервні копії.",
      }),
    },
  },
  themeConfig: {
    siteTitle: "Orion",
    search: {
      provider: "local",
      options: {
        locales: {
          root: {
            translations: {
              button: {
                buttonText: "Поиск",
                buttonAriaLabel: "Поиск в документации",
              },
              modal: { noResultsText: "Ничего не найдено" },
            },
          },
          en: {
            translations: {
              button: {
                buttonText: "Search",
                buttonAriaLabel: "Search documentation",
              },
              modal: { noResultsText: "No results found" },
            },
          },
          uk: {
            translations: {
              button: {
                buttonText: "Пошук",
                buttonAriaLabel: "Пошук у документації",
              },
              modal: { noResultsText: "Нічого не знайдено" },
            },
          },
        },
      },
    },
    socialLinks: [
      {
        icon: "github",
        link: "https://github.com/ologuymmm89yy-arch/Orion",
      },
    ],
  },
});
