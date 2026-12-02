<template>
  <section class="relative overflow-hidden rounded-2xl border border-slate-100 bg-white">
    <div class="absolute inset-x-0 top-0 h-14 overflow-hidden bg-blue-600" aria-hidden="true">
      <span class="absolute -top-[90px] right-6 h-[180px] w-[180px] rounded-full bg-blue-700/40"></span>
      <span class="absolute -right-[26px] top-2.5 h-[120px] w-[120px] rounded-full bg-blue-500/30"></span>
    </div>

    <div class="relative flex flex-col items-start gap-3 px-4 pb-5 pt-7 sm:flex-row sm:items-end sm:gap-6 sm:px-6">
      <span class="shrink-0 rounded-full bg-white p-1">
        <span class="flex h-[72px] w-[72px] items-center justify-center rounded-full bg-blue-100 text-blue-600">
          <AppIcon name="user" class="h-9 w-9" />
        </span>
      </span>

      <div class="flex min-w-0 flex-1 flex-col gap-1 self-stretch sm:self-auto">
        <template v-if="name">
          <h2 class="truncate text-lg font-semibold leading-[26px] text-slate-900">{{ name }}</h2>
          <p class="truncate text-xs leading-[18px] text-slate-500">{{ subline }}</p>
        </template>
        <template v-else>
          <span class="my-[7px] block h-3.5 w-44 max-w-full animate-pulse rounded bg-slate-200" role="status" aria-label="Memuat"></span>
          <span class="block h-3 w-64 max-w-full animate-pulse rounded bg-slate-200" aria-hidden="true"></span>
        </template>
      </div>

      <slot name="badge" />
    </div>

    <div
      v-if="$slots.default"
      class="grid grid-cols-1 gap-5 border-t border-slate-100 px-4 py-5 sm:px-6 md:grid-cols-2 xl:grid-cols-4"
    >
      <slot />
    </div>
  </section>
</template>

<script setup>
import AppIcon from './AppIcon.vue'

defineProps({
  name: { type: String, default: '' },
  subline: { type: String, default: '' },
})
</script>
