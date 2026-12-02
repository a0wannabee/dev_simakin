const BULAN = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des']
const TZ = 'Asia/Jakarta'

export const AKUN_STATUS = {
  Aktif: { label: 'Aktif', box: 'border-emerald-200 bg-emerald-50 text-emerald-700', dot: 'bg-emerald-700' },
  Nonaktif: { label: 'Nonaktif', box: 'border-red-100 bg-red-50 text-red-700', dot: 'bg-red-700' },
}

function todayWib() {
  return new Intl.DateTimeFormat('en-CA', { timeZone: TZ }).format(new Date())
}

function previousDay(isoDate) {
  const d = new Date(`${isoDate}T00:00:00Z`)
  d.setUTCDate(d.getUTCDate() - 1)
  return d.toISOString().slice(0, 10)
}

export function formatLoginTerakhir(value) {
  if (!value) return 'Belum pernah'
  const m = /^(\d{4}-\d{2}-\d{2})[ T](\d{2}:\d{2})/.exec(String(value))
  if (!m) return '—'

  const [, date, time] = m
  const today = todayWib()
  if (date === today) return `Hari ini, ${time}`
  if (date === previousDay(today)) return `Kemarin, ${time}`

  const [y, mo, d] = date.split('-').map(Number)
  return `${d} ${BULAN[mo - 1]} ${y}, ${time}`
}
