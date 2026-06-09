<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { fetchDailyData } from '../api/news'
import type { NewsData } from '../types/news'
import NewsList from '../components/NewsList.vue'
import LoadingSkeleton from '../components/LoadingSkeleton.vue'

const props = defineProps<{
  year: string
  month: string
  day: string
}>()

const data = ref<NewsData | null>(null)
const error = ref('')
const loading = ref(true)

async function load() {
  loading.value = true
  error.value = ''
  try {
    data.value = await fetchDailyData(props.year, props.month, props.day)
    document.title = `AI 新闻 - ${props.year}-${props.month}-${props.day}`
  } catch (e) {
    data.value = null
    error.value = e instanceof Error ? e.message : '加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
watch(() => [props.year, props.month, props.day], load)
</script>

<template>
  <div class="max-w-2xl">
    <header class="mb-6 sm:mb-8 pb-4 border-b border-portal-border">
      <h1 class="text-2xl font-semibold tracking-tight text-portal-text">
        {{ year }}-{{ month }}-{{ day }}
      </h1>
      <p class="text-portal-muted text-sm mt-1">新闻速递</p>
      <p v-if="data?.total" class="text-portal-muted text-xs mt-2">
        共 {{ data.total }} 条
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
