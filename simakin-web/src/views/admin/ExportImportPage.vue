<template>
  <div class="p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Siswa PKL', to: '/admin/master-data/siswa' }, { label: 'Export / Import' }]"
      title="Export / Import Data"
      subtitle="Unduh data atau import data massal dari file Excel."
    >
      <button
        type="button"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
        @click="router.back()"
      >
        <AppIcon name="arrow-left" class="h-4 w-4" />
        Kembali
      </button>
    </PageHeader>

    <div class="grid grid-cols-1 gap-6 xl:grid-cols-[minmax(0,1fr)_400px]">
      <div class="flex flex-col gap-6">
        <FormCard title="Unduh Template" description="Isi template ini lalu import di bawah.">
          <div class="grid grid-cols-3 gap-2 sm:gap-4">
            <div
              v-for="t in templates"
              :key="t.label"
              class="flex min-w-0 flex-col gap-2 rounded-xl border border-slate-100 bg-slate-100 p-2.5 sm:gap-3 sm:p-4"
            >
              <span :class="['flex h-10 w-10 items-center justify-center rounded-lg', tones[t.tone]]">
                <AppIcon :name="t.icon" class="h-5 w-5" />
              </span>
              <div class="min-w-0 flex-1">
                <p class="break-words text-xs font-semibold leading-4 text-slate-900">Template {{ t.label }}</p>
                <p class="text-[11px] leading-[14px] text-slate-500">.xlsx</p>
              </div>
              <button
                type="button"
                :disabled="!t.type || downloading === t.type"
                :title="t.type ? undefined : 'Template belum tersedia di BE'"
                :class="[
                  'flex items-center justify-center gap-1.5 rounded-lg border border-slate-200 bg-white py-2 text-[11px] font-semibold sm:gap-2 sm:text-xs',
                  t.type ? 'hover:bg-slate-50 disabled:opacity-60' : 'cursor-not-allowed opacity-60',
                ]"
                @click="getTemplate(t.type)"
              >
                <AppIcon name="download" class="h-4 w-4" />
                {{ t.type && downloading === t.type ? 'Mengunduh…' : 'Unduh' }}
              </button>
            </div>
          </div>
        </FormCard>

        <FormCard
          title="Import Data"
          description="Pilih jenis data, lalu pilih file .xlsx yang sudah diisi sesuai template."
        >
          <div class="flex flex-col gap-5">
            <FormField
              id="jenis"
              v-model="jenis"
              label="Jenis Data"
              placeholder="Pilih jenis data yang akan diimport"
              :options="importOptions"
            />
            <FileDropzone :key="dropKey" @change="file = $event" />

            <div v-if="result" class="rounded-xl border border-slate-200 bg-slate-50 p-4 text-xs">
              <p class="font-semibold text-slate-900">{{ result.message }}</p>
              <p class="mt-1 text-slate-600">
                Berhasil: {{ result.success }} data · Gagal: {{ result.failed }} data
              </p>
              <ul v-if="result.errors?.length" class="mt-3 max-h-48 list-disc space-y-1 overflow-y-auto pl-5 text-red-600">
                <li v-for="(e, i) in result.errors" :key="i">Baris {{ e.row }}: {{ e.error }}</li>
              </ul>
            </div>
          </div>

          <template #footer>
            <p class="mr-auto text-[11px] text-slate-500">Format file: .xlsx, baris pertama berisi nama kolom.</p>
            <button
              type="button"
              :disabled="importing"
              class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-5 text-sm font-semibold text-white hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
              @click="startImport"
            >
              <AppIcon name="file" class="h-4 w-4" />
              {{ importing ? 'Mengimport...' : 'Mulai Import' }}
            </button>
          </template>
        </FormCard>
      </div>

      <FormCard title="Export Data" description="Semua data dan laporan yang bisa diexport, dalam format Excel.">
        <div class="flex flex-col gap-3">
          <p class="text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500">Data</p>
          <div
            v-for="e in exportData"
            :key="e.label"
            class="flex items-center gap-3 rounded-xl border border-slate-100 p-3"
          >
            <span :class="['flex h-10 w-10 shrink-0 items-center justify-center rounded-lg', tones[e.tone]]">
              <AppIcon :name="e.icon" class="h-5 w-5" />
            </span>
            <div class="min-w-0 flex-1">
              <p class="text-xs font-semibold leading-4 text-slate-900">{{ e.label }}</p>
              <p v-if="e.hint" class="text-[11px] leading-[14px] text-slate-500">{{ e.hint }}</p>
            </div>
            <button
              type="button"
              :disabled="!e.endpoint || exportingKey === e.endpoint"
              :aria-label="`Unduh ${e.label}`"
              :title="e.endpoint ? `Unduh ${e.label}` : 'Menunggu endpoint BE'"
              :class="[
                'flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200',
                e.endpoint ? 'hover:bg-slate-50 disabled:opacity-60' : 'cursor-not-allowed opacity-60',
              ]"
              @click="getExport(e)"
            >
              <AppIcon name="download" class="h-5 w-5" />
            </button>
          </div>

          <p class="mt-2 text-[10px] font-semibold uppercase leading-4 tracking-[0.6px] text-slate-500">Laporan PKL</p>
          <div
            v-for="e in exportReports"
            :key="e.label"
            class="flex items-center gap-3 rounded-xl border border-slate-100 p-3"
          >
            <span :class="['flex h-10 w-10 shrink-0 items-center justify-center rounded-lg', tones[e.tone]]">
              <AppIcon :name="e.icon" class="h-5 w-5" />
            </span>
            <div class="min-w-0 flex-1">
              <p class="text-xs font-semibold leading-4 text-slate-900">{{ e.label }}</p>
              <p v-if="e.hint" class="text-[11px] leading-[14px] text-slate-500">{{ e.hint }}</p>
            </div>
            <button
              type="button"
              :disabled="!e.endpoint || exportingKey === e.endpoint"
              :aria-label="`Unduh ${e.label}`"
              :title="e.endpoint ? `Unduh ${e.label}` : 'Menunggu endpoint BE'"
              :class="[
                'flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200',
                e.endpoint ? 'hover:bg-slate-50 disabled:opacity-60' : 'cursor-not-allowed opacity-60',
              ]"
              @click="getExport(e)"
            >
              <AppIcon name="download" class="h-5 w-5" />
            </button>
          </div>
        </div>
      </FormCard>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import PageHeader from '../../components/PageHeader.vue'
import FormCard from '../../components/FormCard.vue'
import FormField from '../../components/FormField.vue'
import FileDropzone from '../../components/FileDropzone.vue'
import AppIcon from '../../components/AppIcon.vue'
import { useToastStore } from '../../stores/toast'
import { downloadTemplate, downloadExport, templateErrorMessage, uploadExcel, uploadErrorMessage } from '../../utils/bulk'

const router = useRouter()
const toast = useToastStore()

const jenis = ref('')
const file = ref(null)
const importing = ref(false)
const result = ref(null)
const dropKey = ref(0)
const downloading = ref('')
const exportingKey = ref('')

const importEndpoints = {
  Siswa: '/api/siswa/bulk-upload',
  Guru: '/api/guru/bulk-upload',
  Perusahaan: '/api/perusahaan/bulk-upload',
  'Program Studi': '/api/jurusan/bulk-upload',
  Kompetensi: '/api/kompetensi/bulk-upload',
  'Gelombang PKL': '/api/gelombang/bulk-upload',
  Akun: '/api/users/bulk-upload',
}
const importOptions = computed(() =>
  Object.keys(importEndpoints).map((label) => ({ value: label, label }))
)

async function startImport() {
  if (importing.value) return
  if (!jenis.value) {
    toast.show('Pilih jenis data terlebih dahulu.', 'error')
    return
  }
  if (!file.value) {
    toast.show('Pilih file .xlsx terlebih dahulu.', 'error')
    return
  }
  importing.value = true
  result.value = null
  try {
    const data = await uploadExcel(importEndpoints[jenis.value], file.value)
    result.value = data
    toast.show(data.message || 'Import selesai.', data.failed > 0 ? 'error' : 'success')
    file.value = null
    dropKey.value++
  } catch (err) {
    const message = uploadErrorMessage(err)
    if (message) toast.show(message, 'error')
  } finally {
    importing.value = false
  }
}

async function getTemplate(type) {
  if (!type || downloading.value) return
  downloading.value = type
  try {
    await downloadTemplate(type)
  } catch (err) {
    toast.show(await templateErrorMessage(err), 'error')
  } finally {
    downloading.value = ''
  }
}

async function getExport(item) {
  if (!item.endpoint || exportingKey.value) return
  exportingKey.value = item.endpoint
  try {
    await downloadExport(item.endpoint, item.file)
  } catch (err) {
    toast.show(await templateErrorMessage(err), 'error')
  } finally {
    exportingKey.value = ''
  }
}

const tones = {
  blue: 'bg-blue-50 text-blue-600',
  green: 'bg-emerald-50 text-emerald-700',
  amber: 'bg-yellow-50 text-yellow-700',
}

const templates = [
  { label: 'Siswa', type: 'siswa', icon: 'users', tone: 'blue' },
  { label: 'Guru', type: 'guru', icon: 'user-check', tone: 'blue' },
  { label: 'Perusahaan', type: 'perusahaan', icon: 'building', tone: 'amber' },
  { label: 'Program Studi', type: 'jurusan', icon: 'cap', tone: 'blue' },
  { label: 'Kompetensi', type: 'kompetensi', icon: 'clipboard-list', tone: 'blue' },
  { label: 'Akun', type: 'akun', icon: 'shield', tone: 'blue' },
  { label: 'Gelombang PKL', type: 'gelombang', icon: 'calendar-check', tone: 'green' },
]

const exportData = [
  { label: 'Data Siswa PKL', icon: 'users', tone: 'blue' },
  { label: 'Data Guru Pembimbing', icon: 'user-check', tone: 'blue' },
  { label: 'Data Perusahaan Mitra', icon: 'building', tone: 'amber' },
  { label: 'Program Studi', icon: 'cap', tone: 'blue', endpoint: '/api/jurusan/export', file: 'jurusan' },
  { label: 'Kompetensi (KI/KD)', icon: 'clipboard-list', tone: 'blue' },
  { label: 'Gelombang PKL', icon: 'calendar-check', tone: 'green', endpoint: '/api/gelombang/export', file: 'gelombang' },
  { label: 'Soft Skill', icon: 'award', tone: 'amber' },
  { label: 'Lokasi & Penempatan', icon: 'pin', tone: 'blue', hint: 'Penempatan siswa per perusahaan' },
]

const exportReports = [
  { label: 'Pengajuan PKL', icon: 'clipboard-list', tone: 'blue', hint: 'Semua status pengajuan' },
  { label: 'Presensi Siswa', icon: 'clipboard-check', tone: 'blue', endpoint: '/api/absensi/export', file: 'presensi-siswa' },
  { label: 'Jurnal Harian', icon: 'file', tone: 'blue' },
  { label: 'Rekap Presensi & Jurnal', icon: 'chart', tone: 'blue' },
]
</script>