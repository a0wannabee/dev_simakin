<template>
  <div class="p-4 sm:p-6 lg:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Monitoring' }, { label: 'Siswa Bimbingan' }]"
      title="Siswa Bimbingan"
      subtitle="Daftar siswa yang berada dalam bimbingan kamu."
    >
      <!-- belum ada endpoint export siswa bimbingan -->
      <span
        title="Segera hadir"
        class="flex cursor-not-allowed items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold leading-5 text-slate-900 opacity-50"
      >
        <AppIcon name="file-text" class="h-5 w-5" />
        Export Excel
      </span>
    </PageHeader>

    <div class="flex flex-col gap-6">
      <section class="grid grid-cols-2 gap-3 md:gap-5 xl:grid-cols-4">
        <StatCard v-for="s in stats" :key="s.label" v-bind="s" :loading="loading" />
      </section>

      <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
        <CardHeader
          title="Daftar Siswa Bimbingan"
          description="Klik detail untuk melihat progres presensi, jurnal, dan nilai."
        />

        <div class="flex gap-6 overflow-x-auto border-b border-slate-100 px-4 sm:px-6">
          <button
            v-for="t in tabs"
            :key="t.key"
            type="button"
            :class="[
              '-mb-px flex items-center gap-2 whitespace-nowrap border-b-2 px-1 py-3 text-sm font-semibold',
              tab === t.key ? 'border-blue-600 text-blue-600' : 'border-transparent text-slate-500 hover:text-slate-700',
            ]"
            @click="tab = t.key"
          >
            {{ t.label }}
            <span v-if="loading" class="h-[18px] w-6 animate-pulse rounded-full bg-slate-200"></span>
            <span v-else :class="['rounded-full px-2 py-0.5 text-[11px] leading-[14px]', tab === t.key ? 'bg-blue-50' : 'bg-slate-200']">
              {{ t.count }}
            </span>
          </button>
        </div>

        <form class="flex flex-wrap items-center gap-3 px-4 py-4 sm:px-6" @submit.prevent="applyFilters">
          <label class="flex h-10 w-full min-w-0 items-center gap-2.5 rounded-xl border border-slate-100 bg-slate-100 px-3 focus-within:ring-2 focus-within:ring-blue-200 sm:min-w-[240px] sm:flex-1">
            <AppIcon name="search" class="h-5 w-5 shrink-0 text-slate-400" />
            <input
              ref="searchInput"
              v-model="draft.search"
              type="text"
              placeholder="Cari nama / NIS siswa…"
              class="min-w-0 flex-1 bg-transparent text-sm outline-none placeholder:text-slate-400"
            />
            <span class="hidden rounded-md border border-slate-200 bg-white px-1.5 py-0.5 text-[11px] font-medium leading-[14px] text-slate-500 md:block">Ctrl K</span>
          </label>

          <SelectDropdown
            v-model="draft.program"
            class="w-full sm:w-[200px]"
            icon="cap"
            placeholder="Semua Program"
            :options="programItems"
          />

          <SelectDropdown
            v-model="draft.perusahaan"
            class="w-full sm:w-[200px]"
            icon="building"
            placeholder="Semua Perusahaan"
            :options="perusahaanItems"
          />

          <button type="submit" class="flex h-10 w-full items-center justify-center gap-2 rounded-xl bg-blue-50 px-4 text-sm font-semibold text-blue-600 hover:bg-blue-100 sm:w-auto">
            <AppIcon name="filter" class="h-5 w-5" />
            Terapkan
          </button>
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

          <template #cell-program="{ row }">
            <span class="sm:truncate">{{ row.program || '—' }}</span>
          </template>

          <template #cell-tempat="{ row }">
            <div class="flex min-w-0 items-center gap-1.5">
              <AppIcon name="building" class="h-3.5 w-3.5 shrink-0 text-slate-400" />
              <span class="sm:truncate">{{ row.tempat || '—' }}</span>
            </div>
          </template>

          <template #cell-status="{ row }">
            <span :class="['inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4', BIMBINGAN_STATUS[row.status].box]">
              <span :class="['h-1.5 w-1.5 rounded-full', BIMBINGAN_STATUS[row.status].dot]" />
              {{ BIMBINGAN_STATUS[row.status].label }}
            </span>
          </template>

          <template #actions="{ row }">
            <router-link
              :to="`/guru/siswa-bimbingan/${row.id}`"
              class="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
              aria-label="Lihat detail siswa"
              title="Lihat detail siswa"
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
import { ref, reactive, computed, watch, onMounted } from 'vue'
import { getErrorMessage } from '../../services/api'
import { useAuthStore } from '../../stores/auth'
import { fetchAllPages } from '../../utils/siswa'
import { BIMBINGAN_STATUS } from '../../utils/lokasi'
import PageHeader from '../../components/PageHeader.vue'
import CardHeader from '../../components/CardHeader.vue'
import StatCard from '../../components/StatCard.vue'
import AppIcon from '../../components/AppIcon.vue'
import AdminTable from '../../components/AdminTable.vue'
import SelectDropdown from '../../components/SelectDropdown.vue'
import { useListState } from '../../composables/useListState'
import { useSearchShortcut } from '../../composables/useSearchShortcut'

const PAGE_SIZE = 7

// lebar kolom udah include padding 16px
const columns = [
  { key: 'nama', label: 'Nama Siswa' },
  { key: 'nis', label: 'NIS', width: 'w-[96px]' },
  { key: 'program', label: 'Program Studi', width: 'w-[200px]' },
  { key: 'tempat', label: 'Tempat PKL', width: 'w-[200px]' },
  { key: 'status', label: 'Status', width: 'w-[130px]' },
]

// 1 penempatan per siswa: active > pending > completed, cancelled dilewati
const URUTAN = { active: 3, pending: 2, completed: 1 }

const auth = useAuthStore()

const rows = ref([])
const loading = ref(true)
const error = ref('')
const page = ref(1)
const tab = ref('semua')
const searchInput = ref(null)
useSearchShortcut(searchInput)

const draft = reactive({ search: '', program: '', perusahaan: '' })
const applied = reactive({ ...draft })

// balik dari detail, state list dipulihin
useListState('guru-siswa-bimbingan', ['/guru/siswa-bimbingan/'], {
  snapshot: () => ({ page: page.value, tab: tab.value, applied: { ...applied } }),
  restore: (s) => {
    page.value = s.page
    tab.value = s.tab
    Object.assign(applied, s.applied)
    Object.assign(draft, s.applied)
  },
})

// username guru = NIP, dicocokin ke guru.nip di penempatan PKL
async function load() {
  loading.value = true
  error.value = ''
  try {
    const nip = auth.user?.username
    if (!nip) throw new Error('Data akun guru tidak ditemukan.')

    const [lokasiAll, siswa] = await Promise.all([fetchAllPages('/api/lokasi-pkl'), fetchAllPages('/api/siswa')])
    const siswaMap = new Map(siswa.map((s) => [s.id, s]))

    const perSiswa = new Map()
    for (const l of lokasiAll) {
      if (l.guru?.nip !== nip || !URUTAN[l.status] || !l.siswa?.id) continue
      const lama = perSiswa.get(l.siswa.id)
      const lebihBaik =
        !lama || URUTAN[l.status] > URUTAN[lama.status] || (URUTAN[l.status] === URUTAN[lama.status] && l.id > lama.id)
      if (lebihBaik) perSiswa.set(l.siswa.id, l)
    }

    rows.value = [...perSiswa.values()]
      .map((l) => {
        const s = siswaMap.get(l.siswa.id)
        return {
          id: l.siswa.id,
          nama: l.siswa.nama ?? '—',
          nis: l.siswa.nis ?? '—',
          kelas: s?.kelas ?? '',
          program: s?.jurusan?.nama ?? '',
          tempat: l.perusahaan?.nama ?? '',
          status: l.status,
        }
      })
      .sort((a, b) => a.nama.localeCompare(b.nama))
  } catch (e) {
    console.error('Siswa bimbingan gagal dimuat:', e)
    error.value = e.message === 'Data akun guru tidak ditemukan.' ? e.message : getErrorMessage(e, 'Gagal memuat data siswa bimbingan.')
  } finally {
    loading.value = false
  }
}

function applyFilters() {
  Object.assign(applied, draft)
  page.value = 1
}

const programItems = computed(() => [
  { value: '', label: 'Semua Program' },
  ...[...new Set(rows.value.map((r) => r.program).filter(Boolean))].sort().map((p) => ({ value: p, label: p })),
])
const perusahaanItems = computed(() => [
  { value: '', label: 'Semua Perusahaan' },
  ...[...new Set(rows.value.map((r) => r.tempat).filter(Boolean))].sort().map((p) => ({ value: p, label: p })),
])

const base = computed(() => {
  const q = applied.search.toLowerCase()
  return rows.value.filter(
    (r) =>
      (!q || `${r.nama} ${r.nis}`.toLowerCase().includes(q)) &&
      (!applied.program || r.program === applied.program) &&
      (!applied.perusahaan || r.tempat === applied.perusahaan)
  )
})

const count = (list, st) => list.filter((r) => r.status === st).length

const tabs = computed(() => [
  { key: 'semua', label: 'Semua', count: base.value.length },
  { key: 'active', label: 'Aktif', count: count(base.value, 'active') },
  { key: 'completed', label: 'Selesai', count: count(base.value, 'completed') },
  { key: 'pending', label: 'Belum Mulai', count: count(base.value, 'pending') },
])

const filtered = computed(() => (tab.value === 'semua' ? base.value : base.value.filter((r) => r.status === tab.value)))

const stats = computed(() => {
  const all = rows.value
  const aktif = all.filter((r) => r.status === 'active')
  const unik = (list, key) => new Set(list.map((r) => r[key]).filter(Boolean)).size
  // null pas loading biar StatCard tampil skeleton
  const v = (n) => (loading.value ? null : n)
  return [
    { label: 'Total Siswa', value: v(all.length), hint: `${unik(all, 'program')} program studi`, icon: 'users', tone: 'blue' },
    { label: 'PKL Aktif', value: v(aktif.length), hint: `di ${unik(aktif, 'tempat')} perusahaan`, icon: 'briefcase', tone: 'green' },
    { label: 'Selesai PKL', value: v(count(all, 'completed')), hint: 'PKL sudah berakhir', icon: 'cap', tone: 'blue' },
    { label: 'Belum Mulai', value: v(count(all, 'pending')), hint: 'menunggu penempatan', icon: 'hourglass', tone: 'amber' },
  ]
})

watch(tab, () => (page.value = 1))

onMounted(load)
</script>
