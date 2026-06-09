import type { Manifest, NewsData } from '../types/news'

function resolveDataUrl(path: string): string {
  if (typeof window !== 'undefined' && window.location.protocol === 'file:') {
    throw new Error(
      '无法通过 file:// 打开。请运行 .\\serve.ps1 后访问 http://localhost/AI/AI-News/#/'
    )
  }
  const clean = path.replace(/^\//, '')
  return new URL(clean, document.baseURI).href
}

function buildFetchInit(): RequestInit {
  // ngrok 免费版：避免 fetch 返回警告页 HTML 而非 JSON
  if (typeof window !== 'undefined' && /ngrok/i.test(window.location.hostname)) {
    return { headers: { 'ngrok-skip-browser-warning': '1' } }
  }
  return {}
}

async function fetchJson<T>(path: string): Promise<T> {
  const url = resolveDataUrl(path)
  const res = await fetch(url, buildFetchInit())
  if (!res.ok) throw new Error(`HTTP ${res.status}: ${path}`)
  const text = await res.text()
  try {
    return JSON.parse(text) as T
  } catch {
    throw new Error(`Invalid JSON from ${path} (got HTML?)`)
  }
}

export function fetchManifest(): Promise<Manifest> {
  return fetchJson<Manifest>('manifest.json')
}

export function fetchDailyData(year: string, month: string, day: string): Promise<NewsData> {
  return fetchJson<NewsData>(`${year}/${month}/${day}/data.json`)
}

export function fetchWeeklyData(weekId: string): Promise<NewsData> {
  return fetchJson<NewsData>(`weekly/${weekId}/data.json`)
}
