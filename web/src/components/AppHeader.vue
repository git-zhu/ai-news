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
    class="portal-header"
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
