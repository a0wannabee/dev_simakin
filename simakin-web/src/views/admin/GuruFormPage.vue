<template>
  <div class="p-4 sm:p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Guru Pembimbing', to: backTo }, { label: pageTitle }]"
      :title="pageTitle"
      :subtitle="isEdit ? 'Ubah identitas guru dan alokasi siswa bimbingan.' : 'Lengkapi identitas guru dan alokasikan siswa bimbingan.'"
    >
      <router-link
        :to="backTo"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-4 w-4" />
        Kembali
      </router-link>
    </PageHeader>

    <PageSkeleton v-if="loadingData" />
    <div v-else-if="loadError" class="flex flex-col items-center gap-3 py-16 text-center">
      <p class="text-sm text-red-600">{{ loadError }}</p>
      <router-link :to="backTo" class="rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold hover:bg-slate-50">
        Kembali ke daftar
      </router-link>
    </div>

    <form v-else class="grid grid-cols-1 items-start gap-6 xl:grid-cols-[minmax(0,1fr)_400px]" novalidate @submit.prevent="submit">
      <div class="flex flex-col gap-6">
        <FormCard title="Identitas Guru" description="Pastikan data sesuai dokumen kepegawaian.">
          <div class="grid grid-cols-1 gap-5 md:grid-cols-2">
            <FormField id="name" v-model="form.name" label="Nama Lengkap (beserta gelar)" placeholder="Masukkan nama lengkap" :error="err('name')" />
            <FormField id="nip" v-model="form.nip" label="NIP" placeholder="Masukkan NIP" :error="local.nip || fieldErrors.nip || fieldErrors.username || fieldErrors.password || ''" />
            <FormField
              id="email"
              v-model="form.email"
              type="email"
              inputmode="email"
              label="Email"
              placeholder="Contoh: nama@sekolah.sch.id (opsional)"
              :maxlength="255"
              :error="err('email')"
            />
            <FormField
              id="telp"
              v-model="form.telp"
              type="tel"
              inputmode="tel"
              label="Nomor Telepon"
              placeholder="Contoh: 081234567890"
              :maxlength="20"
              :error="err('telp')"
            />
            <FormField
              id="jurusan"
              v-model="form.jurusan_id"
              label="Program Studi"
              placeholder="Pilih program studi"
              :options="jurusanOptions"
              :hint="isEdit ? '' : 'Opsional.'"
              :error="err('jurusan_id')"
            />
            <FormField
              id="kuota_bimbingan"
              v-model="form.kuota_bimbingan"
              type="number"
              inputmode="numeric"
              :min="0"
              label="Kuota Bimbingan"
              placeholder="Jumlah maksimal siswa bimbingan"
              suffix="siswa"
              hint="Batas maksimal siswa."
              :error="err('kuota_bimbingan')"
            />
            <FormField
              id="alamat"
              v-model="form.alamat"
              class="md:col-span-2"
              textarea
              :rows="5"
              label="Alamat"
              placeholder="Alamat lengkap (opsional)"
              :error="err('alamat')"
            />
          </div>

          <template #footer>
            <router-link :to="backTo" class="px-3 text-sm font-semibold text-blue-600">Batal</router-link>
            <button
              type="submit"
              :disabled="saving"
              class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-5 text-sm font-semibold text-white hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
            >
              <AppIcon name="save" class="h-4 w-4" />
              {{ saving ? 'Menyimpan…' : 'Simpan Data Guru' }}
            </button>
          </template>
        </FormCard>

      </div>

      <FormCard title="Alokasi Siswa" :description="alokasiDeskripsi">
        <template #action>
          <router-link v-if="isEdit" to="/admin/lokasi-penempatan" class="text-xs font-semibold text-blue-600 hover:underline">Tambah</router-link>
          <button
            v-else
            type="button"
            disabled
            title="Simpan data guru dulu sebelum mengalokasikan siswa"
            class="cursor-not-allowed text-xs font-semibold text-slate-400"
          >
            Tambah
          </button>
        </template>

        <p v-if="!isEdit" class="text-sm leading-[22px] text-slate-500">
          Belum ada siswa dialokasikan. Simpan data guru terlebih dahulu untuk memilih siswa bimbingan.
        </p>
        <p v-else-if="!alokasi.length" class="py-6 text-center text-sm text-slate-400">Belum ada siswa yang dialokasikan.</p>
        <ul v-else class="flex flex-col gap-4">
          <li v-for="l in alokasi" :key="l.id" class="flex items-center gap-3">
            <span class="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-blue-100 text-blue-600">
              <AppIcon name="user" class="h-5 w-5" />
            </span>
            <div class="flex min-w-0 flex-1 flex-col">
              <span class="truncate text-xs font-semibold text-slate-900">{{ l.siswa?.nama }}</span>
              <span class="truncate text-[11px] text-slate-500">{{ sublineAlokasi(l) }}</span>
            </div>
            <button
              type="button"
              class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-red-50 hover:text-red-600"
              aria-label="Lepas dari guru ini"
              title="Lepas dari guru ini"
              @click="toLepas = l"
            >
              <AppIcon name="x" class="h-5 w-5" />
            </button>
          </li>
        </ul>
      </FormCard>
    </form>

    <ConfirmDialog
      :show="!!toLepas"
      title="Lepas siswa dari guru ini?"
      :message="`${toLepas?.siswa?.nama ?? 'Siswa'} tidak lagi dibimbing guru ini. Penempatan PKL-nya tetap ada dan guru bisa diatur ulang di menu Lokasi & Penempatan.`"
      :loading="lepasing"
      @cancel="toLepas = null"
      @confirm="confirmLepas"
    />
  </div>
</template>

<script setup>
import { reactive, ref, computed, watch, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import api, { getErrorMessage } from '../../services/api'
import { fetchAllPages } from '../../utils/siswa'
import { useMasterResource } from '../../composables/useMasterResource'
import { useUnsavedGuard } from '../../composables/useUnsavedGuard'
import PageHeader from '../../components/PageHeader.vue'
import FormCard from '../../components/FormCard.vue'
import FormField from '../../components/FormField.vue'
import AppIcon from '../../components/AppIcon.vue'
import PageSkeleton from '../../components/PageSkeleton.vue'
import ConfirmDialog from '../../components/ConfirmDialog.vue'
import { useToastStore } from '../../stores/toast'

const props = defineProps({ id: { type: String, default: null } })

const router = useRouter()
const toast = useToastStore()
const isEdit = !!props.id
const pageTitle = isEdit ? 'Edit Guru' : 'Tambah Guru'
const backTo = '/admin/master-data/guru'

const form = reactive({
  name: '',
  nip: '',
  email: '',
  telp: '',
  jurusan_id: 'none',
  kuota_bimbingan: '',
  alamat: '',
  is_active: true,
})
const jurusanOptions = ref([{ value: 'none', label: 'Belum ditentukan' }])
const alokasi = ref([])
const kelasById = ref(new Map())
const toLepas = ref(null)
const lepasing = ref(false)
const loadingData = ref(isEdit)
const loadError = ref('')

const { saving, fieldErrors, save } = useMasterResource('/api/guru', { name: 'Guru', reload: false })
const { markClean } = useUnsavedGuard(() => ({ ...form }), { save: persist })

const local = reactive({})
const err = (key) => local[key] || fieldErrors.value[key] || ''
watch(() => form.name, () => delete local.name)
watch(() => form.nip, () => delete local.nip)
watch(() => form.email, () => delete local.email)

const alokasiDeskripsi = computed(() => {
  if (!isEdit) return 'Diatur setelah guru disimpan.'
  const n = alokasi.value.length
  return form.kuota_bimbingan !== '' ? `${n} dari ${form.kuota_bimbingan} kuota terisi.` : `${n} siswa aktif dibimbing.`
})

const sublineAlokasi = (l) =>
  [kelasById.value.get(l.siswa?.id), l.perusahaan?.nama].filter(Boolean).join(' · ') || '—'

async function loadGuru() {
  try {
    const [g, l, s] = await Promise.all([
      api.get(`/api/guru/${props.id}`),
      fetchAllPages('/api/lokasi-pkl', { guru_id: props.id }),
      fetchAllPages('/api/siswa').catch(() => []),
    ])
    kelasById.value = new Map(s.filter((x) => x.kelas).map((x) => [x.id, x.kelas]))
    form.name = g.data.data.user?.name ?? ''
    form.nip = g.data.data.nip ?? ''
    form.email = g.data.data.user?.email ?? ''
    form.telp = g.data.data.telp ?? ''
    form.jurusan_id = g.data.data.jurusan_id ? String(g.data.data.jurusan_id) : 'none'
    form.kuota_bimbingan = g.data.data.kuota_bimbingan != null ? String(g.data.data.kuota_bimbingan) : ''
    form.alamat = g.data.data.alamat ?? ''
    form.is_active = g.data.data.is_active == null ? true : !!g.data.data.is_active
    alokasi.value = l.filter((x) => x.status === 'active')
    markClean()
  } catch (e) {
    loadError.value = getErrorMessage(e, 'Gagal memuat data guru.')
  } finally {
    loadingData.value = false
  }
}

function validate() {
  Object.keys(local).forEach((k) => delete local[k])
  const nip = form.nip.trim()

  if (!form.name.trim()) local.name = 'Kolom ini wajib diisi'
  if (!nip) local.nip = 'Kolom ini wajib diisi'
  if (form.email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email.trim())) {
    local.email = 'Format email tidak valid.'
  }
  if (form.kuota_bimbingan !== '' && !/^\d+$/.test(String(form.kuota_bimbingan))) {
    local.kuota_bimbingan = 'Kuota harus berupa bilangan bulat 0 atau lebih.'
  }

  if (!isEdit && nip && nip.length < 8) {
    local.nip = 'NIP minimal 8 karakter karena dipakai sebagai kata sandi awal.'
  }

  return Object.keys(local).length === 0
}

async function persist() {
  if (saving.value || !validate()) return false

  const nip = form.nip.trim()
  const values = {
    name: form.name.trim(),
    nip,
    username: nip,
    email: form.email.trim() || null,
    telp: form.telp.trim() || null,
    jurusan_id: form.jurusan_id === 'none' ? null : Number(form.jurusan_id),
    kuota_bimbingan: form.kuota_bimbingan === '' ? null : Number(form.kuota_bimbingan),
    alamat: form.alamat.trim() || null,
    is_active: form.is_active,
  }

  if (!isEdit) {
    values.password = nip
    values.password_confirmation = nip
  }

  return save({ mode: isEdit ? 'edit' : 'create', row: { id: props.id }, values })
}

async function submit() {
  if (!(await persist())) return
  markClean()
  router.push(backTo)
}

async function confirmLepas() {
  const target = toLepas.value
  if (!target || lepasing.value) return
  lepasing.value = true
  try {
    await api.put(`/api/lokasi-pkl/${target.id}`, { guru_id: null })
    toast.show(`${target.siswa?.nama ?? 'Siswa'} tidak lagi dibimbing guru ini.`)
    alokasi.value = alokasi.value.filter((x) => x.id !== target.id)
  } catch (err) {
    const status = err.response?.status
    if (status && status < 500 && ![401, 403, 419, 429].includes(status)) {
      toast.show(getErrorMessage(err), 'error')
    }
  } finally {
    lepasing.value = false
    toLepas.value = null
  }
}

async function loadJurusan() {
  try {
    const list = await fetchAllPages('/api/jurusan')
    jurusanOptions.value = [
      { value: 'none', label: 'Belum ditentukan' },
      ...list.map((j) => ({ value: String(j.id), label: j.kode ? `${j.nama} (${j.kode})` : j.nama })),
    ]
  } catch {
  }
}

onMounted(() => {
  loadJurusan()
  if (isEdit) loadGuru()
  else markClean()
})
</script>