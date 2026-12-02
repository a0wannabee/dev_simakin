<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Siswa PKL', to: backTo }, { label: 'Riwayat' }]"
      title="Riwayat Penilaian Bulanan"
      subtitle="Nilai bulanan dari pembimbing industri untuk siswa ini."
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
        <AppIcon name="printer" class="h-4 w-4" />
        Cetak Rekap
      </button>
    </PageHeader>

    <PageSkeleton v-if="loading" />
    <div v-else-if="error" class="flex flex-col items-center gap-3 py-16 text-center">
      <p class="text-sm text-red-600">{{ error }}</p>
      <button type="button" class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50" @click="load">
        Coba lagi
      </button>
    </div>

    <div v-else class="flex flex-col gap-6">
      <ProfileSummary :name="siswa.user?.name" :subline="subline">
        <template #badge>
          <span
            class="inline-flex shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border border-slate-200 bg-slate-100 px-2.5 py-[3px] text-xs font-semibold leading-4 text-slate-600"
          >
            <span class="h-1.5 w-1.5 rounded-full bg-slate-500" />
            Rata-rata —
          </span>
        </template>

        <InfoItem icon="briefcase" label="Program Studi" :value="siswa.jurusan?.nama" />
        <InfoItem icon="building" label="Tempat PKL" :value="lokasi?.perusahaan?.nama" />
        <InfoItem icon="user-check" label="Pembimbing Industri" :value="perusahaan?.pembimbing_industri" />
        <InfoItem icon="calendar" label="Periode PKL" :value="rentangPendek" />
      </ProfileSummary>

      <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
        <CardHeader
          title="Riwayat Penilaian"
          :description="rows.length ? `${rows.length} periode penilaian (${rentangPanjang}).` : 'Periode penilaian mengikuti gelombang PKL siswa.'"
        />

        <div class="overflow-x-auto">
          <div class="min-w-[860px]">
            <div class="flex items-center gap-4 bg-slate-100 px-4 py-2.5 sm:px-6">
              <span
                v-for="col in columns"
                :key="col.label"
                :class="[col.width, 'shrink-0 text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500', col.width === 'flex-1' && '!shrink']"
              >
                {{ col.label }}
              </span>
            </div>

            <p v-if="!rows.length" class="px-6 py-12 text-center text-sm text-slate-400">
              Siswa belum memiliki penempatan PKL, sehingga periode penilaian belum dapat ditentukan.
            </p>

            <div v-else class="divide-y divide-slate-100">
              <div v-for="r in rows" :key="r.no" class="flex items-center gap-4 px-4 py-3 sm:px-6">
                <div class="flex w-[170px] shrink-0 flex-col">
                  <span class="text-xs font-semibold leading-[18px] text-slate-900">Bulan {{ r.no }}</span>
                  <span class="text-[11px] leading-[14px] text-slate-500">{{ r.label }}</span>
                </div>
                <span class="min-w-0 flex-1 text-xs leading-[18px] text-slate-500">—</span>
                <span class="w-[72px] shrink-0 text-sm font-bold text-slate-400">—</span>
                <span class="w-[96px] shrink-0 text-sm font-bold text-slate-400">—</span>
                <span class="w-[84px] shrink-0 text-sm font-bold text-slate-400">—</span>
                <div class="w-[130px] shrink-0">
                  <span
                    class="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-slate-200 bg-slate-100 px-2.5 py-[3px] text-xs font-semibold leading-4 text-slate-600"
                  >
                    <span class="h-1.5 w-1.5 rounded-full bg-slate-500" />
                    Belum tersedia
                  </span>
                </div>
                <div class="flex w-[90px] shrink-0 justify-end">
                  <button
                    type="button"
                    disabled
                    :title="NOT_AVAILABLE"
                    class="flex h-9 items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-900 disabled:cursor-not-allowed disabled:opacity-50"
                  >
                    <AppIcon name="eye" class="h-4 w-4" />
                    Detail
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api, { getErrorMessage } from '../../services/api'
import { pickLokasi, parseDate } from '../../utils/siswa'
import PageHeader from '../../components/PageHeader.vue'
import CardHeader from '../../components/CardHeader.vue'
import ProfileSummary from '../../components/ProfileSummary.vue'
import InfoItem from '../../components/InfoItem.vue'
import AppIcon from '../../components/AppIcon.vue'
import PageSkeleton from '../../components/PageSkeleton.vue'

const props = defineProps({
  id: { type: String, required: true },
})

const backTo = '/admin/master-data/siswa'
const NOT_AVAILABLE = 'Belum tersedia: endpoint penilaian belum ada di API.'

const columns = [
  { label: 'Periode', width: 'w-[170px]' },
  { label: 'Dinilai Oleh', width: 'flex-1' },
  { label: 'Sikap', width: 'w-[72px]' },
  { label: 'Kompetensi', width: 'w-[96px]' },
  { label: 'Rata-rata', width: 'w-[84px]' },
  { label: 'Status', width: 'w-[130px]' },
  { label: '', width: 'w-[90px]' },
]

const BULAN_PANJANG = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember']
const BULAN_PENDEK = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des']

const loading = ref(true)
const error = ref('')
const siswa = ref({})
const lokasi = ref(null)
const perusahaan = ref(null)
const gelombang = ref(null)

const subline = computed(() =>
  [`NIS ${siswa.value.nis}`, siswa.value.nisn && `NISN ${siswa.value.nisn}`, siswa.value.kelas].filter(Boolean).join(' · ')
)

const bulanList = computed(() => {
  const a = parseDate(gelombang.value?.praktik_mulai)
  const b = parseDate(gelombang.value?.praktik_selesai)
  if (!a || !b || a > b) return []
  const out = []
  for (const d = new Date(a.getFullYear(), a.getMonth(), 1); d <= b; d.setMonth(d.getMonth() + 1)) {
    out.push({ y: d.getFullYear(), m: d.getMonth() })
  }
  return out
})

const rows = computed(() =>
  bulanList.value.map((x, i) => ({ no: i + 1, label: `${BULAN_PANJANG[x.m]} ${x.y}` }))
)

function rentang(names) {
  const list = bulanList.value
  if (!list.length) return ''
  const f = list[0]
  const t = list[list.length - 1]
  if (f.y === t.y) return f.m === t.m ? `${names[f.m]} ${f.y}` : `${names[f.m]} – ${names[t.m]} ${t.y}`
  return `${names[f.m]} ${f.y} – ${names[t.m]} ${t.y}`
}
const rentangPanjang = computed(() => rentang(BULAN_PANJANG))
const rentangPendek = computed(() => rentang(BULAN_PENDEK))

async function load() {
  loading.value = true
  error.value = ''
  try {
    const [s, lok] = await Promise.all([
      api.get(`/api/siswa/${props.id}`),
      api.get(`/api/siswa/${props.id}/lokasi-pkl`),
    ])
    siswa.value = s.data.data
    lokasi.value = pickLokasi(lok.data.data)

    const gid = lokasi.value?.gelombang?.id ?? siswa.value.gelombang?.id
    const pid = lokasi.value?.perusahaan?.id
    const [p, g] = await Promise.all([
      pid ? api.get(`/api/perusahaan/${pid}`).catch(() => null) : null,
      gid ? api.get(`/api/gelombang/${gid}`).catch(() => null) : null,
    ])
    perusahaan.value = p?.data?.data ?? null
    gelombang.value = g?.data?.data ?? null
  } catch (err) {
    error.value = getErrorMessage(err, 'Gagal memuat data siswa.')
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>
