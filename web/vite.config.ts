import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import path from 'node:path'
import fs from 'node:fs'
import { fileURLToPath } from 'node:url'
import type { IncomingMessage } from 'node:http'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const portalRoot = path.resolve(__dirname, '..')

const defaultBase = '/AI/AI-News/'
const rawBase = process.env.VITE_BASE_PATH || defaultBase
const base =
  rawBase === '/' || rawBase === './'
    ? './'
    : rawBase.endsWith('/')
      ? rawBase
      : rawBase + '/'
const basePrefix = base === './' ? '' : base.replace(/\/$/, '')

function stripBasePrefix(url: string): string {
  if (!basePrefix || !url.startsWith(basePrefix)) return url
  const rest = url.slice(basePrefix.length)
  return rest ? (rest.startsWith('/') ? rest : '/' + rest) : '/'
}

function servePortalData() {
  return {
    name: 'serve-portal-data',
    configureServer(server: import('vite').ViteDevServer) {
      server.middlewares.use((req: IncomingMessage, res, next) => {
        const url = stripBasePrefix((req.url ?? '').split('?')[0])
        if (
          url === '/manifest.json' ||
          /^\/\d{4}\/\d{2}\/\d{2}\/data\.json$/.test(url) ||
          /^\/weekly\/\d{4}-W\d{2}\/data\.json$/.test(url)
        ) {
          const filePath = path.join(portalRoot, url.replace(/^\//, '').replace(/\//g, path.sep))
          if (fs.existsSync(filePath)) {
            res.setHeader('Content-Type', 'application/json; charset=utf-8')
            fs.createReadStream(filePath).pipe(res)
            return
          }
        }
        next()
      })
    },
  }
}

export default defineConfig({
  plugins: [vue(), servePortalData()],
  base,
  build: {
    outDir: path.resolve(__dirname, '../dist-web'),
    emptyOutDir: true,
  },
  resolve: {
    alias: {
      '@': path.resolve(__dirname, 'src'),
    },
  },
})
