<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Siswa PKL', to: backTo }, { label: 'Riwayat Jurnal' }]"
      title="Riwayat Jurnal Siswa"
      subtitle="Riwayat lengkap pengisian jurnal harian siswa."
    >
      <router-link
        :to="`${backTo}/${id}`"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-4 w-4" />
        Kembali
      </router-link>
      <button
        type="button"
        disabled
        :title="NOT_AVAILABLE"
        class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-4 text-sm font-semibold text-white disabled:cursor-not-allowed disabled:opacity-60"
      >
        <AppIcon name="download" class="h-4 w-4" />
        Export Excel
      </button>
    </PageHeader>

    <div v-if="error" class="mb-6 flex flex-col items-center gap-3 py-10 text-center">
      <p class="text-sm text-red-600">{{ error }}</p>
      <button type="button" class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50" @click="loadSiswa">
        Coba lagi
      </button>
    </div>

    <div class="flex flex-col gap-6">
      <ProfileSummary :name="siswa?.user?.name" :subline="subline">
        <template #badge>
          <span
            class="inline-flex shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border border-slate-200 bg-slate-100 px-2.5 py-[3px] text-xs font-semibold leading-4 text-slate-600"
          >
            <span class="h-1.5 w-1.5 rounded-full bg-slate-500" />
            Jurnal belum tersedia
          </span>
        </template>
      </ProfileSummary>

      <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
        <CardHeader title="Riwayat Jurnal" :description="`Periode ${formatDate(range.from, true)} – ${formatDate(range.to, true)}.`" />

        <div class="flex gap-6 overflow-x-auto border-b border-slate-200 px-4 sm:px-6">
          <span class="flex items-center gap-2 whitespace-nowrap border-b-2 border-blue-600 px-1 py-3 text-sm font-semibold text-blue-600">
            Semua
            <span class="rounded-full bg-blue-50 px-2 py-0.5 text-[11px] text-blue-600">—</span>
          </span>
        </div>

        <div class="flex flex-wrap items-center justify-between gap-3 px-4 py-4 sm:px-6">
          <div class="flex flex-wrap items-center gap-3">
            <button
              type="button"
              disabled
              :title="NOT_AVAILABLE"
              class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 text-xs text-slate-600 disabled:cursor-not-allowed disabled:opacity-60"
            >
              <AppIcon name="calendar" class="h-4 w-4 text-slate-400" />
              {{ rangeLabel }}
              <AppIcon name="chevron-down" class="h-4 w-4 text-slate-400" />
            </button>
            <button
              type="button"
              disabled
              :title="NOT_AVAILABLE"
              class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 text-xs text-slate-600 disabled:cursor-not-allowed disabled:opacity-60"
            >
              <AppIcon name="book-check" class="h-4 w-4 text-slate-400" />
              Semua Kompetensi
              <AppIcon name="chevron-down" class="h-4 w-4 text-slate-400" />
            </button>
          </div>
          <button
            type="button"
            disabled
            :title="NOT_AVAILABLE"
            class="flex h-10 items-center gap-2 rounded-xl bg-blue-50 px-4 text-sm font-semibold text-blue-600 disabled:cursor-not-allowed disabled:opacity-60"
          >
            <AppIcon name="filter" class="h-5 w-5" />
            Terapkan
          </button>
        </div>

        <div class="overflow-x-auto">
          <div class="min-w-[720px]">
            <div class="flex items-center gap-4 border-t border-slate-100 bg-slate-100 px-4 py-2.5 sm:px-6">
              <span
                v-for="col in columns"
                :key="col.label"
                :class="[col.width, 'shrink-0 text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500', col.width === 'flex-1' && '!shrink']"
              >
                {{ col.label }}
              </span>
            </div>

            <div class="flex flex-col items-center gap-2 px-6 py-12 text-center">
              <span class="flex h-11 w-11 items-center justify-center rounded-xl bg-slate-100 text-slate-400">
                <AppIcon name="book-check" class="h-5 w-5" />
              </span>
              <p class="text-sm font-semibold text-slate-900">Riwayat jurnal belum tersedia</p>
              <p class="max-w-md text-xs leading-[18px] text-slate-500">
                Endpoint jurnal harian belum ada di API. Tabel, filter, dan ekspor akan aktif setelah fitur ini tersedia.
              </p>
            </div>
          </div>
        </div>

        <DataPagination :page="1" :last-page="1" :total="0" item-label="jurnal" empty-label="jurnal" />
      </section>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api, { getErrorMessage } from '../../services/api'
import { pickLokasi, formatDate, parseDate, toIso } from '../../utils/siswa'
import PageHeader from '../../components/PageHeader.vue'
import CardHeader from '../../components/CardHeader.vue'
import ProfileSummary from '../../components/ProfileSummary.vue'
import AppIcon from '../../components/AppIcon.vue'
import DataPagination from '../../components/DataPagination.vue'

const props = defineProps({
  id: { type: String, required: true },
})

const backTo = '/admin/master-data/siswa'
const NOT_AVAILABLE = 'Belum tersedia: endpoint jurnal belum ada di API.'

const columns = [
  { label: 'Tanggal', width: 'w-[150px]' },
  { label: 'Kompetensi & Kegiatan', width: 'flex-1' },
  { label: 'Status', width: 'w-[150px]' },
  { label: '', width: 'w-10' },
]

const today = new Date()
const range = { from: toIso(new Date(today.getFullYear(), today.getMonth(), 1)), to: toIso(today) }
const rangeLabel = computed(() => {
  const a = parseDate(range.from)
  const b = parseDate(range.to)
  const sameMonth = a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear()
  return sameMonth ? `${String(a.getDate()).padStart(2, '0')} – ${formatDate(range.to, true)}` : `${formatDate(range.from, true)} – ${formatDate(range.to, true)}`
})

const siswa = ref(null)
const lokasi = ref(null)
const error = ref('')

const subline = computed(() =>
  siswa.value ? [`NIS ${siswa.value.nis}`, siswa.value.kelas, lokasi.value?.perusahaan?.nama].filter(Boolean).join(' · ') : ''
)

async function loadSiswa() {
  error.value = ''
  try {
    const [s, lok] = await Promise.all([
      api.get(`/api/siswa/${props.id}`),
      api.get(`/api/siswa/${props.id}/lokasi-pkl`),
    ])
    siswa.value = s.data.data
    lokasi.value = pickLokasi(lok.data.data)
  } catch (err) {
    error.value = getErrorMessage(err, 'Gagal memuat data siswa.')
  }
}

onMounted(loadSiswa)
</script>
