<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { fetchManifest } from '../api/news'
import type { Manifest } from '../types/news'
import DateTree from '../components/DateTree.vue'
import WeeklyCard from '../components/WeeklyCard.vue'
import LoadingSkeleton from '../components/LoadingSkeleton.vue'

const manifest = ref<Manifest | null>(null)
const error = ref('')
const loading = ref(true)

onMounted(async () => {
  try {
    manifest.value = await fetchManifest()
  } catch (e) {
    error.value = e instanceof Error ? e.message : '加载失败'
  } finally {
    loading.value = false
  }
})

function dailyRoute(date: string) {
  const [y, m, d] = date.split('-')
  return `/daily/${y}/${m}/${d}`
}
</script>

<template>
  <LoadingSkeleton v-if="loading" />
  <div
    v-else-if="error"
    class="portal-card p-6 text-center text-portal-muted max-w-md mx-auto"
  >
    <p class="text-portal-text font-medium mb-2">无法加载索引</p>
    <p class="text-sm">{{ error }}</p>
    <p class="text-sm mt-2">请先运行 rebuild-index.ps1 生成 manifest.json。</p>
  </div>
  <div v-else-if="manifest" class="space-y-10">
    <section v-if="manifest.latest">
      <h2 class="portal-section-title mb-4">今日精选</h2>
      <RouterLink
        :to="dailyRoute(manifest.latest.date)"
        class="portal-card block p-5 sm:p-6 group"
      >
        <div class="flex flex-wrap items-center gap-2 mb-3">
          <span class="text-portal-accent font-semibold">{{ manifest.latest.date }}</span>
          <span class="text-xs bg-portal-accent text-white px-2.5 py-0.5 rounded-full font-medium">
            {{ manifest.latest.total }} 条
          </span>
        </div>
        <p class="text-portal-muted text-sm leading-relaxed line-clamp-3 group-hover:text-portal-text transition-colors">
          {{ manifest.latest.preview }}
        </p>
      </RouterLink>
    </section>

    <section>
      <h2 class="portal-section-title mb-4">按日期浏览</h2>
      <DateTree :years="manifest.years" />
    </section>

    <section>
      <h2 class="portal-section-title mb-4">每周热点</h2>
      <div class="space-y-3">
        <WeeklyCard v-for="w in manifest.weeks" :key="w.week_id" :week="w" />
        <WeeklyCard
          v-if="manifest.current_week && !manifest.weeks.some((w) => w.week_id === manifest!.current_week)"
          :week="{ week_id: manifest.current_week, data_path: '', range: '进行中', total: 0 }"
          pending
        />
      </div>
    </section>

    <p class="text-center text-portal-muted text-xs">
      共 {{ manifest.total_days }} 天数据
    </p>
  </div>
</template>
