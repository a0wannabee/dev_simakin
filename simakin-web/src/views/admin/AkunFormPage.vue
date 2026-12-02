<template>
  <div class="p-8">
    <PageHeader
      :breadcrumb="[{ label: 'Akun & Peran', to: backTo }, { label: pageTitle }]"
      :title="pageTitle"
      :subtitle="
        isEdit
          ? 'Ubah identitas, peran, hak akses, atau kata sandi pengguna.'
          : 'Atur identitas, peran, dan hak akses pengguna.'
      "
    >
      <router-link
        :to="backTo"
        class="flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50"
      >
        <AppIcon name="arrow-left" class="h-4 w-4" />
        Kembali
      </router-link>
    </PageHeader>

    <form class="flex flex-col gap-6" novalidate @submit.prevent="submit">
      <FormCard title="Informasi Akun" description="Data identitas pengguna.">
        <div class="flex flex-col gap-5">
          <InfoAlert
            title="Akun dibuat otomatis"
            text="Username dan password awal memakai NIP untuk guru, atau NIS untuk siswa."
          />
          <div class="grid grid-cols-1 gap-5 md:grid-cols-2">
            <FormField
              id="nama"
              v-model="form.nama"
              label="Nama Lengkap"
              placeholder="Masukkan nama lengkap"
              :error="errors.nama"
            />
            <FormField
              id="nip"
              v-model="form.nip"
              label="NIP / NIS"
              placeholder="Masukkan NIP / NIS"
              :hint="nipHint"
              :error="errors.nip"
              :locked="nipLocked"
              :locked-hint="nipLockedHint"
            />
            <FormField
              id="email"
              v-model="form.email"
              type="email"
              label="Email"
              placeholder="Masukkan email"
              :hint="emailHint"
              :error="errors.email"
              :locked="emailDisabled"
              :locked-hint="emailHint"
            />
            <FormField
              id="telp"
              v-model="form.telp"
              type="tel"
              inputmode="tel"
              label="Nomor Telepon"
              placeholder="Masukkan nomor telepon"
              :maxlength="20"
              :hint="telpHint"
              :error="errors.telp"
              :locked="telpDisabled"
              :locked-hint="telpHint"
            />
          </div>
          <RadioCardGroup
            id="role"
            v-model="form.role"
            label="Peran Pengguna"
            :options="roleOptions"
            :error="errors.role"
            :locked="isEdit"
            locked-hint="Peran tidak dapat diubah setelah akun dibuat."
          />
        </div>
        <template #footer>
          <router-link :to="backTo" class="px-3 text-sm font-semibold text-blue-600">Batal</router-link>
          <button
            type="submit"
            :disabled="saving || loading"
            class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-5 text-sm font-semibold text-white hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
          >
            <AppIcon name="save" class="h-4 w-4" />
            {{ saving ? 'Menyimpan...' : 'Simpan Akun' }}
          </button>
        </template>
      </FormCard>

      <FormCard
        v-if="isEdit"
        title="Ubah Kata Sandi"
        description="Isi hanya jika ingin mengganti kata sandi pengguna."
      >
        <div class="flex flex-col gap-5">
          <InfoAlert
            title="Kosongkan jika tidak ingin mengubah"
            text="Pengguna bisa login dengan kata sandi baru segera setelah disimpan."
          />
          <div class="grid grid-cols-1 gap-5 md:grid-cols-2">
            <FormField
              id="password"
              v-model="form.password"
              type="password"
              label="Kata Sandi Baru"
              placeholder="Minimal 8 karakter"
              :error="pwErrors.password"
            />
            <FormField
              id="password_confirmation"
              v-model="form.passwordConfirmation"
              type="password"
              label="Konfirmasi Kata Sandi Baru"
              placeholder="Ulangi kata sandi baru"
              hint="Harus sama dengan kata sandi baru."
              :error="pwErrors.confirmation"
            />
          </div>
        </div>
        <template #footer>
            <router-link :to="backTo" class="px-3 text-sm font-semibold text-blue-600">Batal</router-link>
            <button
              type="button"
              :disabled="pwSaving"
              class="flex h-10 items-center gap-2 rounded-xl bg-blue-600 px-5 text-sm font-semibold text-white hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
              @click="submitPassword"
            >
              <AppIcon name="save" class="h-4 w-4" />
              {{ pwSaving ? 'Menyimpan...' : 'Simpan Kata Sandi' }}
            </button>
        </template>
      </FormCard>
    </form>
  </div>
</template>

<script setup>
import { ref, reactive, computed, watch, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import PageHeader from '../../components/PageHeader.vue'
import FormCard from '../../components/FormCard.vue'
import FormField from '../../components/FormField.vue'
import InfoAlert from '../../components/InfoAlert.vue'
import RadioCardGroup from '../../components/RadioCardGroup.vue'
import AppIcon from '../../components/AppIcon.vue'
import api, { getErrorMessage } from '../../services/api'
import { useToastStore } from '../../stores/toast'
import { useMasterResource } from '../../composables/useMasterResource'
import { useUnsavedGuard } from '../../composables/useUnsavedGuard'
import { ROLE_ID_BY_NAME, ROLE_MAP } from '../../constants/roles'

const props = defineProps({
  id: { type: String, default: null },
})

const router = useRouter()
const toast = useToastStore()
const isEdit = !!props.id
const pageTitle = isEdit ? 'Edit Akun' : 'Tambah Akun'
const backTo = '/admin/akun-peran'

const form = reactive({
  nama: '',
  nip: '',
  email: '',
  telp: '',
  role: 'guru',
  password: '',
  passwordConfirmation: '',
})

const roleOptions = computed(() => [
  { value: 'admin', label: 'Administrator' },
  { value: 'guru', label: 'Guru Pembimbing' },
  { value: 'siswa', label: 'Siswa' },
])

const userRes = useMasterResource(isEdit ? '/api/users' : '/api/register', { name: 'Akun', reload: false })
const guruRes = useMasterResource('/api/guru', { name: 'Akun', reload: false })
const siswaRes = useMasterResource('/api/siswa', { name: 'Akun', reload: false })
const { save } = userRes
const telpSaving = ref(false)
const saving = computed(
  () => userRes.saving.value || guruRes.saving.value || siswaRes.saving.value || telpSaving.value
)
const fieldErrors = computed(() => ({
  ...guruRes.fieldErrors.value,
  ...siswaRes.fieldErrors.value,
  ...userRes.fieldErrors.value,
}))

const telpUrl = ref('')
const telpAwal = ref('')
const telpLoaded = ref(false)
const telpFailed = ref(false)

const profilUrl = ref('')
const nipAwal = ref('')
const nipEditable = computed(() => isEdit && !!profilUrl.value)
const nipLocked = computed(() => isEdit && !nipEditable.value)
const nipHint = computed(() =>
  isEdit
    ? 'Mengubah ini ikut mengganti username login. Kata sandi tidak ikut berubah.'
    : 'Otomatis jadi username dan password awal.'
)
const nipLockedHint = computed(() => {
  if (loading.value) return ''
  return form.role === 'admin'
    ? 'Akun admin tidak punya NIP/NIS, username tidak dapat diubah.'
    : 'NIP/NIS belum bisa dimuat.'
})

const emailDisabled = computed(() => !isEdit && form.role === 'admin')
const emailHint = computed(() =>
  emailDisabled.value ? 'Email admin bisa diisi lewat Edit Akun setelah akun dibuat.' : ''
)

const telpEditable = computed(() => ['guru', 'siswa'].includes(form.role) && (!isEdit || telpLoaded.value))
const telpDisabled = computed(() => !telpEditable.value)
const telpHint = computed(() => {
  if (form.role === 'admin') return 'Nomor telepon hanya tersedia untuk guru dan siswa.'
  if (telpFailed.value) return 'Nomor telepon belum bisa dimuat.'
  return ''
})

const loading = ref(false)
const pwSaving = ref(false)
const localErrors = reactive({ nama: '', nip: '', telp: '' })
const pwErrors = reactive({ password: '', confirmation: '' })
const { markClean } = useUnsavedGuard(() => ({ ...form }), { save: persist })

watch(() => form.nama, () => (localErrors.nama = ''))
watch(() => form.nip, () => (localErrors.nip = ''))
watch(() => form.telp, () => (localErrors.telp = ''))
watch(() => form.password, () => (pwErrors.password = ''))
watch(() => form.passwordConfirmation, () => (pwErrors.confirmation = ''))

const errors = computed(() => ({
  nama: localErrors.nama || fieldErrors.value.name || '',
  nip:
    localErrors.nip ||
    fieldErrors.value.nip ||
    fieldErrors.value.nis ||
    fieldErrors.value.username ||
    fieldErrors.value.password ||
    '',
  telp: localErrors.telp || fieldErrors.value.telp || '',
  email: fieldErrors.value.email || '',
  role: fieldErrors.value.role_id || '',
}))

async function loadUser() {
  loading.value = true
  try {
    const { data } = await api.get(`/api/users/${props.id}`)
    const u = data.data ?? data
    form.nama = u.name ?? ''
    form.nip = u.guru?.nip ?? u.siswa?.nis ?? u.username ?? ''
    form.email = u.email ?? ''
    form.role = ROLE_MAP[u.role_id] ?? 'guru'
    nipAwal.value = form.nip
    if (form.role === 'guru' && u.guru?.id) {
      profilUrl.value = `/api/guru/${u.guru.id}`
      await loadTelp(profilUrl.value)
    } else if (form.role === 'siswa' && u.siswa?.id) {
      profilUrl.value = `/api/siswa/${u.siswa.id}`
      await loadTelp(profilUrl.value)
    }
  } catch (err) {
    toast.show(getErrorMessage(err, 'Gagal memuat data akun.'), 'error')
  } finally {
    loading.value = false
    markClean()
  }
}

async function loadTelp(url) {
  try {
    const { data } = await api.get(url, { skipErrorToast: true })
    form.telp = data.data?.telp ?? ''
    telpAwal.value = form.telp
    telpUrl.value = url
    telpLoaded.value = true
  } catch {
    telpFailed.value = true
  }
}

onMounted(() => {
  if (isEdit) loadUser()
  else markClean()
})

const TELP_PATTERN = /^[0-9+\-\s()]+$/ 

function telpError(value) {
  const v = value.trim()
  if (!v) return ''
  if (v.length > 20) return 'Nomor telepon maksimal 20 karakter.'
  return TELP_PATTERN.test(v) ? '' : 'Format nomor telepon tidak valid.'
}

async function persist() {
  if (saving.value || loading.value) return false
  if (isEdit) {
    if (!(await submitEdit())) return false
    return form.password || form.passwordConfirmation ? submitPassword() : true
  }

  localErrors.nama = form.nama.trim() ? '' : 'Kolom ini wajib diisi'
  localErrors.nip = form.nip.trim() ? '' : 'Kolom ini wajib diisi'
  localErrors.telp = ''
  const nip = form.nip.trim()
  if (form.role === 'guru' || form.role === 'siswa') {
    localErrors.telp = telpError(form.telp)
    if (nip && nip.length < 8) {
      localErrors.nip = `${form.role === 'siswa' ? 'NIS' : 'NIP'} minimal 8 karakter agar bisa jadi kata sandi awal.`
    }
  }
  if (localErrors.nama || localErrors.nip || localErrors.telp) return false

  if (form.role === 'guru') {
    const okGuru = await guruRes.save({
      mode: 'create',
      row: null,
      values: {
        name: form.nama.trim(),
        nip,
        username: nip,
        email: form.email.trim() || null,
        telp: form.telp.trim() || null,
        password: nip,
        password_confirmation: nip,
      },
    })
    return okGuru
  }

  if (form.role === 'siswa') {
    const okSiswa = await siswaRes.save({
      mode: 'create',
      row: null,
      values: {
        name: form.nama.trim(),
        nis: nip,
        username: nip,
        email: form.email.trim() || null,
        telp: form.telp.trim() || null,
        password: nip,
        password_confirmation: nip,
      },
    })
    return okSiswa
  }

  const ok = await save({
    mode: 'create',
    row: null,
    values: {
      name: form.nama.trim(),
      username: nip,
      password: nip,
      password_confirmation: nip,
      role_id: ROLE_ID_BY_NAME[form.role],
    },
  })
  return ok
}

async function submit() {
  if (!(await persist())) return
  markClean()
  router.push(backTo)
}

async function submitEdit() {
  localErrors.nama = form.nama.trim() ? '' : 'Kolom ini wajib diisi'
  localErrors.telp = telpEditable.value ? telpError(form.telp) : ''
  localErrors.nip = nipEditable.value && !form.nip.trim() ? 'Kolom ini wajib diisi' : ''
  if (localErrors.nama || localErrors.telp || localErrors.nip) return false

  const ok = await save({
    mode: 'edit',
    row: { id: props.id },
    values: {
      name: form.nama.trim(),
      email: form.email.trim() || null,
    },
  })
  if (!ok) return false

  const telp = form.telp.trim()
  const nip = form.nip.trim()
  const body = {}
  if (telpEditable.value && telp !== telpAwal.value) body.telp = telp || null
  if (nipEditable.value && nip !== nipAwal.value) body[form.role === 'guru' ? 'nip' : 'nis'] = nip
  if (Object.keys(body).length) {
    telpSaving.value = true
    try {
      await api.put(profilUrl.value, body)
    } catch (err) {
      const status = err.response?.status
      if (status === 422) {
        const e = err.response.data?.errors ?? {}
        localErrors.nip = e.nip?.[0] ?? e.nis?.[0] ?? e.username?.[0] ?? ''
        localErrors.telp = e.telp?.[0] ?? ''
        toast.show('Akun tersimpan, tetapi NIP/NIS atau nomor telepon gagal disimpan.', 'error')
      } else if (status && status < 500 && ![401, 403, 419, 429].includes(status)) {
        toast.show(getErrorMessage(err), 'error')
      }
      return false
    } finally {
      telpSaving.value = false
    }
  }
  return true
}

async function submitPassword() {
  if (pwSaving.value) return false

  pwErrors.password = form.password.length >= 8 ? '' : 'Kata sandi minimal 8 karakter.'
  pwErrors.confirmation =
    form.password === form.passwordConfirmation ? '' : 'Konfirmasi kata sandi tidak cocok.'
  if (pwErrors.password || pwErrors.confirmation) return false

  pwSaving.value = true
  try {
    const { data } = await api.put(`/api/users/${props.id}/password`, {
      password: form.password,
      password_confirmation: form.passwordConfirmation,
    })
    toast.show(data.message || 'Kata sandi berhasil direset.')
    form.password = ''
    form.passwordConfirmation = ''
    return true
  } catch (err) {
    const status = err.response?.status
    if (status === 422) {
      const e = err.response.data?.errors ?? {}
      pwErrors.password = e.password?.[0] ?? getErrorMessage(err, 'Data tidak valid.')
    } else if (status && status < 500 && ![401, 403, 419, 429].includes(status)) {
      toast.show(getErrorMessage(err), 'error')
    }
  } finally {
    pwSaving.value = false
  }
  return false
}
</script>