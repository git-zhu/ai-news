<script setup lang="ts">
import type { WeekEntry } from '../types/news'

defineProps<{
  week: WeekEntry
  pending?: boolean
}>()

function weekLabel(weekId: string): string {
  const m = weekId.match(/^(\d{4})-W(\d{2})$/)
  if (!m) return weekId
  return `${m[1]} 年第 ${parseInt(m[2], 10)} 周`
}
</script>

<template>
  <div class="portal-card p-4 sm:p-5">
    <h4 class="font-medium text-portal-text">
      <RouterLink
        v-if="!pending"
        :to="`/weekly/${week.week_id}`"
        class="hover:text-portal-accent transition-colors"
      >
        {{ weekLabel(week.week_id) }}
      </RouterLink>
      <span v-else>{{ weekLabel(week.week_id) }}</span>
    </h4>
    <p class="text-portal-muted text-sm mt-1.5">
      {{ week.range }}
      <template v-if="!pending && week.total"> · {{ week.total }} 条</template>
      <template v-if="pending">
        <span class="text-portal-accent"> (进行中)</span>
      </template>
    </p>
  </div>
</template>
