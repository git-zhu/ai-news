import { createRouter, createWebHashHistory } from 'vue-router'
import HomeView from '../views/HomeView.vue'
import DailyView from '../views/DailyView.vue'
import WeeklyView from '../views/WeeklyView.vue'

const router = createRouter({
  history: createWebHashHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', name: 'home', component: HomeView },
    {
      path: '/daily/:year/:month/:day',
      name: 'daily',
      component: DailyView,
      props: true,
    },
    {
      path: '/weekly/:weekId',
      name: 'weekly',
      component: WeeklyView,
      props: true,
    },
  ],
  scrollBehavior() {
    return { top: 0 }
  },
})

export default router
