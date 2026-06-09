<script setup lang="ts">
import { computed } from 'vue'
import type { NewsData } from '../types/news'
import NewsCard from './NewsCard.vue'

const props = defineProps<{ data: NewsData }>()

const sections = computed(() => {
  const hot = props.data.items.filter((i) => i.heat_level === 'hot')
  const mid = props.data.items.filter((i) => i.heat_level === 'mid')
  const low = props.data.items.filter((i) => i.heat_level === 'low')
  return [
    { title: '热度最高', items: hot, show: hot.length > 0 },
    { title: '高热度', items: mid, show: mid.length > 0 },
    { title: '中等热度', items: low, show: low.length > 0 },
  ].filter((s) => s.show)
})
</script>

<template>
  <div class="space-y-8 max-w-2xl">
    <section v-for="sec in sections" :key="sec.title">
      <h3 class="text-base font-medium text-portal-text mb-4 pb-2 border-b border-portal-border">
        {{ sec.title }}
      </h3>
      <div class="space-y-4">
        <NewsCard v-for="item in sec.items" :key="item.rank" :item="item" />
      </div>
    </section>
    <p
      v-if="data.footer"
      class="text-center text-portal-muted text-xs sm:text-sm pt-6 border-t border-portal-border"
    >
      {{ data.footer }}
    </p>
  </div>
</template>
