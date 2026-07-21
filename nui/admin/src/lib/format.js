export function formatWeight(grams) {
  return `${Math.round((grams || 0) / 1000)}kg`
}

export function formatCountdown(isoString) {
  if (!isoString) return '—'
  const diff = new Date(isoString).getTime() - Date.now()
  if (diff <= 0) return 'Süresi doldu'
  const days = Math.floor(diff / 86400000)
  const hours = Math.floor((diff % 86400000) / 3600000)
  if (days > 0) return `${days} gün ${hours} saat`
  const minutes = Math.floor((diff % 3600000) / 60000)
  return `${hours} saat ${minutes} dk`
}

// tone -> semantic token pair (see index.css): 'danger' | 'success' | 'amber' | 'violet-2'
export function statusMeta(row) {
  if (row.status === 'offline') return { label: 'Offline', tone: 'danger' }
  if (row.status === 'online') return { label: 'Online', tone: 'success' }
  if (row.status === 'auction') return { label: 'Mezatta', tone: 'violet-2' }
  return { label: `$${row.price}`, tone: 'amber' }
}
