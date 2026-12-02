<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Siswa Bimbingan', to: backTo }, { label: 'Detail Siswa' }]"
      title="Detail Siswa"
      subtitle="Informasi lengkap dan ringkasan progres PKL siswa."
    >
      <router-link
        :to="backTo"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-4 w-4" />
        Kembali
      </router-link>
      <!-- chat belum ada endpoint -->
      <span
        title="Segera hadir"
        class="flex h-10 cursor-not-allowed items-center gap-2 rounded-xl bg-blue-600 px-4 text-sm font-semibold text-white opacity-50"
      >
        <AppIcon name="message-circle" class="h-4 w-4" />
        Chat Siswa
      </span>
    </PageHeader>

    <PageSkeleton v-if="loading" />
    <div v-else-if="notice" class="flex flex-col items-center gap-3 py-16 text-center">
      <p class="text-sm text-red-600">{{ notice.text }}</p>
      <button
        v-if="notice.retry"
        type="button"
        class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50"
        @click="load"
      >
        Coba lagi
      </button>
      <router-link v-else :to="backTo" class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50">
        Kembali ke Siswa Bimbingan
      </router-link>
    </div>

    <div v-else class="flex flex-col gap-6">
      <ProfileSummary :name="siswa.user?.name" :subline="subline">
        <template #badge>
          <span
            :class="['inline-flex shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4', status.box]"
          >
            <span :class="['h-1.5 w-1.5 rounded-full', status.dot]" />
            {{ lokasi.status === 'active' ? 'PKL Aktif' : status.label }}
          </span>
        </template>

        <InfoItem icon="cap" label="Program Studi" :value="siswa.jurusan?.nama" />
        <InfoItem icon="building" label="Tempat PKL" :value="lokasi.perusahaan?.nama" />
        <InfoItem icon="user" label="Pembimbing Industri" :value="lokasi.pembimbing_industri" />
        <InfoItem icon="calendar" label="Periode PKL" :value="periode" />
      </ProfileSummary>

      <section class="grid grid-cols-1 gap-5 md:grid-cols-2 xl:grid-cols-4">
        <StatCard v-for="s in stats" :key="s.label" v-bind="s" />
      </section>

      <div class="grid grid-cols-1 items-start gap-6 xl:grid-cols-[minmax(0,1fr)_360px]">
        <div class="flex min-w-0 flex-col gap-6">
          <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
            <CardHeader
              title="Presensi Terbaru"
              :description="presensiTerbaru.length ? `${presensiTerbaru.length} hari terakhir.` : 'Presensi harian siswa.'"
              action="Lihat riwayat"
              :to="`/guru/presensi-siswa/siswa/${id}`"
            />

            <div class="hidden items-center gap-4 border-t border-slate-100 bg-slate-100 px-6 py-2.5 sm:flex">
              <span class="flex-1 text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500">Tanggal</span>
              <span class="w-[96px] text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500">Waktu Kirim</span>
              <span class="w-[96px] text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500">Jam Shift</span>
              <span class="w-[90px] text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500">Status</span>
              <span class="w-10"></span>
            </div>

            <SkeletonRows v-if="absLoading" :rows="4" :cols="4" :avatar="false" />
            <p v-else-if="!presensiTerbaru.length" class="border-t border-slate-100 px-6 py-10 text-center text-sm text-slate-400">
              Belum ada data presensi.
            </p>
            <ul v-else>
              <li
                v-for="a in presensiTerbaru"
                :key="a.id"
                class="flex flex-wrap items-center gap-x-4 gap-y-2 border-t border-slate-100 px-4 py-3 sm:flex-nowrap sm:px-6"
              >
                <span class="flex-1 text-xs leading-[18px] text-slate-600">{{ formatDate(a.tanggal, true) }}</span>
                <span class="text-xs leading-[18px] text-slate-600 sm:w-[96px]">{{ jamOnly(a.jam_masuk) }}</span>
                <span class="whitespace-nowrap text-xs leading-[18px] text-slate-600 sm:w-[96px]">{{ jamShift(a) }}</span>
                <div class="sm:w-[90px]">
                  <span :class="['inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4', ABSEN_STATUS[a.status]?.box]">
                    <span :class="['h-1.5 w-1.5 rounded-full', ABSEN_STATUS[a.status]?.dot]" />
                    {{ ABSEN_STATUS[a.status]?.label ?? a.status }}
                  </span>
                </div>
                <router-link
                  :to="`/guru/presensi-siswa/${a.id}`"
                  class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
                  aria-label="Lihat detail presensi"
                  title="Lihat detail presensi"
                >
                  <AppIcon name="eye" class="h-5 w-5" />
                </router-link>
              </li>
            </ul>
          </section>

          <!-- jurnal belum ada endpoint -->
          <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
            <CardHeader title="Jurnal Terbaru" description="Jurnal yang dikirim siswa." />
            <p class="border-t border-slate-100 px-6 py-10 text-center text-sm text-slate-400">Data jurnal belum tersedia.</p>
          </section>
        </div>

        <div class="flex min-w-0 flex-col gap-6">
          <!-- penilaian bulanan belum ada endpoint -->
          <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
            <CardHeader title="Nilai Bulanan" description="Diisi pembimbing industri." />
            <p class="border-t border-slate-100 px-6 py-10 text-center text-sm text-slate-400">Data nilai bulanan belum tersedia.</p>
          </section>

          <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
            <CardHeader title="Data Siswa" description="Kontak dan data pribadi siswa." />
            <div class="flex flex-col gap-4 px-4 pb-5 sm:px-6">
              <InfoItem icon="smartphone" label="Telepon Siswa" :value="siswa.telp" />
              <InfoItem icon="mail" label="Email" :value="siswa.user?.email" />
              <InfoItem icon="user" label="Jenis Kelamin" :value="jenisKelamin" />
              <InfoItem icon="calendar" label="Tempat, Tanggal Lahir" :value="ttl" />
              <InfoItem icon="home" label="Alamat" :value="siswa.alamat" />
            </div>
          </section>

          <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
            <CardHeader title="Orang Tua / Wali" description="Kontak orang tua atau wali siswa." />
            <div class="flex flex-col gap-4 px-4 pb-5 sm:px-6">
              <InfoItem icon="user" label="Nama & Nomor HP" :value="ortu" />
              <InfoItem icon="home" label="Alamat" :value="siswa.alamat_ortu" />
            </div>
          </section>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api, { getErrorMessage } from '../../services/api'
import { useAuthStore } from '../../stores/auth'
import { fetchAllPages, hitungKehadiran, formatDate, jamOnly, ABSEN_STATUS } from '../../utils/siswa'
import { BIMBINGAN_STATUS } from '../../utils/lokasi'
import PageHeader from '../../components/PageHeader.vue'
import ProfileSummary from '../../components/ProfileSummary.vue'
import CardHeader from '../../components/CardHeader.vue'
import StatCard from '../../components/StatCard.vue'
import InfoItem from '../../components/InfoItem.vue'
import AppIcon from '../../components/AppIcon.vue'
import PageSkeleton from '../../components/PageSkeleton.vue'
import SkeletonRows from '../../components/SkeletonRows.vue'

const props = defineProps({
  id: { type: String, required: true },
})

const auth = useAuthStore()
const backTo = '/guru/siswa-bimbingan'

// 1 penempatan siswa ini milik guru yang login: active > pending > completed, cancelled dilewati
const URUTAN = { active: 3, pending: 2, completed: 1 }

const loading = ref(true)
const notice = ref(null) // { text, retry }
const siswa = ref({})
const lokasi = ref({})
const gelombang = ref(null)
const absensi = ref([])
const absLoading = ref(true)

const status = computed(() => BIMBINGAN_STATUS[lokasi.value.status] ?? BIMBINGAN_STATUS.pending)
const subline = computed(() =>
  [`NIS ${siswa.value.nis}`, siswa.value.nisn ? `NISN ${siswa.value.nisn}` : null, siswa.value.kelas].filter(Boolean).join(' · ')
)
const periode = computed(() =>
  gelombang.value ? `${formatDate(gelombang.value.praktik_mulai)} – ${formatDate(gelombang.value.praktik_selesai)}` : ''
)
const jenisKelamin = computed(() => ({ L: 'Laki-laki', P: 'Perempuan' })[siswa.value.jenis_kelamin] ?? '')
const ttl = computed(() => {
  const tgl = siswa.value.tanggal_lahir ? formatDate(siswa.value.tanggal_lahir) : ''
  return [siswa.value.tempat_lahir, tgl].filter(Boolean).join(', ')
})
const ortu = computed(() => [siswa.value.nama_ortu, siswa.value.telp_ortu].filter(Boolean).join(' · '))

// BE ngurutin presensi dari yang terbaru
const presensiTerbaru = computed(() => absensi.value.slice(0, 4))

function jamShift(a) {
  return a.jam_shift_mulai && a.jam_shift_selesai ? `${jamOnly(a.jam_shift_mulai)}–${jamOnly(a.jam_shift_selesai)}` : '—'
}

const stats = computed(() => {
  const k = hitungKehadiran(absensi.value)
  return [
    {
      label: 'Kehadiran',
      icon: 'calendar-check',
      tone: 'green',
      value: k.persen != null ? `${k.persen}%` : null,
      hint: absLoading.value ? 'memuat…' : `${k.hadir} hadir · ${k.izin} izin · ${k.sakit} sakit`,
      emptyHint: absLoading.value ? 'memuat…' : 'Belum ada presensi',
    },
    // jurnal, penilaian bulanan, dan nilai akhir belum ada endpoint
    { label: 'Jurnal Terkirim', icon: 'file', tone: 'blue', value: null, emptyHint: 'Belum tersedia' },
    { label: 'Rata-rata Nilai Bulanan', icon: 'chart', tone: 'blue', value: null, emptyHint: 'Belum tersedia' },
    { label: 'Nilai Akhir', icon: 'award', tone: 'amber', value: null, emptyHint: 'Belum tersedia' },
  ]
})

// username guru = NIP, dicocokin ke guru.nip di penempatan PKL
async function load() {
  loading.value = true
  notice.value = null
  absensi.value = []
  absLoading.value = true

  try {
    const nip = auth.user?.username
    if (!nip) {
      notice.value = { text: 'Data akun guru tidak ditemukan.' }
      return
    }

    const [s, lok] = await Promise.all([
      api.get(`/api/siswa/${props.id}`),
      api.get(`/api/siswa/${props.id}/lokasi-pkl`),
    ])

    const milikGuru = (lok.data.data ?? [])
      .filter((l) => l.guru?.nip === nip && URUTAN[l.status])
      .sort((a, b) => URUTAN[b.status] - URUTAN[a.status] || b.id - a.id)[0]
    if (!milikGuru) {
      notice.value = { text: 'Siswa ini bukan siswa bimbingan Anda.' }
      return
    }

    siswa.value = s.data.data
    lokasi.value = milikGuru

    // presensi dimuat di belakang layar, tidak menahan halaman
    fetchAllPages('/api/absensi', { siswa_id: props.id })
      .then((rows) => {
        absensi.value = rows
      })
      .catch(() => {
        absensi.value = []
      })
      .finally(() => {
        absLoading.value = false
      })

    const gid = milikGuru.gelombang?.id
    if (gid) {
      const g = await api.get(`/api/gelombang/${gid}`).catch(() => null)
      gelombang.value = g?.data?.data ?? null
    }
  } catch (err) {
    notice.value =
      err.response?.status === 404
        ? { text: 'Data siswa tidak ditemukan.' }
        : { text: getErrorMessage(err, 'Gagal memuat detail siswa.'), retry: true }
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>
