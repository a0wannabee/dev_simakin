<template>
  <router-view />
  <ToastNotification />
  <UnsavedChangesDialog />
</template>

<script setup>
import ToastNotification from './components/ToastNotification.vue'
import UnsavedChangesDialog from './components/UnsavedChangesDialog.vue'
</script>
