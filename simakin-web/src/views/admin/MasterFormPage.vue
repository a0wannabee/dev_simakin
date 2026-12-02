<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Data Master', to: backTo }, { label: crumbTitle }]"
      :title="pageTitle"
      :subtitle="cfg.subtitle"
    >
      <router-link
        :to="backTo"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-5 w-5" />
        Kembali
      </router-link>
    </PageHeader>

    <p v-if="loadError" class="mb-6 rounded-lg bg-red-50 p-3 text-xs text-red-600">{{ loadError }}</p>
    <p v-if="unmappedErrors.length" class="mb-6 rounded-lg bg-red-50 p-3 text-xs text-red-600">
      {{ unmappedErrors.join(' ') }}
    </p>

    <form class="grid grid-cols-1 items-start gap-6 xl:grid-cols-[minmax(0,1fr)_400px]" novalidate @submit.prevent="submit">
      <FormCard :title="cfg.cardTitle" :description="cfg.hint">
        <PageSkeleton v-if="loading" :blocks="2" />

        <div v-else class="flex flex-col gap-5">
          <div v-if="cfg.notice" class="flex items-start gap-3 rounded-xl border border-blue-200 bg-blue-50 p-3">
            <AppIcon name="alert" class="mt-0.5 h-5 w-5 shrink-0 text-blue-600" />
            <div>
              <p class="text-xs font-semibold text-slate-900">{{ cfg.notice.title }}</p>
              <p class="text-xs text-slate-600">{{ cfg.notice.text }}</p>
            </div>
          </div>

          <div
            v-for="(row, i) in cfg.rows"
            :key="i"
            :class="['grid grid-cols-1 gap-5', row.length > 1 ? 'md:grid-cols-2' : '']"
          >
            <FormField
              v-for="f in row"
              :id="f.key"
              :key="f.key"
              v-model="form[f.key]"
              :label="f.label"
              :placeholder="f.placeholder"
              :type="f.type || 'text'"
              :textarea="f.textarea"
              :rows="f.textarea ? 4 : undefined"
              :options="optionsOf(f)"
              :hint="f.hint"
              :error="fieldErrors[f.key]"
            />
          </div>
        </div>

        <template #footer>
          <router-link :to="backTo" class="px-3 text-sm font-semibold text-blue-600">Batal</router-link>
          <button
            type="submit"
            :disabled="saving || loading || !!loadError"
            class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-5 text-sm font-semibold text-white hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
          >
            <AppIcon name="save" class="h-4 w-4" />
            {{ saving ? 'Menyimpan...' : cfg.saveLabel }}
          </button>
        </template>
      </FormCard>

      <FormCard title="Status">
        <SwitchRow v-model="form.is_active" :label="cfg.statusLabel" :hint="cfg.statusHint" />
        <p v-if="fieldErrors.is_active" class="mt-1 text-xs text-red-600">{{ fieldErrors.is_active }}</p>
      </FormCard>
    </form>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import PageHeader from '../../components/PageHeader.vue'
import AppIcon from '../../components/AppIcon.vue'
import FormCard from '../../components/FormCard.vue'
import FormField from '../../components/FormField.vue'
import PageSkeleton from '../../components/PageSkeleton.vue'
import SwitchRow from '../../components/SwitchRow.vue'
import api, { getErrorMessage } from '../../services/api'
import { useMasterResource, fetchAll } from '../../composables/useMasterResource'
import { useUnsavedGuard } from '../../composables/useUnsavedGuard'

const props = defineProps({
  type: { type: String, required: true },
  id: { type: String, default: null },
})

const router = useRouter()

// rows = baris field (2 field = 2 kolom). select: sumber opsi dropdown.
const CONFIG = {
  jurusan: {
    label: 'Program Studi',
    crumb: 'Program Studi',
    cardTitle: 'Form Program Studi',
    saveLabel: 'Simpan Program Studi',
    endpoint: '/api/jurusan',
    subtitle: 'Program studi aktif muncul di data siswa dan penempatan PKL.',
    hint: 'Pastikan kode unik untuk tiap program studi.',
    statusLabel: 'Program studi aktif',
    statusHint: 'Nonaktif jika tidak dipakai lagi.',
    rows: [
      [
        { key: 'kode', label: 'Kode', placeholder: 'Contoh: RPL' },
        { key: 'nama', label: 'Nama Program Studi', placeholder: 'Contoh: Rekayasa Perangkat Lunak' },
      ],
      [{ key: 'bidang_keahlian', label: 'Bidang Keahlian', placeholder: 'Contoh: Teknologi Informasi' }],
    ],
  },
  gelombang: {
    label: 'Gelombang PKL',
    crumb: 'Gelombang',
    cardTitle: 'Form Gelombang PKL',
    saveLabel: 'Simpan Gelombang',
    endpoint: '/api/gelombang',
    subtitle: 'Gelombang aktif menentukan siswa yang bisa presensi dan mengisi jurnal.',
    hint: 'Atur periode PKL untuk satu angkatan.',
    statusLabel: 'Gelombang aktif',
    statusHint: 'Siswa di gelombang ini bisa presensi dan mengisi jurnal.',
    notice: {
      title: 'Hanya satu gelombang aktif',
      text: 'Mengaktifkan gelombang ini menonaktifkan gelombang aktif sebelumnya.',
    },
    rows: [
      [
        { key: 'nama', label: 'Nama Gelombang', placeholder: 'Contoh: Gelombang 1' },
        { key: 'tahun_ajaran', label: 'Tahun Ajaran', placeholder: 'Pilih tahun ajaran', select: 'tahun' },
      ],
      [
        { key: 'praktik_mulai', label: 'Tanggal Mulai', type: 'date' },
        { key: 'praktik_selesai', label: 'Tanggal Selesai', type: 'date' },
      ],
    ],
  },
  sikap: {
    label: 'Indikator Soft Skill',
    crumb: 'Indikator',
    cardTitle: 'Form Indikator Soft Skill',
    saveLabel: 'Simpan Indikator',
    endpoint: '/api/sikap',
    subtitle: 'Indikator dinilai pembimbing industri tiap bulan lewat HP siswa.',
    hint: 'Indikator muncul di form penilaian bulanan.',
    statusLabel: 'Indikator aktif',
    statusHint: 'Tampil di form penilaian bulanan.',
    rows: [
      [{ key: 'nama', label: 'Nama Indikator', placeholder: 'Contoh: Disiplin' }],
      [
        {
          key: 'deskripsi',
          label: 'Detail Indikator',
          placeholder: 'Jelaskan secara singkat',
          textarea: true,
          hint: 'Tampil di bawah nama indikator pada form penilaian di aplikasi siswa.',
        },
      ],
    ],
  },
  kompetensi: {
    label: 'Kompetensi',
    crumb: 'Kompetensi',
    cardTitle: 'Form Kompetensi KI/KD',
    saveLabel: 'Simpan Kompetensi',
    endpoint: '/api/kompetensi',
    subtitle: 'Kompetensi aktif muncul di dropdown jurnal harian siswa.',
    hint: 'Siswa memilih kompetensi ini saat mengisi jurnal.',
    statusLabel: 'Kompetensi aktif',
    statusHint: 'Tampil di dropdown jurnal siswa.',
    rows: [
      [
        { key: 'kode', label: 'Kode', placeholder: 'Contoh: 3.4' },
        { key: 'jurusan_id', label: 'Program Studi', placeholder: 'Pilih program studi', select: 'jurusan' },
      ],
      [{ key: 'nama', label: 'Nama Kompetensi', placeholder: 'Masukkan nama kompetensi', textarea: true }],
    ],
  },
}

const cfg = CONFIG[props.type]
const fields = cfg.rows.flat()
const isEdit = !!props.id
const pageTitle = `${isEdit ? 'Edit' : 'Tambah'} ${cfg.label}`
const crumbTitle = `${isEdit ? 'Edit' : 'Tambah'} ${cfg.crumb}`
const backTo = { name: 'data-master', query: { tab: props.type } }

const form = reactive({ is_active: true })
fields.forEach((f) => (form[f.key] = ''))

const jurusanList = ref([])
const gelombangList = ref([])
const original = {} 
const loading = ref(true)
const loadError = ref('')

const { saving, fieldErrors, save } = useMasterResource(cfg.endpoint, { name: cfg.label, reload: false })
const { markClean } = useUnsavedGuard(() => ({ ...form }), { save: persist })

const unmappedErrors = computed(() =>
  Object.entries(fieldErrors.value)
    .filter(([key]) => !fields.some((f) => f.key === key) && key !== 'is_active')
    .map(([, msg]) => msg)
)

const tahunOptions = computed(() => {
  const set = new Set(gelombangList.value.map((g) => g.tahun_ajaran).filter(Boolean))
  const y = new Date().getFullYear()
  for (let i = -1; i <= 2; i++) set.add(`${y + i}/${y + i + 1}`)
  if (form.tahun_ajaran) set.add(form.tahun_ajaran)
  return [...set].sort().reverse().map((v) => ({ value: v, label: v }))
})

function optionsOf(f) {
  if (f.select === 'jurusan') return jurusanList.value.map((j) => ({ value: j.id, label: j.nama }))
  if (f.select === 'tahun') return tahunOptions.value
  return undefined
}

onMounted(async () => {
  try {
    const tasks = []

    if (props.type === 'kompetensi') {
      tasks.push(fetchAll('/api/jurusan').then((list) => (jurusanList.value = list)))
    }
    if (props.type === 'gelombang') {
      tasks.push(fetchAll('/api/gelombang').then((list) => (gelombangList.value = list)))
    }

    if (isEdit) {
      tasks.push(
        api.get(`${cfg.endpoint}/${props.id}`).then(({ data }) => {
          fields.forEach((f) => (form[f.key] = data.data[f.key] ?? ''))
          form.is_active = data.data.is_active == null ? true : !!data.data.is_active
          original.daftar_mulai = data.data.daftar_mulai
          original.daftar_selesai = data.data.daftar_selesai
        })
      )
    }

    await Promise.all(tasks)
  } catch (err) {
    loadError.value =
      err.response?.status === 404 ? 'Data tidak ditemukan.' : getErrorMessage(err, 'Gagal memuat data.')
  } finally {
    loading.value = false
    markClean()
  }
})

function buildValues() {
  const values = { ...form }
  if (props.type === 'gelombang') {
    values.daftar_mulai = original.daftar_mulai ?? form.praktik_mulai
    values.daftar_selesai = original.daftar_selesai ?? form.praktik_selesai
  }
  return values
}

function persist() {
  return save({
    mode: isEdit ? 'edit' : 'create',
    row: { id: props.id },
    values: buildValues(),
  })
}

async function submit() {
  if (!(await persist())) return
  markClean()
  router.push(backTo)
}
</script>
