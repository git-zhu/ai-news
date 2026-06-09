export type HeatLevel = 'hot' | 'mid' | 'low'

export interface AdditionalLink {
  url: string
  source: string
}

export interface NewsItem {
  rank: number
  title: string
  description: string
  link: string
  sources?: string[]
  additional_links?: AdditionalLink[]
  heat_level: HeatLevel
  stars: number
}

export interface NewsData {
  date: string
  curated?: boolean
  generated_at?: string
  footer?: string
  total: number
  type?: string
  week_label?: string
  date_range?: string
  items: NewsItem[]
}

export interface DayEntry {
  day: string
  date: string
  total: number
  weekday: string
  data_path: string
}

export interface MonthEntry {
  month: string
  label: string
  days: DayEntry[]
}

export interface YearEntry {
  year: string
  months: MonthEntry[]
}

export interface WeekEntry {
  week_id: string
  data_path: string
  range: string
  total: number
}

export interface LatestEntry {
  date: string
  data_path: string
  total: number
  preview: string
}

export interface Manifest {
  generated_at: string
  total_days: number
  latest: LatestEntry | null
  years: YearEntry[]
  weeks: WeekEntry[]
  current_week: string
}
