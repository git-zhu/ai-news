# AI 新闻速递

AI 领域新闻聚合门户：PowerShell RSS 采集 + Vue 3 SPA 展示（移动端适配、阅读优先 UI、浅色/深色主题）。

## 目录结构

```
AI-News/
├── web/                    # Vue 3 + Vite + Tailwind 源码
├── assets/                 # 构建产物 (JS/CSS)
├── index.html              # SPA 入口（构建生成）
├── manifest.json           # 站点索引（rebuild-index 生成）
├── lib/portal.ps1          # 子路径、公网域名等配置
├── docs/superpowers/       # UI 设计与实现计划文档
├── ai-news-collector.ps1   # 每日 RSS 采集（写 data.json + manifest + 周报）
├── rebuild-index.ps1       # 生成 manifest.json
├── build-weekly.ps1        # 聚合周报
├── build-web.ps1           # 构建并部署 Vue SPA
├── serve.ps1 / serve.bat   # 本地 HTTP 预览（前台运行）
├── start-ngrok.bat         # 构建 + 本地服务 + 打开公网地址（不启动 ngrok）
├── YYYY/MM/DD/data.json    # 每日新闻数据
└── weekly/YYYY-Www/data.json
```

## 前置条件

- **Node.js 18+**（构建前端）
- **Python 或 Node.js**（本地预览 HTTP 服务）
- **80 端口**（默认）通常需**以管理员身份**运行 PowerShell

## 一键启动（推荐）

| 文件 | 作用 |
|------|------|
| `start.bat` | 采集 → 构建 SPA → 后台启动服务 → 打开浏览器 |
| `start-serve.bat` | 构建 SPA → **前台**启动 HTTP 服务（窗口保持打开） |
| `serve.bat` | 仅启动 HTTP 服务（不构建） |
| `build-serve.bat` | 构建 → 打开浏览器 → 前台 HTTP 服务 |
| `start-ngrok.bat` | 构建 + 本地服务 + 打开公网地址 |
| `stop.bat` | 停止 80 端口上的 HTTP 服务 |
| `stop-ngrok.bat` | 停止 ngrok 进程（一般不需要，ngrok 开机自启） |

```powershell
.\start.ps1                  # 完整流程
.\start.ps1 -Mode serve        # 仅构建 + 预览
.\start.ps1 -Mode collect      # 仅采集
.\stop.ps1                     # 停止 HTTP 服务
```

**访问地址**（默认子路径 `/AI/AI-News/`，Hash 路由）：

```
http://localhost/AI/AI-News/#/
http://localhost/AI/AI-News/#/daily/2026/06/09
http://localhost/AI/AI-News/#/weekly/2026-W24
```

> 勿双击 `index.html`（`file://` 无法加载数据），必须通过 HTTP 服务访问。

## 分步命令

```powershell
# 1. 采集今日新闻（含 manifest + 周报更新）
.\ai-news-collector.ps1

# 2. 重建 manifest.json
.\rebuild-index.ps1

# 3. 构建前端
.\build-web.ps1

# 4. 本地预览（推荐双击 serve.bat，窗口不会闪退）
.\serve.ps1
# 端口被占用时可换：.\serve.ps1 -Port 8080
```

## 前端 UI

- **阅读优先**：浅色默认、大留白、系统字体，类似 Medium / Notion
- **深色模式**：顶栏右侧太阳/月亮按钮切换，偏好写入 `localStorage`
- **移动端**：触控区 ≥ 44px，sticky 顶栏，骨架屏加载态
- 源码在 `web/src/`，设计规格见 `docs/superpowers/specs/2026-06-10-portal-ui-redesign-design.md`

### 开发模式（热更新）

```powershell
cd web
npm install
npm run dev
# http://localhost:5173/AI/AI-News/
```

## 子路径与配置

本地 HTTP 服务从**父目录** `D:\Z\project` 启动，使 `/AI/AI-News/` 映射到本项目。

在 `lib/portal.ps1` 可修改：

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `DefaultPortalWebPath` | `/AI/AI-News/` | Vite `base` 与访问子路径 |
| `DefaultNgrokDomain` | `katerine-malvasian-jensen.ngrok-free.dev` | 公网固定域名 |

根路径部署（无子路径）：

```powershell
.\build-web.ps1 -BasePath /
.\serve.ps1 -BasePath /
```

## 数据契约

**manifest.json** — 首页导航（日期树、周报列表、今日精选）

**data.json** — 每日/每周新闻内容

| 字段 | 说明 |
|------|------|
| `curated` | `true` 时 RSS 脚本不覆盖该日 data.json |
| `items` | rank, title, description, link, heat_level, stars |

## 采集维度

RSS 源覆盖六个维度：Newsletter (A)、社区 (B)、产品 (C)、商业 (D)、研究 (E)、政策 (F)。

## ngrok 公网访问

ngrok 已配置为**开机自启**，本项目脚本**不会**启动 ngrok，只负责构建与本地 HTTP 服务。

```powershell
.\start-ngrok.bat
# 或分步
.\build-web.ps1
.\serve.ps1
```

公网地址：

```
https://katerine-malvasian-jensen.ngrok-free.dev/AI/AI-News/#/
https://katerine-malvasian-jensen.ngrok-free.dev/AI/AI-News/#/daily/2026/06/09
```

注意：

- ngrok 转发端口需与 `serve.ps1` 一致（默认 **80**）
- 免费版 ngrok 首次访问可能需点击「Visit Site」
- 项目已为 ngrok 域名自动添加 `ngrok-skip-browser-warning` 请求头

## 部署

1. 运行 `.\ai-news-collector.ps1` 确保有数据
2. 运行 `.\build-web.ps1` 构建前端
3. 将项目根目录（含 `index.html`、`assets/`、`manifest.json`、`YYYY/`、`weekly/`）部署到静态托管；若用子路径，托管需配置对应 `base`

## 定时任务

注册本项目采集脚本（每天定时执行）：

```powershell
.\register-task.ps1 -Time 08:00
```

任务名默认为 `AI-News-Daily`，执行 `ai-news-collector.ps1 -SkipOpen`（采集 → 更新 manifest → 周报）。

> 若系统中仍有旧任务 `AI_News_Collector`（指向 `Scripts\ai-news.ps1`），请删除或改用上述命令重新注册，以确保数据写入本项目目录。

## 常见问题

| 问题 | 处理 |
|------|------|
| 双击 bat 闪退 | 用 `serve.bat` / `start-serve.bat`（前台运行）；失败时会 pause |
| 80 端口绑定失败 | 以管理员身份运行，或 `.\serve.ps1 -Port 8080` |
| ngrok 域名冲突 | ngrok 已开机自启，勿重复启动；可用 `stop-ngrok.bat` 后手动重启 |
| 页面无数据 | 先运行 `.\rebuild-index.ps1` 和 `.\ai-news-collector.ps1` |
