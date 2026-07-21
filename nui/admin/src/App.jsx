import { useEffect, useState, useCallback } from 'react'
import AdminPanel from './components/AdminPanel.jsx'
import LaptopApp from './components/LaptopApp.jsx'
import { fetchNui } from './lib/nui.js'

export default function App() {
  // Dev'de (npm run dev, gerçek NUI yok) önizleme için otomatik açılır.
  // #laptop / #create hash'i ile hangi görünümün önizleneceği seçilebilir (sadece dev).
  const devView = import.meta.env.DEV ? (window.location.hash.replace('#', '') || 'admin') : 'none'
  const [view, setView] = useState(devView === 'laptop' ? 'laptop' : devView === 'admin' || devView === 'create' ? 'admin' : 'none')
  const [laptopUnitId, setLaptopUnitId] = useState(devView === 'laptop' ? 1 : null)

  const closeAdmin = useCallback(() => {
    setView('none')
    fetchNui('admin:close')
  }, [])

  const closeLaptop = useCallback(() => {
    setView('none')
    fetchNui('laptop:close')
  }, [])

  useEffect(() => {
    function onMessage(e) {
      const { action, unitId } = e.data || {}
      if (action === 'openAdmin') setView('admin')
      else if (action === 'closeAdmin') setView('none')
      else if (action === 'openLaptop') { setLaptopUnitId(unitId); setView('laptop') }
      else if (action === 'closeLaptop') setView('none')
    }
    window.addEventListener('message', onMessage)
    return () => window.removeEventListener('message', onMessage)
  }, [])

  useEffect(() => {
    function onKey(e) {
      if (e.key !== 'Escape') return
      if (view === 'admin') closeAdmin()
      else if (view === 'laptop') closeLaptop()
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [view, closeAdmin, closeLaptop])

  if (view === 'admin') return <AdminPanel onClose={closeAdmin} autoOpenCreate={devView === 'create'} />
  if (view === 'laptop') return <LaptopApp unitId={laptopUnitId} onClose={closeLaptop} />
  return null
}
