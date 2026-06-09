# AI 新闻速递 — 页面美化设计规格

**日期**: 2026-06-10  
**状态**: 已实现  
**方案**: 设计令牌 + 逐组件换肤（方案 1）

## 背景与目标

将现有 GitHub 深色开发者风格，升级为 **阅读优先** 的浅色资讯阅读体验（Medium / Notion 审美），同时支持可选深色模式。移动端优先，不改变数据层与路由逻辑。

## 用户偏好（已确认）

| 维度 | 选择 |
|------|------|
| 整体风格 | 阅读优先：浅色、大留白、舒适排版 |
| 主题 | 浅色默认 + 可选深色（二态：light / dark） |
| 字体 | 系统字体栈 |
| 主色 | 中性蓝 `#2383E2` 系 |

## 视觉系统

### 浅色模式（默认）

| 令牌 | 值 | 用途 |
|------|-----|------|
| `bg-page` | `#FAFAFA` | 页面背景 |
| `bg-surface` | `#FFFFFF` | 卡片、顶栏 |
| `text-primary` | `#1A1A1A` | 标题、正文 |
| `text-muted` | `#6B7280` | 次要信息 |
| `border-default` | `#E5E7EB` | 分割线、边框 |
| `accent` | `#2383E2` | 链接、强调 |
| `accent-hover` | `#1A6FCC` | 链接 hover |
| `accent-subtle` | `#EFF6FF` | 列表项 hover 背景 |
| `heat-hot` | `#F59E0B` | 高热度标签 |
| `heat-mid` | `#2383E2` | 中热度 |
| `heat-low` | `#9CA3AF` | 低热度 |

卡片：白底 + `shadow-sm`，圆角 `rounded-xl`，避免粗边框。

### 深色模式

| 令牌 | 值 |
|------|-----|
| `bg-page` | `#191919` |
| `bg-surface` | `#252525` |
| `text-primary` | `#E5E5E5` |
| `text-muted` | `#9CA3AF` |
| `border-default` | `#373737` |
| `accent` | `#4A9EFF` |
| `accent-subtle` | `#1E3A5F` |

### 字体与排版

```css
font-family: -apple-system, BlinkMacSystemFont, "Segoe UI",
  "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", sans-serif;
```

- 正文：`text-base`，`line-height: 1.7`
- 页标题：`text-2xl font-semibold tracking-tight`
- 分区标题：`text-lg font-medium`
- Meta：`text-sm text-muted`

### 布局

- 首页内容区：`max-w-3xl`（48rem）
- 日报/周报阅读区：`max-w-2xl`（42rem）可选收紧
- 卡片间距：`space-y-4`
- 安全区：保留 `pb-safe`（iOS 底部）

## 架构

```
index.html          ← 防闪烁 theme 内联脚本
tailwind.config.js  ← darkMode: 'class' + 语义色
style.css           ← 字体、骨架动画
composables/
  useTheme.ts       ← 主题读写 localStorage
components/
  AppHeader.vue     ← 顶栏 + ThemeToggle
  LoadingSkeleton.vue
  NewsCard.vue / NewsList.vue / DateTree.vue / WeeklyCard.vue
views/
  HomeView.vue / DailyView.vue / WeeklyView.vue
App.vue
```

**边界**：仅修改 `web/` 前端；不改动 API、PowerShell、JSON 数据结构。

## 组件规格

### AppHeader

- 背景：`bg-surface`，`sticky top-0 z-50`
- 滚动：`backdrop-blur` + 半透明（`bg-surface/80`）
- 右侧：主题切换按钮（太阳/月亮 SVG），触控区 44×44px
- 移动端：汉堡菜单 + 抽屉（圆角、阴影）

### HomeView

- **快速入口**：featured 大卡片，日期 + pill 条数徽章，摘要 `line-clamp-3`
- **按日期浏览**：DateTree 默认仅展开当前年/月（其余折叠）
- **每周热点**：与 NewsCard 统一卡片风格
- 分区标题：左侧可选细竖线 accent 装饰

### DateTree

- SVG chevron 替代 `▸` 字符
- 层级：缩进 + 细竖线
- 日期链接 hover：`bg-accent-subtle`
- 移除 `details open` 默认全展开，改为智能默认展开

### NewsCard

- 移除 `border-l-[3px]` 粗色条
- 布局：排名 muted + 标题 accent 链接 + 右侧热度 pill
- 描述：`text-sm leading-relaxed text-muted`
- 来源：`text-xs` 灰色 pill
- hover：卡片 `shadow-md` 过渡 `transition-shadow duration-200`

### NewsList

- 分区标题：细底边线，颜色 `text-primary`（非橙色）
- 热度分组保留，视觉降噪

### DailyView / WeeklyView

- 页头：大标题 + meta 行（日期范围、条数）
- 加载/错误态使用统一组件

### LoadingSkeleton

- 3 条脉冲灰色条（`animate-pulse`）
- 替代纯文字「加载中...」

### 错误 / 空状态

- 居中卡片，图标（CSS/SVG）+ 简短说明
- 错误：提示检查 `manifest.json` 或网络

## 主题切换

### 逻辑（`useTheme.ts`）

1. 初始化读 `localStorage.getItem('theme')`：`light` | `dark` | null
2. `null` 时跟随 `prefers-color-scheme`
3. 手动切换写入 `localStorage`，切换 `<html class="dark">`
4. 不支持三态 system 循环（简化为 light ↔ dark 二态）

### 防闪烁（`web/index.html`）

```html
<script>
  (function () {
    const t = localStorage.getItem('theme');
    const dark = t === 'dark' || (!t && matchMedia('(prefers-color-scheme: dark)').matches);
    if (dark) document.documentElement.classList.add('dark');
  })();
</script>
```

### Tailwind 配置

```js
darkMode: 'class'
```

颜色通过 `theme.extend.colors.portal.*` 映射语义令牌，组件使用 `bg-portal-bg dark:bg-portal-bg` 等双态类。

## 交互细节

| 交互 | 行为 |
|------|------|
| 卡片 hover | 阴影加深 200ms |
| 链接 hover | 下划线 + `accent-hover` |
| 主题切换 | 即时生效，无页面刷新 |
| 日期树展开 | chevron 旋转 90°，`transition-transform` |
| 触控目标 | 最小 44×44px（移动端） |

**不做**：页面转场动画、复杂手势、字体 CDN 加载。

## 文件改动清单

| 文件 | 操作 |
|------|------|
| `web/tailwind.config.js` | 重写色板，`darkMode: 'class'` |
| `web/src/style.css` | 字体、骨架、`@layer components` 工具类 |
| `web/index.html` | 防闪烁脚本 |
| `web/src/composables/useTheme.ts` | 新增 |
| `web/src/components/LoadingSkeleton.vue` | 新增 |
| `web/src/components/AppHeader.vue` | 改版 + 主题按钮 |
| `web/src/components/NewsCard.vue` | 阅读卡片 |
| `web/src/components/NewsList.vue` | 分区标题 |
| `web/src/components/DateTree.vue` | 手风琴 |
| `web/src/components/WeeklyCard.vue` | 统一卡片 |
| `web/src/views/HomeView.vue` | 首页布局 |
| `web/src/views/DailyView.vue` | 页头 + 骨架屏 |
| `web/src/views/WeeklyView.vue` | 页头 + 骨架屏 |
| `web/src/App.vue` | 背景、footer |

构建：完成后运行 `.\build-web.ps1` 部署静态资源。

## 验收标准

### 视觉

- [ ] 浅色模式下背景为浅灰、卡片白底轻阴影，无 GitHub 深色残留
- [ ] 深色模式切换后所有页面色板一致
- [ ] 正文字号与行高适合手机阅读（1.7 行高）
- [ ] 链接与强调色为中性蓝系

### 功能

- [ ] 主题选择刷新后保持（localStorage）
- [ ] 首次访问无主题偏好时跟随系统
- [ ] 首页、日报、周报、日期树导航正常
- [ ] 加载态显示骨架屏，非空白「加载中」

### 响应式

- [ ] 375px 宽度下无横向滚动，触控区 ≥ 44px
- [ ] 顶栏 sticky 正常，安全区底部留白

### 回归

- [ ] `npm run build` 无错误
- [ ] 子路径 `/AI/AI-News/` 部署后资源与样式正常
- [ ] ngrok 访问 JSON 加载正常（与样式无关但需 smoke test）

## 不在范围内

- 后端 / 采集脚本改动
- 新功能（搜索、收藏、分享）
- 自定义字体 CDN
- 三态主题（system / light / dark 循环）

## 风险与缓解

| 风险 | 缓解 |
|------|------|
| 双主题遗漏 `dark:` 类 | 逐组件检查，优先改共用令牌 |
| 防闪烁脚本与 Vite 冲突 | 仅放 `web/index.html`，构建后保留 |
| DateTree 默认折叠逻辑复杂 | 仅折叠非当前年/月，当年保持展开 |
