<script setup lang="ts">
import { computed } from "vue";
import { useData } from "vitepress";

defineProps<{
  title: string;
  videoId?: string;
}>();

const { lang } = useData();
const labels = computed(() => {
  if (lang.value === "en-US") {
    return { eyebrow: "Video guide", hint: "Video coming soon" };
  }
  if (lang.value === "uk-UA") {
    return { eyebrow: "Відеоурок", hint: "Відео з'явиться пізніше" };
  }
  return { eyebrow: "Видеоурок", hint: "Видео добавим позже" };
});
</script>

<template>
  <div v-if="videoId" class="video-frame">
    <iframe
      :src="`https://www.youtube-nocookie.com/embed/${videoId}`"
      :title="title"
      loading="lazy"
      referrerpolicy="strict-origin-when-cross-origin"
      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
      allowfullscreen
    />
  </div>
  <div v-else class="video-placeholder" role="note">
    <span class="video-placeholder__eyebrow">{{ labels.eyebrow }}</span>
    <strong>{{ title }}</strong>
    <span class="video-placeholder__hint">{{ labels.hint }}</span>
  </div>
</template>

<style scoped>
.video-frame,
.video-placeholder {
  aspect-ratio: 16 / 9;
  margin: 1.5rem 0;
  overflow: hidden;
  border: 1px solid var(--vp-c-divider);
  border-radius: 16px;
}

.video-frame iframe {
  width: 100%;
  height: 100%;
  border: 0;
}

.video-placeholder {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 0.6rem;
  padding: 1.5rem;
  color: var(--vp-c-text-1);
  text-align: center;
  background:
    radial-gradient(ellipse at 50% 120%, rgb(78 205 196 / 16%), transparent 58%),
    var(--vp-c-bg-soft);
}

.video-placeholder__eyebrow,
.video-placeholder__hint {
  color: var(--vp-c-text-2);
  font-size: 0.9rem;
}
</style>
