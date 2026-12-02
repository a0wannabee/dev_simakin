<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Data Master', to: backTo }, { label: 'Detail Perusahaan' }]"
      title="Detail Perusahaan"
      subtitle="Informasi lengkap perusahaan mitra PKL."
    >
      <router-link
        :to="backTo"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold text-slate-900 hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-5 w-5 text-slate-600" />
        Kembali
      </router-link>
      <router-link
        :to="{ name: 'perusahaan-edit', params: { id } }"
        class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-4 text-sm font-semibold text-white hover:bg-blue-700"
      >
        <AppIcon name="pencil" class="h-5 w-5" />
        Edit Data
      </router-link>
    </PageHeader>

    <PageSkeleton v-if="loading" />
    <p v-else-if="loadError" class="rounded-lg bg-red-50 p-3 text-xs text-red-600">{{ loadError }}</p>

    <div v-else class="flex flex-col gap-6">
      <section class="relative overflow-hidden rounded-2xl border border-slate-100 bg-white">
        <div class="absolute inset-x-0 top-0 h-14 overflow-hidden bg-blue-600">
          <span class="absolute -top-[90px] left-[900px] h-[180px] w-[180px] rounded-full bg-blue-700"></span>
          <span class="absolute left-[1010px] top-2.5 h-[120px] w-[120px] rounded-full bg-blue-700"></span>
        </div>

        <div class="relative flex flex-col items-start gap-3 px-4 pb-5 pt-7 sm:flex-row sm:items-end sm:gap-6 sm:px-6">
          <div class="flex h-20 w-20 shrink-0 items-center justify-center rounded-full bg-white p-1">
            <div class="flex h-full w-full items-center justify-center rounded-full bg-blue-100 text-blue-600">
              <AppIcon name="user" class="h-9 w-9" />
            </div>
          </div>

          <div class="flex min-w-0 flex-1 flex-col gap-1">
            <h2 class="break-words text-lg font-semibold leading-[26px] text-slate-900">{{ data.nama }}</h2>
            <p class="text-xs leading-[18px] text-slate-500">
              {{ [data.bidang_usaha, data.alamat].filter(Boolean).join(' · ') || '—' }}
            </p>
          </div>

          <span
            :class="[
              'inline-flex shrink-0 items-center gap-1.5 rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4',
              data.is_active
                ? 'border-emerald-200 bg-emerald-50 text-emerald-700'
                : 'border-slate-200 bg-slate-100 text-slate-600',
            ]"
          >
            <span class="h-1.5 w-1.5 rounded-full bg-current"></span>
            {{ data.is_active ? 'Mitra Aktif' : 'Nonaktif' }}
          </span>
        </div>

        <div class="grid grid-cols-1 gap-6 border-t border-slate-100 px-4 py-5 sm:grid-cols-2 sm:px-6 lg:grid-cols-4">
          <InfoItem icon="smartphone" label="Nomor Telepon" :value="data.telp" />
          <InfoItem icon="mail" label="Email" :value="data.email" />
          <InfoItem icon="user-check" label="Pembimbing Industri" :value="data.pembimbing_industri" />
          <InfoItem icon="briefcase" label="Kuota Siswa" :value="data.kuota != null ? `${data.kuota} siswa` : ''" />
        </div>
      </section>

      <div class="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard label="Siswa PKL Aktif" icon="users" tone="blue" :value="jumlahAktif" :hint="gelombangAktif" />
        <StatCard label="Total Alumni PKL" icon="cap" tone="blue" :value="jumlahSelesai" hint="semua gelombang" />
        <StatCard label="Rata-rata Kehadiran" icon="calendar-check" tone="green" :value="null" hint="siswa di perusahaan ini" />
        <StatCard label="Kuota" icon="briefcase" tone="amber" :value="kuotaValue" :hint="kuotaHint" />
      </div>

      <div class="grid grid-cols-1 items-start gap-6 xl:grid-cols-[minmax(0,1fr)_400px]">
        <div class="flex flex-col gap-6">
          <FormCard title="Tentang Perusahaan">
            <p v-if="data.deskripsi" class="whitespace-pre-line text-sm leading-5 text-slate-600">
              {{ data.deskripsi }}
            </p>
            <p v-else class="text-sm text-slate-400">Belum ada deskripsi.</p>
          </FormCard>

          <FormCard title="Siswa PKL" description="Siswa yang ditempatkan di perusahaan ini.">
            <div class="-mx-4 -mb-5 overflow-x-auto sm:-mx-6 sm:-mb-6">
              <table class="w-full text-left text-sm">
                <thead class="bg-slate-100">
                  <tr>
                    <th
                      v-for="h in ['Siswa', 'Prodi', 'Pembimbing', 'Status']"
                      :key="h"
                      class="px-6 py-2.5 text-[10px] font-semibold uppercase tracking-[0.6px] text-slate-500"
                    >
                      {{ h }}
                    </th>
                    <th class="w-16 px-6 py-2.5"></th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-if="penempatanError">
                    <td colspan="5" class="px-6 py-10 text-center text-xs text-red-600">
                      {{ penempatanError }}
                    </td>
                  </tr>
                  <tr v-else-if="!penempatanLoaded">
                    <td colspan="5" class="px-6 py-6"><SkeletonRows :rows="3" :cols="3" :avatar="false" :action="false" /></td>
                  </tr>
                  <tr v-else-if="!penempatan.length">
                    <td colspan="5" class="px-6 py-10 text-center text-xs text-slate-400">
                      Belum ada data penempatan siswa.
                    </td>
                  </tr>
                  <tr v-for="row in penempatan" :key="row.id" class="border-t border-slate-100">
                    <td class="px-6 py-3">
                      <div class="flex items-center gap-3">
                        <span class="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-blue-100 text-xs font-semibold text-blue-600">
                          {{ inisial(row.siswa?.nama) }}
                        </span>
                        <div class="min-w-0">
                          <p class="truncate text-xs font-semibold text-slate-900">{{ row.siswa?.nama ?? '—' }}</p>
                          <p class="text-[11px] text-slate-500">NIS {{ row.siswa?.nis ?? '—' }}</p>
                        </div>
                      </div>
                    </td>
                    <td class="px-6 py-3 text-xs text-slate-400">—</td>
                    <td class="px-6 py-3 text-xs text-slate-600">{{ row.guru?.nama ?? '—' }}</td>
                    <td class="px-6 py-3">
                      <span
                        v-if="LOKASI_BADGE[row.status]"
                        :class="['inline-flex items-center gap-1.5 rounded-full border px-2.5 py-[3px] text-xs font-semibold leading-4', LOKASI_BADGE[row.status].box]"
                      >
                        <span :class="['h-1.5 w-1.5 rounded-full', LOKASI_BADGE[row.status].dot]" />
                        {{ LOKASI_BADGE[row.status].label }}
                      </span>
                      <span v-else class="text-xs text-slate-400">—</span>
                    </td>
                    <td class="px-6 py-3">
                      <router-link
                        v-if="row.siswa?.id"
                        :to="{ name: 'siswa-detail', params: { id: row.siswa.id } }"
                        class="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
                        aria-label="Lihat siswa"
                      >
                        <AppIcon name="eye" class="h-5 w-5" />
                      </router-link>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </FormCard>
        </div>

        <div class="flex flex-col gap-6">
          <FormCard title="Lokasi" description="Lokasi perusahaan di peta.">
            <div class="flex flex-col gap-3">
              <div class="relative h-[200px] overflow-hidden rounded-xl border border-slate-100 bg-slate-100">
                <div
                  class="absolute inset-0"
                  style="
                    background-image: linear-gradient(#f1f5f9 1px, transparent 1px),
                      linear-gradient(90deg, #f1f5f9 1px, transparent 1px);
                    background-size: 48px 40px;
                  "
                ></div>
                <span class="absolute -left-6 top-[110px] h-3.5 w-[700px] rotate-[8deg] bg-white"></span>
                <span
                  class="absolute left-1/2 top-1/2 h-[132px] w-[132px] -translate-x-1/2 -translate-y-1/2 rounded-full border border-dashed border-blue-600 bg-blue-600/20"
                ></span>
                <span
                  class="absolute left-1/2 top-1/2 flex h-8 w-8 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full bg-blue-600 text-white"
                >
                  <AppIcon name="building" class="h-4 w-4" />
                </span>
              </div>

              <InfoItem icon="pin" label="Alamat" :value="data.alamat" />
              <InfoItem icon="crosshair" label="Radius Presensi" :value="data.radius_presensi != null ? `${data.radius_presensi} meter` : ''" />

              <a
                v-if="mapsUrl"
                :href="mapsUrl"
                target="_blank"
                rel="noopener"
                class="text-xs font-semibold text-blue-600 hover:underline"
              >
                Buka di Google Maps
              </a>
            </div>
          </FormCard>

          <FormCard title="Bidang Pekerjaan">
            <div v-if="data.bidang_usaha" class="flex flex-wrap gap-2">
              <span class="inline-flex items-center gap-1.5 rounded-full border border-blue-200 bg-blue-50 px-2.5 py-[3px] text-xs font-semibold text-blue-700">
                <span class="h-1.5 w-1.5 rounded-full bg-blue-700"></span>
                {{ data.bidang_usaha }}
              </span>
            </div>
            <p v-else class="text-xs text-slate-400">Belum ada data bidang pekerjaan.</p>
          </FormCard>

          <FormCard title="Program Studi Diterima">
            <div v-if="data.jurusan?.length" class="flex flex-wrap gap-2">
              <span
                v-for="j in data.jurusan"
                :key="j.id"
                class="inline-flex items-center gap-1.5 rounded-full border border-blue-200 bg-blue-50 px-2.5 py-[3px] text-xs font-semibold text-blue-700"
              >
                <span class="h-1.5 w-1.5 rounded-full bg-blue-700"></span>
                {{ j.nama }}
              </span>
            </div>
            <p v-else class="text-xs text-slate-400">Belum ada program studi yang dipilih.</p>
          </FormCard>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, defineComponent, h } from 'vue'
import PageHeader from '../../components/PageHeader.vue'
import AppIcon from '../../components/AppIcon.vue'
import SkeletonRows from '../../components/SkeletonRows.vue'
import PageSkeleton from '../../components/PageSkeleton.vue'
import FormCard from '../../components/FormCard.vue'
import StatCard from '../../components/StatCard.vue'
import api, { getErrorMessage } from '../../services/api'
import { fetchAllPages } from '../../utils/siswa'
import { LOKASI_BADGE, terisiOf } from '../../utils/lokasi'

const props = defineProps({
  id: { type: String, required: true },
})

const backTo = { name: 'data-master', query: { tab: 'perusahaan' } }

const loading = ref(true)
const loadError = ref('')
const data = ref({})

const penempatan = ref([])
const penempatanLoaded = ref(false)
const penempatanError = ref('')

const jumlahAktif = computed(() =>
  penempatanLoaded.value ? penempatan.value.filter((l) => l.status === 'active').length : null
)
const jumlahSelesai = computed(() =>
  penempatanLoaded.value ? penempatan.value.filter((l) => l.status === 'completed').length : null
)

const terisi = computed(() => (penempatanLoaded.value ? terisiOf(penempatan.value) : null))

const kuotaValue = computed(() =>
  terisi.value == null || data.value.kuota == null ? null : `${terisi.value} / ${data.value.kuota}`
)

const kuotaHint = computed(() => {
  if (terisi.value == null || data.value.kuota == null) return ''
  const sisa = data.value.kuota - terisi.value
  return sisa <= 0 ? 'kuota penuh' : `${sisa} slot tersedia`
})

const gelombangAktif = computed(() => {
  const aktif = penempatan.value.find((l) => l.status === 'active' && l.gelombang)
  return aktif ? `${aktif.gelombang.nama.toLowerCase()} · ${aktif.gelombang.tahun_ajaran}` : ''
})

const InfoItem = defineComponent({
  props: { icon: String, label: String, value: { type: [String, Number], default: '' } },
  setup(p) {
    return () =>
      h('div', { class: 'flex items-start gap-3' }, [
        h(
          'span',
          { class: 'flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-slate-100 text-slate-400' },
          [h(AppIcon, { name: p.icon, class: 'h-[18px] w-[18px]' })]
        ),
        h('div', { class: 'min-w-0 flex flex-col gap-0.5' }, [
          h('p', { class: 'text-[10px] font-semibold uppercase leading-4 tracking-[0.06em] text-slate-500' }, p.label),
          h('p', { class: 'break-words text-xs font-semibold leading-[18px] text-slate-900' }, p.value || '—'),
        ]),
      ])
  },
})

const inisial = (nama) =>
  (nama ?? '')
    .split(' ')
    .filter(Boolean)
    .slice(0, 2)
    .map((s) => s[0].toUpperCase())
    .join('') || '?'

const koordinat = computed(() => {
  const { latitude, longitude } = data.value
  if (latitude == null || longitude == null) return ''
  return `${Number(latitude)}, ${Number(longitude)}`
})

const mapsUrl = computed(() =>
  koordinat.value ? `https://www.google.com/maps?q=${encodeURIComponent(koordinat.value)}` : ''
)

onMounted(async () => {
  try {
    const res = await api.get(`/api/perusahaan/${props.id}`)
    data.value = res.data.data
  } catch (err) {
    loadError.value =
      err.response?.status === 404 ? 'Perusahaan tidak ditemukan.' : getErrorMessage(err, 'Gagal memuat data.')
  } finally {
    loading.value = false
  }

  if (loadError.value) return
  try {
    penempatan.value = await fetchAllPages('/api/lokasi-pkl', { perusahaan_id: props.id })
    penempatanLoaded.value = true
  } catch (err) {
    penempatanError.value = getErrorMessage(err, 'Gagal memuat data penempatan siswa.')
  }
})
</script>