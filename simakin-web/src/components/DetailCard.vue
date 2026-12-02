<template>
  <section class="overflow-hidden rounded-2xl border border-slate-100 bg-white">
    <div class="px-4 py-5 sm:px-6">
      <h2 class="text-base font-semibold leading-6 tracking-[-0.02em] text-slate-900">{{ title }}</h2>
      <p v-if="description" class="mt-0.5 text-xs leading-[18px] text-slate-500">{{ description }}</p>
    </div>
    <div class="px-4 pb-5 sm:px-6">
      <slot />
    </div>
  </section>
</template>

<script setup>
defineProps({
  title: { type: String, required: true },
  description: { type: String, default: '' },
})
</script>
