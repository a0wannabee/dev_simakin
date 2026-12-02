<template>
  <Teleport to="body">
    <Transition name="modal">
      <div
        v-if="unsavedDialog.show"
        class="fixed inset-0 z-50 flex items-center justify-center bg-scrim p-4"
        @mousedown.self="onBackdrop"
      >
        <div
          ref="panel"
          role="alertdialog"
          aria-modal="true"
          :aria-labelledby="titleId"
          :aria-describedby="descId"
          tabindex="-1"
          class="flex w-full max-w-[560px] flex-col gap-4 rounded-2xl bg-white p-6 shadow-[0_24px_48px_-12px_rgba(15,23,42,0.18)] outline-none"
          @keydown="onKeydown"
        >
          <span class="flex h-12 w-12 shrink-0 items-center justify-center rounded-full bg-yellow-50 text-yellow-700">
            <AppIcon name="alert" class="h-6 w-6" />
          </span>

          <div class="flex flex-col gap-1.5 break-words">
            <h2 :id="titleId" class="text-base font-semibold leading-6 tracking-[-0.02em] text-slate-900">Perubahan belum disimpan</h2>
            <p :id="descId" class="text-sm leading-5 text-slate-600">
              Kalau keluar sekarang, perubahan di halaman ini akan hilang. Simpan dulu supaya tidak ikut hilang.
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              type="button"
              :disabled="unsavedDialog.saving"
              class="flex h-10 items-center rounded-xl bg-red-600 px-4 text-sm font-semibold text-white hover:bg-red-700 disabled:opacity-60"
              @click="unsavedDialog.choose('discard')"
            >
              Buang Perubahan
            </button>

            <span class="min-w-0 flex-1" aria-hidden="true"></span>

            <button
              type="button"
              data-autofocus
              :disabled="unsavedDialog.saving"
              class="flex h-10 items-center rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold text-slate-900 hover:bg-slate-50 disabled:opacity-60"
              @click="unsavedDialog.choose('stay')"
            >
              Tetap di Halaman
            </button>
            <button
              type="button"
              :disabled="unsavedDialog.saving"
              class="flex h-10 items-center rounded-xl bg-blue-600 px-4 text-sm font-semibold text-white hover:bg-blue-700 disabled:opacity-60"
              @click="unsavedDialog.choose('save')"
            >
              {{ unsavedDialog.saving ? 'Menyimpan...' : 'Simpan & Keluar' }}
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<script setup>
import { ref, useId } from 'vue'
import AppIcon from './AppIcon.vue'
import { useDialog } from '../composables/useDialog'
import { unsavedDialog } from '../composables/useUnsavedGuard'

const panel = ref(null)
const titleId = useId()
const descId = useId()

const { onKeydown, onBackdrop } = useDialog(() => unsavedDialog.show, panel, {
  onClose: () => unsavedDialog.choose('stay'),
  persistent: () => unsavedDialog.saving,
  initialFocus: '[data-autofocus]',
})
</script>

<style scoped>
.modal-enter-active,
.modal-leave-active {
  transition: opacity 0.15s;
}
.modal-enter-from,
.modal-leave-to {
  opacity: 0;
}
</style>
