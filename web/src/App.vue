<script setup lang="ts">
import AppHeader from './components/AppHeader.vue'
</script>

<template>
  <div class="min-h-screen flex flex-col bg-portal-bg">
    <AppHeader />
    <main class="flex-1 w-full mx-auto px-4 sm:px-6 py-6 sm:py-8 max-w-3xl">
      <RouterView />
    </main>
    <footer
      class="text-center text-portal-muted text-xs py-6 px-4 border-t border-portal-border"
    >
      AI 新闻速递
    </footer>
  </div>
</template>
