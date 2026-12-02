<template>
  <div>
    <div class="px-4 pb-1 pt-5 sm:px-6 sm:pt-5">
      <h2 class="text-base font-semibold leading-6 tracking-[-0.02em] text-slate-900">{{ title }}</h2>
      <p class="mt-0.5 text-xs leading-[18px] text-slate-500">{{ subtitle }}</p>
    </div>

    <p v-if="resource.error" class="mx-4 mt-3 rounded-lg bg-red-50 p-3 text-xs text-red-600 sm:mx-6">
      {{ resource.error }}
    </p>

    <AdminTable
      v-model:page="page"
      v-model:search="search"
      :columns="columns"
      :rows="sourceRows"
      :loading="resource.loading"
      :entity="entity"
      searchable
      apply-button
      :search-placeholder="`Cari ${entity}...`"
      :search-keys="searchKeys"
      :filters="filters"
      :filter-state="filterState"
      :actions-width="detailable ? 'w-[172px]' : 'w-[140px]'"
    >
      <template v-for="name in cellSlots" :key="name" #[name]="slotProps">
        <slot :name="name" v-bind="slotProps" />
      </template>

      <template #actions="{ row }">
        <button
          v-if="detailable"
          type="button"
          class="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
          :aria-label="`Lihat ${entity}`"
          @click="router.push(`${basePath}/${row.id}`)"
        >
          <AppIcon name="eye" class="h-5 w-5" />
        </button>
        <button
          type="button"
          class="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
          :aria-label="`Edit ${entity}`"
          @click="router.push(`${basePath}/${row.id}/edit`)"
        >
          <AppIcon name="pencil" class="h-5 w-5" />
        </button>
        <button
          type="button"
          class="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-red-600 hover:bg-red-50"
          :aria-label="`Hapus ${entity}`"
          @click="rowToDelete = row"
        >
          <AppIcon name="trash" class="h-5 w-5" />
        </button>
      </template>
    </AdminTable>

    <ConfirmDialog
      :show="!!rowToDelete"
      :title="deleteTitle || `Hapus ${entity}?`"
      :message="deleteMessage"
      :loading="deleting"
      :done="deleteDone"
      @cancel="rowToDelete = null"
      @close="closeDelete"
      @confirm="confirmDelete"
    />
  </div>
</template>

<script setup>
import { ref, computed, reactive, useSlots } from 'vue'
import { useRouter } from 'vue-router'
import AppIcon from './AppIcon.vue'
import AdminTable from './AdminTable.vue'
import ConfirmDialog from './ConfirmDialog.vue'
import { useListState } from '../composables/useListState'

const props = defineProps({
  title: { type: String, required: true },
  subtitle: { type: String, default: '' },
  entity: { type: String, required: true },
  columns: { type: Array, required: true },
  resource: { type: Object, required: true },
  rows: { type: Array, default: null },
  basePath: { type: String, required: true },
  deleteMessage: { type: String, default: 'Data yang dihapus tidak bisa dikembalikan.' },
  deleteTitle: { type: String, default: '' },
  detailable: { type: Boolean, default: false },
  filters: { type: Array, default: () => [] },
  searchKeys: { type: Array, default: null },
})

const router = useRouter()
const slots = useSlots()
const search = ref('')
const page = ref(1)
const filterState = reactive({})

const sourceRows = computed(() => props.rows ?? props.resource.rows)
const cellSlots = computed(() => Object.keys(slots).filter((n) => n.startsWith('cell-')))

useListState(`master-${props.basePath}`, [`${props.basePath}/`], {
  snapshot: () => ({ page: page.value, search: search.value, filters: { ...filterState } }),
  restore: (s) => {
    page.value = s.page
    search.value = s.search
    Object.assign(filterState, s.filters ?? {})
  },
})

const rowToDelete = ref(null)
const deleting = ref(false)
const deleteDone = ref(false)

async function confirmDelete() {
  deleting.value = true
  const ok = await props.resource.remove(rowToDelete.value, { silent: true })
  deleting.value = false
  if (ok) deleteDone.value = true
  else rowToDelete.value = null
}

function closeDelete() {
  rowToDelete.value = null
  deleteDone.value = false
}
</script>
