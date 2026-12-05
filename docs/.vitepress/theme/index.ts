import DefaultTheme from "vitepress/theme";
import type { Theme } from "vitepress";
import VideoPlaceholder from "./VideoPlaceholder.vue";
import "./custom.css";

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component("VideoPlaceholder", VideoPlaceholder);
  },
} satisfies Theme;
