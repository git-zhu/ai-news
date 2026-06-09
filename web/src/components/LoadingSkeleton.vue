<script setup lang="ts">
withDefaults(defineProps<{ count?: number }>(), { count: 3 })
</script>

<template>
  <div class="space-y-4" aria-busy="true" aria-label="加载中">
    <div
      v-for="n in count"
      :key="n"
      class="portal-card p-5 animate-pulse space-y-3"
    >
      <div class="h-4 bg-portal-border rounded w-3/4" />
      <div class="h-3 bg-portal-border/70 rounded w-full" />
      <div class="h-3 bg-portal-border/70 rounded w-5/6" />
    </div>
  </div>
</template>
