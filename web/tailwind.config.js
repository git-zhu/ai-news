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
  plugins: [],
}
