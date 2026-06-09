<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { fetchWeeklyData } from '../api/news'
import type { NewsData } from '../types/news'
import NewsList from '../components/NewsList.vue'
import LoadingSkeleton from '../components/LoadingSkeleton.vue'

const props = defineProps<{ weekId: string }>()

const data = ref<NewsData | null>(null)
const error = ref('')
const loading = ref(true)

function weekLabel(id: string): string {
  const m = id.match(/^(\d{4})-W(\d{2})$/)
  if (!m) return id
  return `${m[1]} 年第 ${parseInt(m[2], 10)} 周`
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    data.value = await fetchWeeklyData(props.weekId)
    document.title = `每周热点 - ${weekLabel(props.weekId)}`
  } catch (e) {
    data.value = null
    error.value = e instanceof Error ? e.message : '加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
watch(() => props.weekId, load)
</script>

<template>
  <div class="max-w-2xl">
    <header class="mb-6 sm:mb-8 pb-4 border-b border-portal-border">
      <h1 class="text-2xl font-semibold tracking-tight text-portal-text">
        {{ weekLabel(weekId) }}
      </h1>
      <p v-if="data?.date_range || data?.week_label" class="text-portal-muted text-sm mt-1">
        {{ data.date_range || data.week_label }}
      </p>
    </header>

    <LoadingSkeleton v-if="loading" />
    <div v-else-if="error" class="portal-card p-6 text-center text-portal-muted">
      <p class="text-portal-text font-medium mb-2">加载失败</p>
      <p class="text-sm">{{ error }}</p>
    </div>
    <NewsList v-else-if="data" :data="data" />
  </div>
</template>
