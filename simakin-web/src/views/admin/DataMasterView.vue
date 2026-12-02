<template>
  <div class="p-4 sm:p-6 lg:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Data Master' }, { label: activeTab.label }]"
      title="Data Master"
      subtitle="Kelola data referensi yang dipakai di aplikasi siswa dan guru."
    >
      <router-link
        to="/admin/export-import"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
      >
        <AppIcon name="file-text" class="h-5 w-5" />
        Export / Import
      </router-link>

      <router-link
        v-if="activeTab.entity"
        :to="`/admin/data-master/${activeTab.key}/tambah`"
        class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-4 text-sm font-semibold text-white hover:bg-blue-700"
      >
        <AppIcon name="plus" class="h-5 w-5" />
        Tambah {{ activeTab.entity }}
      </router-link>
    </PageHeader>

    <div class="rounded-2xl border border-slate-100 bg-white">
      <div class="flex gap-6 overflow-x-auto border-b border-slate-100 px-4 sm:gap-8 sm:px-6">
        <button
          v-for="tab in tabs"
          :key="tab.key"
          type="button"
          :class="[
            'whitespace-nowrap border-b-2 py-3.5 text-sm font-semibold',
            tab.key === activeTab.key
              ? 'border-blue-600 text-blue-600'
              : 'border-transparent text-slate-500 hover:text-slate-900',
          ]"
          @click="selectTab(tab.key)"
        >
          {{ tab.label }}
        </button>
      </div>

      <MasterTab
        v-if="activeTab.key === 'jurusan'"
        key="jurusan"
        title="Data Program Studi"
        subtitle="Program studi aktif untuk penempatan PKL."
        entity="program studi"
        base-path="/admin/data-master/jurusan"
        :columns="jurusanColumns"
        :resource="jurusan"
        :rows="jurusanRows"
        :filters="[statusFilter]"
        :search-keys="['kode', 'nama', 'bidang_keahlian']"
        delete-message="Program studi yang masih dipakai kelas, siswa, atau kompetensi tidak bisa dihapus."
      />

      <MasterTab
        v-else-if="activeTab.key === 'kompetensi'"
        key="kompetensi"
        title="Data Kompetensi KI/KD"
        subtitle="Kompetensi yang dipilih siswa di dropdown jurnal harian."
        entity="kompetensi"
        base-path="/admin/data-master/kompetensi"
        :columns="kompetensiColumns"
        :resource="kompetensi"
        :filters="[kompetensiJurusanFilter, statusFilter]"
        :search-keys="['kode', 'nama', 'jurusan_nama']"
        delete-title="Hapus kompetensi?"
        delete-message="Jurnal yang sudah memakai kompetensi ini tetap menyimpan nama lamanya."
      />

      <MasterTab
        v-else-if="activeTab.key === 'gelombang'"
        key="gelombang"
        title="Data Gelombang PKL"
        subtitle="Gelombang aktif menentukan siswa yang bisa presensi dan mengisi jurnal."
        entity="gelombang"
        base-path="/admin/data-master/gelombang"
        :columns="gelombangColumns"
        :resource="gelombang"
        :rows="gelombangRows"
        :filters="[{ key: 'tahun_ajaran', label: 'Tahun Ajaran' }]"
        :search-keys="['nama', 'tahun_ajaran']"
        delete-title="Hapus gelombang PKL?"
        delete-message="Gelombang yang sudah punya penempatan siswa tidak bisa dihapus."
      >
        <template #cell-praktik="{ row }">
          <span class="inline-flex items-center gap-1.5">
            <AppIcon name="calendar" class="h-3.5 w-3.5 shrink-0 text-slate-400" />
            <span class="truncate">{{ row.praktik }}</span>
          </span>
        </template>
      </MasterTab>

      <MasterTab
        v-else-if="activeTab.key === 'perusahaan'"
        key="perusahaan"
        title="Data Perusahaan Mitra"
        subtitle="Perusahaan aktif muncul di daftar pilihan tempat PKL siswa."
        entity="perusahaan"
        base-path="/admin/data-master/perusahaan"
        :columns="perusahaanColumns"
        :resource="perusahaan"
        :rows="perusahaanRows"
        :filters="[{ key: 'bidang_usaha', label: 'Bidang' }, statusFilter]"
        :search-keys="['nama', 'alamat', 'pembimbing_industri', 'bidang_usaha']"
        delete-title="Hapus perusahaan mitra?"
        delete-message="Penempatan siswa yang aktif di perusahaan ini harus dipindahkan dulu."
        detailable
      >
        <template #cell-nama="{ row }">
          <div class="flex flex-col">
            <span class="text-xs font-semibold leading-[18px] text-slate-900">{{ row.nama }}</span>
            <span class="text-[11px] leading-[14px] text-slate-500">{{ row.bidang_usaha || '—' }}</span>
          </div>
        </template>
        <template #cell-alamat="{ row }">
          <span class="inline-flex items-center gap-1.5">
            <AppIcon name="pin" class="h-3.5 w-3.5 shrink-0 text-slate-400" />
            <span class="truncate">{{ row.alamat || '—' }}</span>
          </span>
        </template>
      </MasterTab>

      <MasterTab
        v-else-if="activeTab.key === 'sikap'"
        key="sikap"
        title="Indikator Soft Skill"
        subtitle="Indikator yang dinilai pembimbing industri tiap bulan lewat HP siswa."
        entity="soft skill"
        base-path="/admin/data-master/sikap"
        :columns="sikapColumns"
        :resource="sikap"
        :rows="sikapRows"
        :filters="[statusFilter]"
        :search-keys="['nama', 'deskripsi']"
        delete-title="Hapus indikator soft skill?"
        delete-message="Nilai penilaian bulanan yang sudah terisi tidak ikut berubah."
      />

      <div v-else class="px-4 py-16 text-center text-sm text-slate-500 sm:px-6">
        Data {{ activeTab.label }} belum tersedia. Menunggu endpoint dari BE.
      </div>
    </div>

  </div>
</template>

<script setup>
import { ref, computed, reactive, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import PageHeader from '../../components/PageHeader.vue'
import AppIcon from '../../components/AppIcon.vue'
import MasterTab from '../../components/MasterTab.vue'
import { useMasterResource } from '../../composables/useMasterResource'
import api from '../../services/api'
import { fetchAllPages } from '../../utils/siswa'
import { MEMAKAI_KUOTA } from '../../utils/lokasi'
import { cachedRequest } from '../../utils/requestCache'

const route = useRoute()
const router = useRouter()

const BELUM_ADA = '—' 

const toDate = (iso) => new Date(`${iso}T00:00:00`)
const fmt = (date, withYear) =>
  date.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', ...(withYear ? { year: 'numeric' } : {}) })

function rentang(mulai, selesai) {
  const a = toDate(mulai)
  const b = toDate(selesai)
  return `${fmt(a, a.getFullYear() !== b.getFullYear())} – ${fmt(b, true)}`
}

function statusGelombang(mulai, selesai, aktif) {
  if (aktif === false) return 'Nonaktif'
  const sekarang = new Date()
  if (sekarang < toDate(mulai)) return 'Akan Datang'
  if (sekarang > new Date(`${selesai}T23:59:59`)) return 'Selesai'
  return 'Aktif'
}

const warnaStatus = (nilai) =>
  ({
    Aktif: 'border-emerald-200 bg-emerald-50 text-emerald-700',
    'Akan Datang': 'border-blue-200 bg-blue-50 text-blue-700',
    Selesai: 'border-slate-200 bg-slate-100 text-slate-600',
    Nonaktif: 'border-slate-200 bg-slate-100 text-slate-600',
  })[nilai] ?? ''

const labelAktif = (row) => (row.is_active ? 'Aktif' : 'Nonaktif')

const statusFilter = {
  key: 'status_label',
  label: 'Status',
  options: [
    { value: 'Aktif', label: 'Aktif' },
    { value: 'Nonaktif', label: 'Nonaktif' },
  ],
}

const jurusan = reactive(useMasterResource('/api/jurusan', { name: 'Program Studi' }))
const kompetensi = reactive(
  useMasterResource('/api/kompetensi', {
    name: 'Kompetensi',
    normalize: (row) => ({
      ...row,
      jurusan_nama: row.jurusan?.nama ?? BELUM_ADA,
      jurusan_kode: row.jurusan?.kode ?? row.jurusan?.nama ?? BELUM_ADA,
      jurnal_count: BELUM_ADA, 
      status_label: labelAktif(row),
    }),
  })
)
const sikap = reactive(useMasterResource('/api/sikap', { name: 'Soft Skill' }))
const gelombang = reactive(
  useMasterResource('/api/gelombang', {
    name: 'Gelombang',
    normalize: (row) => ({
      ...row,
      praktik: rentang(row.praktik_mulai, row.praktik_selesai),
      status: statusGelombang(row.praktik_mulai, row.praktik_selesai, row.is_active),
    }),
  })
)
const perusahaan = reactive(useMasterResource('/api/perusahaan', { name: 'Perusahaan' }))

const siswaJurusan = ref(null)
const kompetensiJurusan = ref(null)
const siswaGelombang = ref(null)
const terisiPerusahaan = ref(null)

function hitungDari(map, id) {
  if (map === null) return '…'
  const v = map[id]
  if (v === null) return '…'
  return typeof v === 'number' ? v : BELUM_ADA
}

const totalDari = (url, params) =>
  cachedRequest(`total:${url}?${JSON.stringify(params)}`, () =>
    api.get(url, { params }).then((res) => res.data?.meta?.total ?? res.data?.data?.length ?? 0)
  )

async function hitungPerBaris(list, target, ambilTotal) {
  const sebelumnya = target.value ?? {}
  target.value = Object.fromEntries(list.map((r) => [r.id, sebelumnya[r.id] ?? null]))
  await Promise.allSettled(
    list.map(async (r) => {
      try {
        target.value[r.id] = await ambilTotal(r.id)
      } catch {
        target.value[r.id] = false
      }
    })
  )
}

async function hitungKuota() {
  try {
    const hasil = await Promise.all(MEMAKAI_KUOTA.map((status) => fetchAllPages('/api/lokasi-pkl', { status })))
    const map = {}
    for (const l of hasil.flat()) {
      const id = l.perusahaan?.id
      if (id) map[id] = (map[id] ?? 0) + 1
    }
    terisiPerusahaan.value = map
  } catch {
    terisiPerusahaan.value = false
  }
}

const jurusanRows = computed(() =>
  jurusan.rows.map((r) => ({
    ...r,
    bidang_keahlian: r.bidang_keahlian || BELUM_ADA,
    siswa: hitungDari(siswaJurusan.value, r.id),
    kompetensi_count: hitungDari(kompetensiJurusan.value, r.id),
    status_label: labelAktif(r),
  }))
)

const sikapRows = computed(() =>
  sikap.rows.map((r, i) => ({ ...r, no: i + 1, deskripsi: r.deskripsi || BELUM_ADA, status_label: labelAktif(r) }))
)

const gelombangRows = computed(() =>
  gelombang.rows.map((r) => ({ ...r, siswa: hitungDari(siswaGelombang.value, r.id) }))
)

const perusahaanRows = computed(() =>
  perusahaan.rows.map((r) => ({
    ...r,
    pembimbing_industri: r.pembimbing_industri || BELUM_ADA,
    kuota_label: terisiPerusahaan.value === null
      ? '…'
      : `${terisiPerusahaan.value === false ? BELUM_ADA : (terisiPerusahaan.value[r.id] ?? 0)} / ${r.kuota ?? BELUM_ADA}`,
    status_label: labelAktif(r),
  }))
)

const kompetensiJurusanFilter = computed(() => ({
  key: 'jurusan_nama',
  label: 'Program Studi',
  options: jurusan.rows.map((j) => ({ value: j.nama, label: j.nama })),
}))

const jurusanColumns = [
  { key: 'kode', label: 'Kode', width: 'w-[80px]', cellClass: 'font-semibold text-blue-600' },
  { key: 'nama', label: 'Program Studi', cellClass: 'font-semibold text-slate-900' },
  { key: 'bidang_keahlian', label: 'Bidang Keahlian', width: 'w-[190px]', cellClass: 'text-slate-600' },
  { key: 'siswa', label: 'Siswa', width: 'w-[70px]', cellClass: 'text-slate-600' },
  { key: 'kompetensi_count', label: 'Kompetensi', width: 'w-[96px]', cellClass: 'text-slate-600' },
  { key: 'status_label', label: 'Status', width: 'w-[110px]', badge: warnaStatus },
]
const kompetensiColumns = [
  { key: 'kode', label: 'Kode', width: 'w-[72px]', cellClass: 'font-semibold text-blue-600' },
  { key: 'nama', label: 'Kompetensi', cellClass: 'font-semibold text-slate-900' },
  { key: 'jurusan_kode', label: 'Program Studi', width: 'w-[110px]', cellClass: 'text-slate-600' },
  { key: 'jurnal_count', label: 'Dipakai di Jurnal', width: 'w-[140px]', cellClass: 'text-slate-400' },
  { key: 'status_label', label: 'Status', width: 'w-[110px]', badge: warnaStatus },
]
const sikapColumns = [
  { key: 'no', label: 'No', width: 'w-[48px]', cellClass: 'text-slate-600' },
  { key: 'nama', label: 'Indikator', width: 'w-[160px]', cellClass: 'font-semibold text-slate-900' },
  { key: 'deskripsi', label: 'Detail Indikator', cellClass: 'text-slate-600' },
  { key: 'status_label', label: 'Status', width: 'w-[110px]', badge: warnaStatus },
]
const gelombangColumns = [
  { key: 'nama', label: 'Gelombang', cellClass: 'font-semibold text-slate-900' },
  { key: 'tahun_ajaran', label: 'Tahun Ajaran', width: 'w-[120px]', cellClass: 'text-slate-600' },
  { key: 'praktik', label: 'Periode', width: 'w-[210px]', cellClass: 'text-slate-600' },
  { key: 'siswa', label: 'Siswa', width: 'w-[70px]', cellClass: 'text-slate-600' },
  { key: 'status', label: 'Status', width: 'w-[140px]', badge: warnaStatus },
]
const perusahaanColumns = [
  { key: 'nama', label: 'Perusahaan' },
  { key: 'alamat', label: 'Alamat', width: 'w-[220px]', cellClass: 'text-slate-600' },
  { key: 'pembimbing_industri', label: 'Pembimbing Industri', width: 'w-[160px]', cellClass: 'text-slate-600' },
  { key: 'kuota_label', label: 'Kuota', width: 'w-[90px]', cellClass: 'text-slate-600' },
  { key: 'status_label', label: 'Status', width: 'w-[110px]', badge: warnaStatus },
]

const tabs = [
  {
    key: 'jurusan',
    label: 'Program Studi',
    entity: 'Program Studi',
    resource: jurusan,
  },
  {
    key: 'kompetensi',
    label: 'Kompetensi KI/KD',
    entity: 'Kompetensi',
    resource: kompetensi,
  },
  { key: 'sikap', label: 'Soft Skill', entity: 'Soft Skill', resource: sikap },
  {
    key: 'gelombang',
    label: 'Gelombang PKL',
    entity: 'Gelombang',
    resource: gelombang,
  },
  {
    key: 'perusahaan',
    label: 'Perusahaan Mitra',
    entity: 'Perusahaan',
    resource: perusahaan,
  },
]

const activeTab = computed(() => tabs.find((t) => t.key === route.query.tab) ?? tabs[0])

function selectTab(key) {
  router.replace({ query: { tab: key } })
}

const tugas = {}
const sekali = (nama, fn) => (tugas[nama] ??= fn())

const muatJurusan = () => sekali('jurusan', () => jurusan.load())
const muatKompetensi = () => sekali('kompetensi', () => kompetensi.load())

function muatTab(key) {
  if (key === 'jurusan') {
    muatJurusan().then(() => {
      hitungPerBaris(jurusan.rows, siswaJurusan, (id) => totalDari('/api/siswa', { jurusan_id: id }))
      hitungPerBaris(jurusan.rows, kompetensiJurusan, (id) => totalDari('/api/kompetensi', { jurusan_id: id }))
    })
  } else if (key === 'kompetensi') {
    muatKompetensi()
    muatJurusan() 
  } else if (key === 'sikap') {
    sekali('sikap', () => sikap.load())
  } else if (key === 'gelombang') {
    sekali('gelombang', () => gelombang.load()).then(() =>
      hitungPerBaris(gelombang.rows, siswaGelombang, (id) => totalDari('/api/siswa', { gelombang_id: id }))
    )
  } else if (key === 'perusahaan') {
    sekali('perusahaan', () => perusahaan.load())
    sekali('kuota', hitungKuota)
  }
}

watch(() => activeTab.value.key, muatTab, { immediate: true })
</script>
