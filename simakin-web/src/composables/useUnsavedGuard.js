import { ref, reactive, shallowRef, computed, watch, onMounted, onBeforeUnmount } from 'vue'
import { onBeforeRouteLeave } from 'vue-router'

export const unsavedDialog = reactive({ show: false, saving: false, choose: () => {} })

const activeDirty = shallowRef(null)
export const unsavedBarVisible = computed(() => !!activeDirty.value?.value)

function ask(save) {
  return new Promise((resolve) => {
    unsavedDialog.saving = false
    unsavedDialog.show = true
    unsavedDialog.choose = async (choice) => {
      if (choice !== 'save') {
        unsavedDialog.show = false
        resolve(choice === 'discard')
        return
      }
      unsavedDialog.saving = true
      let ok = false
      try {
        ok = !!(await save?.())
      } finally {
        unsavedDialog.saving = false
      }
      unsavedDialog.show = false
      resolve(ok ? 'saved' : false)
    }
  })
}

const replacer = (_key, value) =>
  typeof File !== 'undefined' && value instanceof File ? `file:${value.name}:${value.size}:${value.lastModified}` : value

export function useUnsavedGuard(getState, { save } = {}) {
  const dirty = ref(false)
  let baseline = null
  const snap = () => JSON.stringify(getState(), replacer)

  function markClean() {
    baseline = snap()
    dirty.value = false
  }

  watch(snap, (now) => {
    if (baseline !== null) dirty.value = now !== baseline
  })

  const beforeUnload = (e) => {
    if (!dirty.value) return
    e.preventDefault()
    e.returnValue = ''
  }

  onMounted(() => {
    activeDirty.value = dirty
    window.addEventListener('beforeunload', beforeUnload)
  })

  onBeforeUnmount(() => {
    if (activeDirty.value === dirty) activeDirty.value = null
    window.removeEventListener('beforeunload', beforeUnload)
  })

  onBeforeRouteLeave(async () => {
    if (!dirty.value) return true
    const result = await ask(save)
    if (result === 'saved') {
      markClean()
      return true
    }
    return result
  })

  return { dirty, markClean }
}
