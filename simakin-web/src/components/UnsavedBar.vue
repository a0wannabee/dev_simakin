<template>
  <div
    v-if="unsavedBarVisible"
    role="status"
    class="sticky top-[72px] z-10 flex items-center gap-2.5 border-b border-yellow-200 bg-yellow-50 px-4 py-2.5 text-xs font-semibold leading-4 text-yellow-800 sm:px-8 print:hidden"
  >
    <AppIcon name="alert" class="h-4 w-4 shrink-0" />
    Ada perubahan yang belum disimpan
  </div>
</template>

<script setup>
import AppIcon from './AppIcon.vue'
import { unsavedBarVisible } from '../composables/useUnsavedGuard'
</script>
