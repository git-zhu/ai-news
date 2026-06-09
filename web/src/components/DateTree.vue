<script setup lang="ts">
import type { YearEntry } from '../types/news'

defineProps<{ years: YearEntry[] }>()

const now = new Date()
const currentYear = String(now.getFullYear())
const currentMonth = String(now.getMonth() + 1).padStart(2, '0')

function yearOpen(year: string) {
  return year === currentYear
}

function monthOpen(year: string, month: string) {
  return year === currentYear && month === currentMonth
}
</script>

<template>
  <ul class="space-y-1">
    <li v-for="year in years" :key="year.year">
      <details :open="yearOpen(year.year)" class="group">
        <summary
          class="cursor-pointer text-portal-text font-medium py-2 min-h-[44px] flex items-center list-none select-none rounded-lg hover:bg-portal-accent-subtle px-2 -mx-2 transition-colors"
        >
          <svg
            class="w-4 h-4 mr-2 text-portal-muted transition-transform group-open:rotate-90 shrink-0"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
          >
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
          </svg>
          {{ year.year }} 年
          <span class="text-portal-muted text-sm ml-2 font-normal">({{ year.months.length }} 个月)</span>
        </summary>
        <ul class="pl-6 border-l border-portal-border ml-3 mt-1 space-y-1">
          <li v-for="month in year.months" :key="month.month">
            <details :open="monthOpen(year.year, month.month)" class="group">
              <summary
                class="cursor-pointer text-portal-text py-2 min-h-[44px] flex items-center list-none rounded-lg hover:bg-portal-accent-subtle px-2 -mx-2 transition-colors"
              >
                <svg
                  class="w-4 h-4 mr-2 text-portal-muted transition-transform group-open:rotate-90 shrink-0"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                </svg>
                {{ month.month }} 月 ({{ month.label }})
                <span class="text-portal-muted text-sm ml-2">({{ month.days.length }} 天)</span>
              </summary>
              <ul class="pl-4 mt-1 space-y-0.5">
                <li v-for="day in month.days" :key="day.date">
                  <RouterLink
                    :to="`/daily/${year.year}/${month.month}/${day.day}`"
                    class="block py-2 min-h-[44px] flex items-center text-sm text-portal-text rounded-lg hover:bg-portal-accent-subtle hover:text-portal-accent px-2 -mx-2 transition-colors"
                  >
                    {{ day.day }} ({{ day.weekday }})
                    <span class="text-portal-muted ml-2">{{ day.total }} 条</span>
                  </RouterLink>
                </li>
              </ul>
            </details>
          </li>
        </ul>
      </details>
    </li>
  </ul>
</template>

<style scoped>
details > summary::-webkit-details-marker {
  display: none;
}
</style>
