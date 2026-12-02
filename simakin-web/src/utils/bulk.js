import api, { getErrorMessage } from '../services/api'

export async function downloadTemplate(type) {
  const { data } = await api.get(`/api/templates/${type}`, { responseType: 'blob' })
  const url = URL.createObjectURL(data)
  const a = document.createElement('a')
  a.href = url
  a.download = `template-${type}.xlsx`
  a.click()
  URL.revokeObjectURL(url)
}

function saveBlob(blob, filename) {
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  a.click()
  URL.revokeObjectURL(url)
}

function filenameFrom(headers, fallback) {
  const disposition = headers?.['content-disposition'] ?? ''
  const match = /filename\*?=(?:UTF-8'')?"?([^";]+)"?/i.exec(disposition)
  if (!match) return fallback
  try {
    return decodeURIComponent(match[1])
  } catch {
    return match[1]
  }
}

// Unduh hasil export .xlsx dari BE (mis. GET /api/jurusan/export). `name` dipakai sebagai nama file cadangan.
export async function downloadExport(endpoint, name) {
  const res = await api.get(endpoint, { responseType: 'blob' })
  const today = new Date().toISOString().slice(0, 10)
  saveBlob(res.data, filenameFrom(res.headers, `${name}-${today}.xlsx`))
}

export async function templateErrorMessage(err) {
  const body = err.response?.data
  if (body instanceof Blob) {
    try {
      return JSON.parse(await body.text()).message || 'Template tidak dapat diunduh.'
    } catch {
      return 'Template tidak dapat diunduh.'
    }
  }
  return getErrorMessage(err, 'Template tidak dapat diunduh.')
}

export async function uploadExcel(endpoint, file) {
  const body = new FormData()
  body.append('file', file)
  const { data } = await api.post(endpoint, body)
  return data
}

export function uploadErrorMessage(err) {
  const status = err.response?.status
  if (!status || status >= 500 || [401, 403, 419, 429].includes(status)) return null
  if (status === 404) return 'Endpoint import belum tersedia di BE.'
  return getErrorMessage(err, 'Import gagal.')
}