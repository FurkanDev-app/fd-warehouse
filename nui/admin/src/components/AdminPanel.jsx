import { useEffect, useMemo, useState } from 'react'
import { Warehouse, Plus, X, Search, KeyRound, MapPin, Trash2, PackageSearch } from 'lucide-react'
import { fetchNui } from '../lib/nui.js'
import { formatCountdown, formatWeight, statusMeta } from '../lib/format.js'
import CreateUnitModal from './CreateUnitModal.jsx'
import './AdminPanel.css'

export default function AdminPanel({ onClose, autoOpenCreate = false }) {
  const [rows, setRows] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [showCreate, setShowCreate] = useState(autoOpenCreate)
  const [, forceTick] = useState(0)

  useEffect(() => {
    fetchNui('admin:listUnits').then((r) => { setRows(r || []); setLoading(false) })
  }, [])

  useEffect(() => {
    function onMessage(e) {
      if (e.data?.action === 'unitsUpdated') setRows(e.data.rows || [])
    }
    window.addEventListener('message', onMessage)
    return () => window.removeEventListener('message', onMessage)
  }, [])

  // Rent countdown metinlerini canlı tutmak için periyodik re-render.
  useEffect(() => {
    const t = setInterval(() => forceTick((n) => n + 1), 30000)
    return () => clearInterval(t)
  }, [])

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return rows
    return rows.filter((r) =>
      String(r.id).includes(q) ||
      (r.owner || '').toLowerCase().includes(q) ||
      (r.streetLabel || '').toLowerCase().includes(q)
    )
  }, [rows, search])

  async function handleDelete(id) {
    if (!window.confirm(`#${id} numaralı depoyu silmek istediğine emin misin?`)) return
    const res = await fetchNui('admin:deleteUnit', { id })
    if (res?.ok) setRows((prev) => prev.filter((r) => r.id !== id))
  }

  async function handlePreview(id) {
    await fetchNui('admin:teleportPreview', { id })
  }

  async function handleResetPassword(id) {
    const res = await fetchNui('admin:resetPassword', { id })
    if (res?.ok) window.alert(`Yeni şifre: ${res.code}`)
  }

  function handleCreated() {
    setShowCreate(false)
    fetchNui('admin:listUnits').then((r) => setRows(r || []))
  }

  return (
    <div className="fdwh-overlay">
      <div className="fdwh-panel">
        <header className="fdwh-header">
          <div className="fdwh-heading">
            <span className="fdwh-heading-icon"><Warehouse size={17} strokeWidth={2} /></span>
            <h1>Manage Storage Units</h1>
          </div>
          <div className="fdwh-header-actions">
            <button className="fdwh-btn-primary" onClick={() => setShowCreate(true)}>
              <Plus size={16} strokeWidth={2.25} />
              <span>New Unit</span>
            </button>
            <button className="fdwh-icon-ghost fdwh-icon-ghost-close" onClick={onClose} aria-label="Kapat">
              <X size={17} strokeWidth={2} />
            </button>
          </div>
        </header>

        <div className="fdwh-search-wrap">
          <Search size={15} strokeWidth={2} className="fdwh-search-icon" />
          <input
            className="fdwh-search"
            placeholder="Search Owner or Id…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>

        <div className="fdwh-table-wrap">
          <table className="fdwh-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Owner</th>
                <th>Status</th>
                <th>Rent Expire</th>
                <th>Weight</th>
                <th>Localization</th>
                <th aria-hidden="true"></th>
              </tr>
            </thead>
            <tbody>
              {loading && (
                Array.from({ length: 4 }).map((_, i) => (
                  <tr key={`sk-${i}`} className="fdwh-row-skeleton">
                    <td colSpan={7}><div className="fdwh-skeleton-bar" /></td>
                  </tr>
                ))
              )}

              {!loading && filtered.map((row, i) => {
                const meta = statusMeta(row)
                const pct = row.weightMax ? Math.min(100, Math.round((row.weightUsed / row.weightMax) * 100)) : 0
                return (
                  <tr key={row.id} className="fdwh-row" style={{ '--row-i': i }}>
                    <td className="fdwh-id">#{row.id}</td>
                    <td className={row.owner ? 'fdwh-owner' : 'fdwh-owner fdwh-owner-empty'}>
                      {row.owner || 'Available for rent'}
                    </td>
                    <td>
                      <span className={`fdwh-pill fdwh-pill-${meta.tone}`}>
                        <span className="fdwh-pill-dot" />
                        {meta.label}
                      </span>
                    </td>
                    <td className="fdwh-muted-cell">{formatCountdown(row.rentExpire)}</td>
                    <td>
                      <div className="fdwh-weight-cell">
                        <span>{formatWeight(row.weightUsed)}/{formatWeight(row.weightMax)}</span>
                        <div className="fdwh-weight-bar"><div style={{ width: `${pct}%` }} /></div>
                      </div>
                    </td>
                    <td className="fdwh-muted-cell">{row.streetLabel}</td>
                    <td className="fdwh-actions">
                      <button className="fdwh-icon-ghost" title="Şifreyi sıfırla" onClick={() => handleResetPassword(row.id)}>
                        <KeyRound size={15} strokeWidth={2} />
                      </button>
                      <button className="fdwh-icon-ghost" title="Konumu önizle" onClick={() => handlePreview(row.id)}>
                        <MapPin size={15} strokeWidth={2} />
                      </button>
                      <button className="fdwh-icon-ghost fdwh-icon-ghost-danger" title="Sil" onClick={() => handleDelete(row.id)}>
                        <Trash2 size={15} strokeWidth={2} />
                      </button>
                    </td>
                  </tr>
                )
              })}

              {!loading && filtered.length === 0 && (
                <tr className="fdwh-empty-row">
                  <td colSpan={7}>
                    <div className="fdwh-empty">
                      <PackageSearch size={22} strokeWidth={1.5} />
                      <p>{search ? 'Eşleşen depo yok' : 'Henüz depo oluşturulmadı'}</p>
                      {!search && <span>Başlamak için "New Unit" ile bir konum seç</span>}
                    </div>
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>

      {showCreate && (
        <CreateUnitModal onClose={() => setShowCreate(false)} onCreated={handleCreated} />
      )}
    </div>
  )
}
