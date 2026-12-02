<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Presensi Siswa', to: '/admin/presensi-siswa' }, { label: `Detail ${statusInfo.label}` }]"
      :title="`Detail Presensi · ${statusInfo.label}`"
      :subtitle="isBelum ? 'Siswa belum mengirim presensi hari ini.' : 'Rincian presensi harian siswa yang dikirim lewat aplikasi.'"
    >
      <router-link
        to="/admin/presensi-siswa"
        class="flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold leading-5 text-slate-900 hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-5 w-5" />
        Kembali
      </router-link>
      <router-link
        v-if="!loading && !loadError"
        :to="aksiUtama.to"
        class="flex items-center gap-2 rounded-xl bg-blue-600 px-4 py-2.5 text-sm font-semibold leading-5 text-white hover:bg-blue-700"
      >
        <AppIcon name="pencil" class="h-5 w-5" />
        {{ aksiUtama.label }}
      </router-link>
    </PageHeader>

    <PageSkeleton v-if="loading" />
    <div v-else-if="loadError" class="flex flex-col items-center gap-3 py-16 text-center">
      <p class="text-sm text-red-600">{{ loadError }}</p>
      <button type="button" class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50" @click="load">Coba lagi</button>
    </div>

    <div v-else class="flex flex-col gap-6">
      <ProfileSummary :name="siswa?.user?.name ?? '—'" :subline="subline">
        <template #badge>
          <span :class="['inline-flex shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4', statusInfo.box]">
            <span :class="['h-1.5 w-1.5 rounded-full', statusInfo.dot]" />
            {{ statusInfo.label }}
          </span>
        </template>
        <InfoItem icon="calendar" label="Tanggal Presensi" :value="tanggalLabel" />
        <InfoItem icon="building" label="Tempat PKL" :value="lokasi?.perusahaan?.nama" />
        <InfoItem icon="user-shield" label="Guru Pembimbing" :value="lokasi?.guru?.nama" />
        <InfoItem icon="user" label="Pembimbing Industri" :value="lokasi?.pembimbing_industri" />
      </ProfileSummary>

      <div class="grid grid-cols-1 items-start gap-6 xl:grid-cols-[minmax(0,1fr)_360px]">
        <div class="flex min-w-0 flex-col gap-6">
          <DetailCard title="Informasi Presensi" :description="infoDesc">
            <div v-if="isBelum" class="flex flex-col items-center gap-2 py-8 text-center">
              <span class="flex h-12 w-12 items-center justify-center rounded-full bg-slate-100 text-slate-400">
                <AppIcon name="hourglass" class="h-6 w-6" />
              </span>
              <p class="text-sm font-semibold text-slate-900">Siswa belum mengirim presensi hari ini</p>
              <p class="max-w-md text-xs text-slate-500">Jika siswa berhalangan, admin dapat menambah presensi manual.</p>
            </div>
            <div v-else class="grid grid-cols-1 gap-x-6 gap-y-5 md:grid-cols-2">
              <InfoItem icon="send" label="Waktu Kirim Presensi" :value="jamKirim" />
              <template v-if="status === 'libur'">
                <InfoItem icon="calendar" label="Status Kehadiran" :value="statusInfo.label" />
                <!-- BE belum punya field kategori libur -->
                <InfoItem icon="list" label="Kategori Libur" hint="Belum tersedia" disabled />
                <InfoItem icon="building" label="Mitra DU/DI" :value="lokasi?.perusahaan?.nama" />
              </template>
              <template v-else>
                <InfoItem icon="clock" label="Jam Shift" :value="jamShift" />
                <InfoItem :icon="ikonStatus" label="Status Kehadiran" :value="statusInfo.label" />
                <InfoItem v-if="adaLampiran" icon="calendar" :label="`Tanggal ${statusInfo.label}`" :value="formatDate(tanggal)" />
                <InfoItem v-else icon="pin" label="Lokasi Presensi" :value="perusahaan?.alamat" />
              </template>
              <InfoItem
                v-if="absensi.status_submit === 'failed'"
                icon="alert"
                label="Status Pengiriman"
                value="Gagal terkirim"
                hint="Siswa belum berhasil menyelesaikan pengiriman presensi (mis. unggah foto)."
              />
              <InfoItem v-if="absensi.korektor" icon="pencil" label="Dikoreksi Oleh" :value="absensi.korektor.name" />
            </div>
          </DetailCard>

          <DetailCard
            v-if="!isBelum"
            title="Lokasi Presensi"
            description="Titik biru: perusahaan beserta radius. Titik hijau: lokasi siswa saat mengirim presensi."
          >
            <div class="grid grid-cols-1 gap-6 md:grid-cols-[minmax(0,1fr)_270px]">
              <div v-if="adaPeta" ref="mapEl" class="isolate h-[260px] w-full overflow-hidden rounded-xl border border-slate-100 bg-slate-100"></div>
              <div v-else class="flex h-[260px] flex-col items-center justify-center gap-2 rounded-xl border border-slate-100 bg-slate-100 p-4 text-center">
                <AppIcon name="pin" class="h-8 w-8 text-slate-400" />
                <p class="text-xs text-slate-500">Koordinat tidak tersedia.</p>
              </div>

              <div class="flex min-w-0 flex-col gap-4">
                <span
                  v-if="jarak != null"
                  :class="[
                    'inline-flex w-fit items-center gap-1.5 rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4',
                    dalamRadius ? 'border-emerald-200 bg-emerald-50 text-emerald-700' : 'border-slate-200 bg-slate-100 text-slate-600',
                  ]"
                >
                  <span :class="['h-1.5 w-1.5 rounded-full', dalamRadius ? 'bg-emerald-700' : 'bg-slate-600']" />
                  {{ dalamRadius ? 'Di dalam radius' : 'Di luar radius' }}
                </span>
                <InfoItem icon="building" label="Perusahaan" :value="lokasi?.perusahaan?.nama" />
                <InfoItem icon="crosshair" label="Radius Presensi" :value="`${radiusMeter} meter`" />
                <InfoItem icon="pin" label="Lokasi Kirim Siswa" :value="koordinatSiswa" />
                <InfoItem icon="map-pin-check" label="Jarak ke Perusahaan" :value="formatJarak(jarak)" />
              </div>
            </div>
          </DetailCard>

          <DetailCard v-if="!isBelum && catatan" :title="catatan.title" :description="catatan.description">
            <p class="whitespace-pre-line break-words text-sm leading-5 text-slate-900">{{ absensi.keterangan || '—' }}</p>
          </DetailCard>
        </div>

        <aside class="flex min-w-0 flex-col gap-6">
          <DetailCard v-if="adaLampiran" title="Surat Keterangan" description="Siswa melampirkan foto atau berkas.">
            <div class="flex flex-col gap-4">
              <a v-if="berkas && berkasGambar" :href="berkas" target="_blank" rel="noopener" class="block">
                <img :src="berkas" alt="Surat keterangan" class="h-[200px] w-full rounded-xl bg-slate-200 object-cover" />
              </a>
              <div v-else class="flex h-[200px] flex-col items-center justify-center gap-2 rounded-xl bg-slate-200 px-4 text-center">
                <AppIcon name="file-text" class="h-8 w-8 text-slate-400" />
                <p class="text-xs font-semibold leading-4 text-slate-600">{{ berkas ? 'Pratinjau berkas' : 'Tidak ada berkas pendukung' }}</p>
              </div>
              <p v-if="berkas && waktuKirim" class="text-center text-[11px] leading-[14px] text-slate-500">Dikirim siswa {{ waktuKirim }}</p>

              <div v-if="berkas" class="flex items-center gap-3 rounded-xl border border-slate-100 p-3">
                <span class="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-blue-50 text-blue-600">
                  <AppIcon :name="berkasGambar ? 'camera' : 'file-text'" class="h-[18px] w-[18px]" />
                </span>
                <div class="flex min-w-0 flex-1 flex-col gap-0.5">
                  <p class="truncate text-xs font-semibold leading-[18px] text-slate-900" :title="namaBerkas">{{ namaBerkas }}</p>
                  <p class="text-[11px] leading-[14px] text-slate-500">{{ jenisBerkas }}</p>
                </div>
                <a
                  :href="berkas"
                  target="_blank"
                  rel="noopener"
                  title="Unduh berkas"
                  aria-label="Unduh berkas"
                  class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-900 hover:bg-slate-50"
                >
                  <AppIcon name="download" class="h-5 w-5" />
                </a>
              </div>
            </div>
          </DetailCard>

          <section v-if="status === 'libur' && !foto" class="flex items-start gap-3 rounded-xl border border-slate-200 bg-slate-100 px-4 py-3">
            <AppIcon name="alert" class="h-5 w-5 shrink-0 text-slate-600" />
            <div class="flex flex-col gap-0.5">
              <p class="text-xs font-semibold leading-[18px] text-slate-900">Tanpa foto</p>
              <p class="text-[11px] leading-[14px] text-slate-600">Presensi libur tidak memerlukan keterangan tambahan.</p>
            </div>
          </section>

          <!-- izin/sakit/libur: kartu foto cuma muncul kalau BE benar-benar kirim foto -->
          <DetailCard v-if="status === 'hadir' || isBelum || foto" :title="fotoTitle" :description="fotoDesc">
            <a v-if="foto" :href="foto" target="_blank" rel="noopener" class="block">
              <img :src="foto" alt="Foto presensi siswa" class="h-[260px] w-full rounded-xl bg-slate-200 object-cover" />
            </a>
            <div v-else class="flex h-[260px] flex-col items-center justify-center gap-2 rounded-xl bg-slate-200 px-4 text-center">
              <AppIcon name="camera" class="h-8 w-8 text-slate-400" />
              <p class="text-xs font-semibold leading-4 text-slate-600">{{ isBelum ? 'Belum ada foto selfie' : 'Foto Selfie' }}</p>
              <p class="text-[11px] leading-[14px] text-slate-500">
                {{ isBelum ? 'Foto muncul setelah siswa mengirim presensi.' : 'Foto tidak tersedia.' }}
              </p>
            </div>
            <p v-if="foto && waktuKirim" class="mt-3 text-center text-[11px] leading-[14px] text-slate-500">{{ waktuKirim }}</p>
          </DetailCard>
        </aside>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, nextTick } from 'vue'
import L from 'leaflet'
import 'leaflet/dist/leaflet.css'
import { useRoute } from 'vue-router'
import api, { getErrorMessage } from '../../services/api'
import { pickLokasi, formatDate, hariName, jamOnly } from '../../utils/siswa'
import { PRESENSI_STATUS, fotoUrl, isGambar, jarakMeter, formatJarak } from '../../utils/presensi'
import PageHeader from '../../components/PageHeader.vue'
import ProfileSummary from '../../components/ProfileSummary.vue'
import DetailCard from '../../components/DetailCard.vue'
import InfoItem from '../../components/InfoItem.vue'
import AppIcon from '../../components/AppIcon.vue'
import PageSkeleton from '../../components/PageSkeleton.vue'

// default sama kayak perusahaan.radius_presensi di BE
const RADIUS_DEFAULT_METER = 100

const IKON_STATUS = { hadir: 'circle-check', izin: 'clipboard-list', sakit: 'alert' }

const CATATAN = {
  izin: { title: 'Alasan Izin', description: 'Keterangan izin yang ditulis siswa.' },
  sakit: { title: 'Keluhan', description: 'Keterangan sakit yang ditulis siswa.' },
  libur: { title: 'Keterangan Libur', description: 'Catatan dari siswa.' },
}

const props = defineProps({ id: { type: [String, Number], default: null }, siswaId: { type: [String, Number], default: null } })
const route = useRoute()

const loading = ref(true)
const loadError = ref('')
const absensi = ref(null)
const siswa = ref(null)
const lokasi = ref(null)
const perusahaan = ref(null)
const waktuAbsen = ref(null)
const radiusMeter = computed(() => perusahaan.value?.radius_presensi ?? RADIUS_DEFAULT_METER)

const isBelum = computed(() => !props.id)
const status = computed(() => (isBelum.value ? 'belum' : absensi.value?.status ?? 'belum'))
const statusInfo = computed(() => PRESENSI_STATUS[status.value] ?? PRESENSI_STATUS.belum)
const ikonStatus = computed(() => IKON_STATUS[status.value] ?? 'circle-check')
const tanggal = computed(() => (isBelum.value ? route.query.tanggal : absensi.value?.tanggal))
const tanggalLabel = computed(() => (tanggal.value ? `${hariName(tanggal.value)}, ${formatDate(tanggal.value)}` : '—'))
const subline = computed(() => [siswa.value?.nis && `NIS ${siswa.value.nis}`, siswa.value?.kelas].filter(Boolean).join(' · '))

const aksiUtama = computed(() =>
  isBelum.value
    ? { label: 'Tambah Presensi', to: `/admin/presensi-siswa/tambah?siswa_id=${props.siswaId}&tanggal=${route.query.tanggal ?? ''}` }
    : { label: 'Edit Presensi', to: `/admin/presensi-siswa/${props.id}/edit` }
)

const infoDesc = computed(() =>
  waktuAbsen.value
    ? `Presensi dikirim satu kali per hari (dibuka ${waktuAbsen.value.mulai} – ${waktuAbsen.value.selesai}).`
    : 'Presensi dikirim satu kali per hari.'
)

const jamKirim = computed(() => (absensi.value?.jam_masuk ? `${jamOnly(absensi.value.jam_masuk)} WIB` : ''))
const waktuKirim = computed(() => {
  if (!tanggal.value || isBelum.value) return ''
  return jamKirim.value ? `${formatDate(tanggal.value)}, ${jamKirim.value}` : formatDate(tanggal.value)
})
const jamShift = computed(() => {
  const mulai = absensi.value?.jam_shift_mulai
  const selesai = absensi.value?.jam_shift_selesai
  if (!mulai && !selesai) return ''
  return `${jamOnly(mulai)} – ${jamOnly(selesai)} WIB`
})

const catatan = computed(() => {
  if (CATATAN[status.value]) return CATATAN[status.value]
  return absensi.value?.keterangan ? { title: 'Keterangan', description: 'Catatan pada presensi ini.' } : null
})

const foto = computed(() => fotoUrl(absensi.value?.foto_masuk))
const fotoTitle = computed(() => (status.value === 'hadir' || isBelum.value ? 'Foto Selfie' : 'Foto Presensi'))
const fotoDesc = computed(() => 'Diambil saat mengirim presensi.')

const adaLampiran = computed(() => status.value === 'izin' || status.value === 'sakit')
const berkas = computed(() => fotoUrl(absensi.value?.berkas_pendukung))
const berkasGambar = computed(() => isGambar(absensi.value?.berkas_pendukung))
const namaBerkas = computed(() => decodeURIComponent(String(absensi.value?.berkas_pendukung ?? '').split('?')[0].split('/').pop()))
const jenisBerkas = computed(() => {
  const ext = namaBerkas.value.includes('.') ? namaBerkas.value.split('.').pop().toUpperCase() : ''
  return `${berkasGambar.value ? 'Foto' : 'Berkas'} ${ext}`.trim()
})

const lat = computed(() => absensi.value?.latitude)
const lng = computed(() => absensi.value?.longitude)
const hasKoordinat = computed(() => lat.value != null && lng.value != null)
const koordinatSiswa = computed(() => (hasKoordinat.value ? `${Number(lat.value).toFixed(4)}, ${Number(lng.value).toFixed(4)}` : ''))

const jarak = computed(() => jarakMeter(lat.value, lng.value, perusahaan.value?.latitude, perusahaan.value?.longitude))
const dalamRadius = computed(() => jarak.value != null && jarak.value <= radiusMeter.value)

const mapEl = ref(null)
let map = null

const koordPerusahaan = computed(() => {
  const p = perusahaan.value
  return p?.latitude != null && p?.longitude != null ? [Number(p.latitude), Number(p.longitude)] : null
})
const koordKirim = computed(() => (hasKoordinat.value ? [Number(lat.value), Number(lng.value)] : null))
const adaPeta = computed(() => !!(koordKirim.value || koordPerusahaan.value))

const IKON_PIN = {
  perusahaan: '<path d="M6 22V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v18Z"/><path d="M6 12H4a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h2"/><path d="M18 9h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-2"/><path d="M10 6h4"/><path d="M10 10h4"/><path d="M10 14h4"/><path d="M10 18h4"/>',
  siswa: '<path d="M20 10c0 4.993-5.539 10.193-7.399 11.799a1 1 0 0 1-1.202 0C9.539 20.193 4 14.993 4 10a8 8 0 0 1 16 0"/><circle cx="12" cy="10" r="3"/>',
}

function pinIcon(jenis, warna) {
  return L.divIcon({
    className: '',
    iconSize: [16, 32],
    iconAnchor: [8, 16],
    html: `<span class="flex h-8 w-4 items-center justify-center rounded-full text-white ${warna}"><svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0">${IKON_PIN[jenis]}</svg></span>`,
  })
}

function initMap() {
  if (map) {
    map.remove()
    map = null
  }
  if (!adaPeta.value || !mapEl.value) return

  map = L.map(mapEl.value, { scrollWheelZoom: false, zoomControl: false, attributionControl: false })
  L.control.attribution({ prefix: false }).addTo(map)
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19, attribution: '&copy; OpenStreetMap' }).addTo(map)

  const pusat = koordPerusahaan.value
  const posisiSiswa = koordKirim.value
  const namaPerusahaan = lokasi.value?.perusahaan?.nama ?? 'Perusahaan'

  if (pusat) {
    L.circle(pusat, { radius: radiusMeter.value, stroke: false, fillColor: '#2563eb', fillOpacity: 0.75 }).addTo(map)
    L.marker(pusat, { icon: pinIcon('perusahaan', 'bg-blue-600') })
      .addTo(map)
      .bindTooltip(`${namaPerusahaan} (radius ${radiusMeter.value} m)`)
  }
  if (posisiSiswa) {
    L.marker(posisiSiswa, { icon: pinIcon('siswa', 'bg-emerald-700'), zIndexOffset: 1000 })
      .addTo(map)
      .bindTooltip('Lokasi kirim siswa')
  }

  if (pusat) {
    const batas = L.latLng(pusat).toBounds(radiusMeter.value * 2)
    if (posisiSiswa) batas.extend(posisiSiswa)
    map.fitBounds(batas, { padding: [32, 32], maxZoom: 18 })
  } else {
    map.setView(posisiSiswa, 17)
  }

  setTimeout(() => map?.invalidateSize(), 100)
}

onBeforeUnmount(() => {
  if (map) map.remove()
})

async function loadWaktuAbsen() {
  try {
    const res = await api.get('/api/waktu-absen')
    const row = res.data?.data?.[0]
    if (row?.mulai && row?.selesai) waktuAbsen.value = { mulai: jamOnly(row.mulai), selesai: jamOnly(row.selesai) }
  } catch {
  }
}

async function load() {
  loading.value = true
  loadError.value = ''
  try {
    let sid = props.siswaId
    if (props.id) {
      const res = await api.get(`/api/absensi/${props.id}`)
      absensi.value = res.data.data
      sid = absensi.value.siswa_id
    }
    const [s, l] = await Promise.all([api.get(`/api/siswa/${sid}`), api.get(`/api/siswa/${sid}/lokasi-pkl`), loadWaktuAbsen()])
    siswa.value = s.data.data
    lokasi.value = pickLokasi(l.data.data)
    if (lokasi.value?.perusahaan?.id) {
      perusahaan.value = (await api.get(`/api/perusahaan/${lokasi.value.perusahaan.id}`)).data.data
    }
  } catch (e) {
    loadError.value = getErrorMessage(e, 'Gagal memuat detail presensi.')
  } finally {
    loading.value = false
  }
  await nextTick()
  initMap()
}

onMounted(load)
</script>

<style>
.leaflet-control-attribution {
  font-size: 10px !important;
  background: rgba(255, 255, 255, 0.7) !important;
}
</style>
