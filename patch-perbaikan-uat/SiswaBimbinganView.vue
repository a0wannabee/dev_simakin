<template>
  <div class="p-4 sm:p-6 lg:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Monitoring' }, { label: 'Siswa Bimbingan' }]"
      title="Siswa Bimbingan"
      subtitle="Daftar siswa PKL yang kamu bimbing beserta tempat PKL dan presensi hari ini."
    />

    <div class="flex flex-col gap-6">
      <section class="grid grid-cols-2 gap-3 md:gap-5 xl:grid-cols-4">
        <StatCard v-for="s in stats" :key="s.label" v-bind="s" :loading="loading" />
      </section>

      <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
        <CardHeader title="Daftar Siswa Bimbingan" :description="`Presensi per ${tanggalLabel}.`" />

        <form class="flex flex-wrap items-center gap-3 px-4 py-4 sm:px-6" @submit.prevent>
          <label class="flex h-10 w-full min-w-0 items-center gap-2.5 rounded-xl border border-slate-100 bg-slate-100 px-3 focus-within:ring-2 focus-within:ring-blue-200 sm:min-w-[240px] sm:flex-1">
            <AppIcon name="search" class="h-5 w-5 shrink-0 text-slate-400" />
            <input
              v-model="search"
              type="search"
              placeholder="Cari nama, NIS, atau tempat PKL"
              class="h-full min-w-0 flex-1 bg-transparent text-sm text-slate-900 placeholder:text-slate-400 focus:outline-none"
            />
          </label>
        </form>

        <div v-if="error" class="flex flex-col items-center gap-3 border-t border-slate-100 px-6 py-12 text-center">
          <p class="text-sm text-red-600">{{ error }}</p>
          <button type="button" class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50" @click="load">Coba lagi</button>
        </div>

        <AdminTable
          v-else
          v-model:page="page"
          :columns="columns"
          :rows="filtered"
          :per-page="PAGE_SIZE"
          :loading="loading"
          entity="siswa"
          actions-width="w-[72px]"
        >
          <template #cell-nama="{ row }">
            <div class="flex min-w-0 items-center gap-2.5">
              <span class="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-blue-100 text-blue-600">
                <AppIcon name="user" class="h-5 w-5" />
              </span>
              <div class="min-w-0">
                <p class="truncate text-xs font-semibold leading-[18px] text-slate-900">{{ row.nama }}</p>
                <p class="truncate text-[11px] leading-[14px] text-slate-500">{{ row.kelas || '—' }}</p>
              </div>
            </div>
          </template>

          <template #cell-tempat="{ row }">
            <div class="flex min-w-0 items-center gap-1.5">
              <AppIcon name="building" class="h-3.5 w-3.5 shrink-0 text-slate-400" />
              <span class="sm:truncate">{{ row.tempat }}</span>
            </div>
          </template>

          <template #cell-status="{ row }">
            <span :class="['inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4', PRESENSI_STATUS[row.status].box]">
              <span :class="['h-1.5 w-1.5 rounded-full', PRESENSI_STATUS[row.status].dot]" />
              {{ PRESENSI_STATUS[row.status].label }}
            </span>
          </template>

          <template #actions="{ row }">
            <router-link
              :to="`/guru/presensi-siswa/siswa/${row.siswaId}`"
              class="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
              aria-label="Lihat riwayat presensi"
              title="Lihat riwayat presensi"
            >
              <AppIcon name="eye" class="h-5 w-5" />
            </router-link>
          </template>
        </AdminTable>
      </section>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch, onMounted } from 'vue'
import api, { getErrorMessage } from '../../services/api'
import { useAuthStore } from '../../stores/auth'
import { fetchAllPages, jamOnly, formatDate, toIso } from '../../utils/siswa'
import { PRESENSI_STATUS } from '../../utils/presensi'
import PageHeader from '../../components/PageHeader.vue'
import CardHeader from '../../components/CardHeader.vue'
import StatCard from '../../components/StatCard.vue'
import AppIcon from '../../components/AppIcon.vue'
import AdminTable from '../../components/AdminTable.vue'

const PAGE_SIZE = 9

const columns = [
  { key: 'nama', label: 'Nama Siswa' },
  { key: 'nis', label: 'NIS', width: 'w-[96px]' },
  { key: 'jurusan', label: 'Program Studi', width: 'w-[160px]' },
  { key: 'tempat', label: 'Tempat PKL', width: 'w-[216px]' },
  { key: 'status', label: 'Presensi Hari Ini', width: 'w-[150px]' },
  { key: 'jam', label: 'Waktu Kirim', width: 'w-[104px]' },
]

const auth = useAuthStore()
const today = toIso(new Date())
const tanggalLabel = formatDate(today)

const rows = ref([])
const loading = ref(true)
const error = ref('')
const page = ref(1)
const search = ref('')

const filtered = computed(() => {
  const q = search.value.trim().toLowerCase()
  if (!q) return rows.value
  return rows.value.filter((r) => [r.nama, r.nis, r.tempat].some((v) => String(v ?? '').toLowerCase().includes(q)))
})

watch(search, () => {
  page.value = 1
})

const stats = computed(() => {
  const list = rows.value
  const sudah = list.filter((r) => r.status !== 'belum').length
  const v = (n) => (loading.value ? null : n)
  return [
    { label: 'Total Siswa Bimbingan', value: v(list.length), hint: 'penempatan aktif', icon: 'users', tone: 'blue' },
    { label: 'Perusahaan', value: v(new Set(list.map((r) => r.tempat)).size), hint: 'tempat PKL', icon: 'building', tone: 'amber' },
    { label: 'Sudah Presensi', value: v(sudah), hint: 'hari ini', icon: 'user-check', tone: 'green' },
    { label: 'Belum Presensi', value: v(list.length - sudah), hint: 'hari ini', icon: 'circle-x', tone: 'red' },
  ]
})

async function resolveGuruId() {
  // 1) dari /api/user (relasi guru), 2) fallback: lokasi PKL yang guru.nip = username (NIP)
  let id = auth.user?.guru?.id
  if (!id) {
    const { data } = await api.get('/api/user')
    id = data?.guru?.id
  }
  if (id) return id
  const nip = auth.user?.username
  const lokasi = await fetchAllPages('/api/lokasi-pkl', { status: 'active' })
  return lokasi.find((l) => l.guru?.nip && l.guru.nip === nip)?.guru?.id ?? null
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const [guruId, siswa] = await Promise.all([resolveGuruId(), fetchAllPages('/api/siswa')])
    if (!guruId) {
      rows.value = []
      return
    }

    const siswaMap = new Map(siswa.map((s) => [s.id, s]))
    const { data } = await api.get(`/api/guru/${guruId}/siswa-bimbingan`, { params: { tanggal: today } })

    rows.value = (data.data ?? [])
      .map((r) => {
        const s = siswaMap.get(r.siswa.id)
        return {
          id: r.siswa.id,
          siswaId: r.siswa.id,
          nama: r.siswa.nama ?? '—',
          nis: r.siswa.nis ?? '—',
          kelas: s?.kelas ?? '',
          jurusan: s?.jurusan?.nama ?? '—',
          tempat: r.perusahaan ?? '—',
          status: r.presensi_hari_ini?.status ?? 'belum',
          jam: r.presensi_hari_ini ? jamOnly(r.presensi_hari_ini.jam_masuk) : '—',
        }
      })
      .sort((a, b) => a.nama.localeCompare(b.nama))
  } catch (err) {
    error.value = getErrorMessage(err, err?.message || 'Gagal memuat data siswa bimbingan.')
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>
