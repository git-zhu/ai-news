<script setup lang="ts">
import type { NewsItem } from '../types/news'

defineProps<{ item: NewsItem }>()

function stars(count: number): string {
  if (!count || count < 1) return ''
  return '★'.repeat(Math.min(count, 5))
}

const heatPill: Record<string, string> = {
  hot: 'bg-portal-hot-bg text-portal-hot-text',
  mid: 'bg-portal-accent-subtle text-portal-accent',
  low: 'bg-portal-border/50 text-portal-muted',
}
</script>

<template>
  <article class="portal-card p-4 sm:p-5">
    <div class="flex items-start gap-3">
      <span class="text-portal-muted text-sm font-medium tabular-nums shrink-0 pt-0.5">
        {{ item.rank }}
      </span>
      <div class="flex-1 min-w-0 space-y-2">
        <div class="flex flex-wrap items-start gap-2">
          <h3 class="text-base sm:text-lg font-medium leading-snug flex-1 min-w-0">
            <a
              :href="item.link"
              target="_blank"
              rel="noopener noreferrer"
              class="text-portal-text hover:text-portal-accent hover:underline transition-colors"
            >
              {{ item.title }}
            </a>
          </h3>
          <span
            v-if="item.stars"
            class="text-xs px-2.5 py-0.5 rounded-full shrink-0 font-medium"
            :class="heatPill[item.heat_level] ?? heatPill.low"
          >
            {{ stars(item.stars) }}
          </span>
        </div>
        <p class="text-portal-muted text-sm leading-relaxed">{{ item.description }}</p>
        <div v-if="item.sources?.length" class="flex flex-wrap gap-1.5">
          <span
            v-for="(s, i) in item.sources"
            :key="i"
            class="text-xs px-2 py-0.5 rounded-md bg-portal-border/40 text-portal-muted"
          >
            {{ s }}
          </span>
        </div>
        <div v-if="item.additional_links?.length" class="flex flex-wrap gap-x-3 gap-y-1 text-xs">
          <a
            v-for="(l, i) in item.additional_links"
            :key="i"
            :href="l.url"
            target="_blank"
            rel="noopener noreferrer"
            class="text-portal-accent hover:underline"
          >
            {{ l.source }}
          </a>
        </div>
      </div>
    </div>
  </article>
</template>
