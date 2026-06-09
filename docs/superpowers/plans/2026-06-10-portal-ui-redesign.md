# Portal UI Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the AI-News Vue SPA from GitHub-dark developer style to a reading-first light theme (Medium/Notion) with optional dark mode toggle.

**Architecture:** Semantic color tokens in Tailwind (`portal.*`) with `darkMode: 'class'`, a `useTheme` composable for localStorage + `<html class="dark">`, and incremental component restyling. No API or data changes.

**Tech Stack:** Vue 3, TypeScript, Tailwind CSS 3, Vite 6

**Spec:** `docs/superpowers/specs/2026-06-10-portal-ui-redesign-design.md`

---

## File Map

| File | Responsibility |
|------|----------------|
| `web/tailwind.config.js` | Semantic color tokens, `darkMode: 'class'` |
| `web/index.html` | Anti-flash theme script before paint |
| `web/src/style.css` | System font stack, base typography, card utility |
| `web/src/composables/useTheme.ts` | Theme state, toggle, localStorage sync |
| `web/src/components/LoadingSkeleton.vue` | Pulse skeleton for loading states |
| `web/src/components/AppHeader.vue` | Sticky header, theme toggle, mobile nav |
| `web/src/App.vue` | Page shell, footer |
| `web/src/components/NewsCard.vue` | Reading card with heat pills |
| `web/src/components/NewsList.vue` | Section headers + card list |
| `web/src/components/DateTree.vue` | Accordion date tree with smart default open |
| `web/src/components/WeeklyCard.vue` | Weekly entry card |
| `web/src/views/HomeView.vue` | Home sections + featured card |
| `web/src/views/DailyView.vue` | Daily page header + states |
| `web/src/views/WeeklyView.vue` | Weekly page header + states |

---

### Task 1: Design tokens and base styles

**Files:**
- Modify: `web/tailwind.config.js`
- Modify: `web/src/style.css`
- Modify: `web/index.html`

- [ ] **Step 1: Replace `web/tailwind.config.js`**

```js
/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{vue,js,ts}'],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        portal: {
          bg: '#FAFAFA',
          surface: '#FFFFFF',
          border: '#E5E7EB',
          text: '#1A1A1A',
          muted: '#6B7280',
          accent: '#2383E2',
          'accent-hover': '#1A6FCC',
          'accent-subtle': '#EFF6FF',
          hot: '#F59E0B',
          'hot-bg': '#FEF3C7',
          'hot-text': '#B45309',
        },
      },
      padding: {
        safe: 'env(safe-area-inset-bottom)',
      },
      boxShadow: {
        card: '0 1px 3px 0 rgb(0 0 0 / 0.06), 0 1px 2px -1px rgb(0 0 0 / 0.06)',
        'card-hover': '0 4px 12px 0 rgb(0 0 0 / 0.08)',
      },
    },
  },
  plugins: [
    function ({ addVariant }) {
      addVariant('dark', '&:is(.dark *)')
    },
  ],
}
```

Note: Tailwind 3 already supports `darkMode: 'class'` on `<html>`. Dark token overrides go in `style.css` via `.dark` selector (Step 2).

- [ ] **Step 2: Replace `web/src/style.css`**

```css
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  html {
    @apply antialiased;
  }

  body {
    @apply min-h-screen pb-safe bg-portal-bg text-portal-text;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC',
      'Hiragino Sans GB', 'Microsoft YaHei', sans-serif;
    line-height: 1.7;
  }

  .dark body {
    @apply bg-[#191919] text-[#E5E5E5];
  }

  .dark .bg-portal-bg {
    background-color: #191919;
  }

  .dark .bg-portal-surface {
    background-color: #252525;
  }

  .dark .border-portal-border {
    border-color: #373737;
  }

  .dark .text-portal-text {
    color: #e5e5e5;
  }

  .dark .text-portal-muted {
    color: #9ca3af;
  }

  .dark .text-portal-accent {
    color: #4a9eff;
  }

  .dark .hover\:text-portal-accent:hover {
    color: #4a9eff;
  }

  .dark .bg-portal-accent-subtle {
    background-color: #1e3a5f;
  }

  .dark .bg-portal-hot-bg {
    background-color: #422006;
  }

  .dark .text-portal-hot-text {
    color: #fbbf24;
  }
}

@layer components {
  .portal-card {
    @apply bg-portal-surface border border-portal-border rounded-xl shadow-card
      transition-shadow duration-200 hover:shadow-card-hover;
  }

  .portal-section-title {
    @apply text-lg font-medium text-portal-text flex items-center gap-2;
  }

  .portal-section-title::before {
    content: '';
    @apply w-1 h-5 bg-portal-accent rounded-full;
  }
}
```

- [ ] **Step 3: Add anti-flash script to `web/index.html`**

Insert inside `<head>`, before other tags:

```html
<script>
  (function () {
    var t = localStorage.getItem('theme');
    var dark = t === 'dark' || (!t && window.matchMedia('(prefers-color-scheme: dark)').matches);
    if (dark) document.documentElement.classList.add('dark');
  })();
</script>
```

- [ ] **Step 4: Verify build**

Run from `web/`:
```bash
npm run build
```
Expected: exit 0, no Tailwind errors.

---

### Task 2: Theme composable

**Files:**
- Create: `web/src/composables/useTheme.ts`

- [ ] **Step 1: Create `web/src/composables/useTheme.ts`**

```ts
import { ref, onMounted } from 'vue'

export type ThemeMode = 'light' | 'dark'

const theme = ref<ThemeMode>('light')

function resolveTheme(): ThemeMode {
  const stored = localStorage.getItem('theme') as ThemeMode | null
  if (stored === 'light' || stored === 'dark') return stored
  return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'
}

function applyTheme(mode: ThemeMode) {
  theme.value = mode
  document.documentElement.classList.toggle('dark', mode === 'dark')
  localStorage.setItem('theme', mode)
}

export function useTheme() {
  onMounted(() => {
    applyTheme(resolveTheme())
  })

  function toggleTheme() {
    applyTheme(theme.value === 'dark' ? 'light' : 'dark')
  }

  return { theme, toggleTheme }
}
```

- [ ] **Step 2: Verify TypeScript**

Run from `web/`:
```bash
npx vue-tsc --noEmit
```
If `vue-tsc` not installed, skip and verify in Task 8 build step.

---

### Task 3: Loading skeleton

**Files:**
- Create: `web/src/components/LoadingSkeleton.vue`

- [ ] **Step 1: Create `web/src/components/LoadingSkeleton.vue`**

```vue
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
```

---

### Task 4: App shell and header

**Files:**
- Modify: `web/src/App.vue`
- Modify: `web/src/components/AppHeader.vue`

- [ ] **Step 1: Replace `web/src/App.vue`**

```vue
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
```

- [ ] **Step 2: Replace `web/src/components/AppHeader.vue`**

```vue
<script setup lang="ts">
import { ref } from 'vue'
import { useRoute } from 'vue-router'
import { useTheme } from '../composables/useTheme'

const route = useRoute()
const menuOpen = ref(false)
const { theme, toggleTheme } = useTheme()

const navItems = [{ to: '/', label: '首页' }]

function closeMenu() {
  menuOpen.value = false
}

function isActive(path: string) {
  return path === '/' ? route.path === '/' : route.path.startsWith(path)
}
</script>

<template>
  <header
    class="sticky top-0 z-50 border-b border-portal-border bg-portal-surface/80 backdrop-blur-md"
  >
    <div class="max-w-3xl mx-auto px-4 sm:px-6 flex items-center justify-between h-14 sm:h-16">
      <RouterLink
        to="/"
        class="text-portal-text font-semibold text-base sm:text-lg shrink-0 hover:text-portal-accent transition-colors"
        @click="closeMenu"
      >
        AI 新闻速递
      </RouterLink>

      <div class="flex items-center gap-1">
        <nav class="hidden md:flex items-center gap-4 mr-2">
          <RouterLink
            v-for="item in navItems"
            :key="item.to"
            :to="item.to"
            class="text-sm transition-colors"
            :class="isActive(item.to) ? 'text-portal-accent font-medium' : 'text-portal-muted hover:text-portal-accent'"
          >
            {{ item.label }}
          </RouterLink>
        </nav>

        <button
          type="button"
          class="min-h-[44px] min-w-[44px] flex items-center justify-center text-portal-muted hover:text-portal-accent transition-colors rounded-lg"
          :aria-label="theme === 'dark' ? '切换浅色模式' : '切换深色模式'"
          @click="toggleTheme"
        >
          <svg v-if="theme === 'dark'" class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 3v1m0 16v1m9-9h-1M4 12H3m15.364 6.364l-.707-.707M6.343 6.343l-.707-.707m12.728 0l-.707.707M6.343 17.657l-.707.707M16 12a4 4 0 11-8 0 4 4 0 018 0z" />
          </svg>
          <svg v-else class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20.354 15.354A9 9 0 018.646 3.646 9.003 9.003 0 0012 21a9.003 9.003 0 008.354-5.646z" />
          </svg>
        </button>

        <button
          type="button"
          class="md:hidden min-h-[44px] min-w-[44px] flex items-center justify-center text-portal-muted hover:text-portal-accent"
          aria-label="菜单"
          @click="menuOpen = !menuOpen"
        >
          <svg v-if="!menuOpen" class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16" />
          </svg>
          <svg v-else class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>
      </div>
    </div>

    <nav
      v-if="menuOpen"
      class="md:hidden border-t border-portal-border bg-portal-surface mx-4 mb-3 rounded-xl shadow-card overflow-hidden"
    >
      <RouterLink
        v-for="item in navItems"
        :key="item.to"
        :to="item.to"
        class="block px-4 py-3 min-h-[44px] text-sm border-b border-portal-border last:border-0"
        :class="isActive(item.to) ? 'text-portal-accent font-medium' : 'text-portal-text'"
        @click="closeMenu"
      >
        {{ item.label }}
      </RouterLink>
    </nav>
  </header>
</template>
```

- [ ] **Step 3: Dev smoke test**

Run from `web/`:
```bash
npm run dev
```
Open `http://localhost:5173/AI/AI-News/` — verify light background, theme toggle works.

---

### Task 5: NewsCard and NewsList

**Files:**
- Modify: `web/src/components/NewsCard.vue`
- Modify: `web/src/components/NewsList.vue`

- [ ] **Step 1: Replace `web/src/components/NewsCard.vue`**

```vue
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
```

- [ ] **Step 2: Replace `web/src/components/NewsList.vue`**

```vue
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
```

---

### Task 6: DateTree and WeeklyCard

**Files:**
- Modify: `web/src/components/DateTree.vue`
- Modify: `web/src/components/WeeklyCard.vue`

- [ ] **Step 1: Replace `web/src/components/DateTree.vue`**

```vue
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
            fill="none" stroke="currentColor" viewBox="0 0 24 24"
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
                  fill="none" stroke="currentColor" viewBox="0 0 24 24"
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
```

- [ ] **Step 2: Replace `web/src/components/WeeklyCard.vue`**

```vue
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
```

---

### Task 7: Views

**Files:**
- Modify: `web/src/views/HomeView.vue`
- Modify: `web/src/views/DailyView.vue`
- Modify: `web/src/views/WeeklyView.vue`

- [ ] **Step 1: Replace `web/src/views/HomeView.vue`**

Key changes: `portal-section-title`, featured card, `LoadingSkeleton`, error card styling.

```vue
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
```

- [ ] **Step 2: Replace `web/src/views/DailyView.vue`**

Add `LoadingSkeleton`, page header styling, `max-w-2xl` wrapper.

```vue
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
```

- [ ] **Step 3: Replace `web/src/views/WeeklyView.vue`**

```vue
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
```

---

### Task 8: Build, deploy, and acceptance

**Files:**
- None (verification only)

- [ ] **Step 1: Production build**

From project root:
```powershell
.\build-web.ps1 -SkipInstall
```
Expected: `Build OK: index.html + assets/`

- [ ] **Step 2: Local preview**

```powershell
.\serve.ps1
```
Open `http://localhost/AI/AI-News/#/` — verify:
- Light gray page background, white cards with shadow
- Theme toggle switches to dark mode
- Refresh preserves theme choice

- [ ] **Step 3: Mobile check**

Browser devtools 375px width — no horizontal scroll, tap targets ≥ 44px

- [ ] **Step 4: Navigation regression**

Click through: Home → Daily → Weekly → Home. All data loads.

- [ ] **Step 5: Update spec status**

In `docs/superpowers/specs/2026-06-10-portal-ui-redesign-design.md`, change `状态: 待实现` to `状态: 已实现`.

---

## Spec Coverage Checklist

| Spec requirement | Task |
|------------------|------|
| Light reading-first colors | Task 1 |
| Dark mode tokens | Task 1 (style.css `.dark`) |
| System font stack | Task 1 |
| Theme toggle + localStorage | Task 2, 4 |
| Anti-flash script | Task 1 |
| AppHeader sticky + blur | Task 4 |
| HomeView featured card | Task 7 |
| DateTree smart expand + chevron | Task 6 |
| NewsCard reading layout | Task 5 |
| LoadingSkeleton | Task 3, 7 |
| max-w-2xl reading width | Task 5, 7 |
| Build + subpath deploy | Task 8 |

## Out of Scope (confirmed)

- No backend/PowerShell changes
- No search/favorites
- No font CDN
- No three-state theme cycle
