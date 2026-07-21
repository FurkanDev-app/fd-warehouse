import { useEffect, useMemo, useState } from 'react'
import { fetchNui } from '../lib/nui.js'
import { formatCountdown, formatWeight, statusMeta } from '../lib/format.js'
import CreateUnitModal from './CreateUnitModal.jsx'
import './AdminPanel.css'

export default function AdminPanel({ onClose }) {
  const [rows, setRows] = useState([])
  const [search, setSearch] = useState('')
  const [showCreate, setShowCreate] = useState(false)
  const [, forceTick] = useState(0)

  useEffect(() => {
    fetchNui('admin:listUnits').then((r) => setRows(r || []))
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

  function handleCreated(unit) {
    setShowCreate(false)
    fetchNui('admin:listUnits').then((r) => setRows(r || []))
  }

  return (
    <div className="fdwh-overlay">
      <div className="fdwh-panel">
        <header className="fdwh-header">
          <h1>Manage Storage Units</h1>
          <div className="fdwh-header-actions">
            <button className="fdwh-btn fdwh-btn-primary" onClick={() => setShowCreate(true)}>+</button>
            <button className="fdwh-btn fdwh-btn-danger" onClick={onClose}>×</button>
          </div>
        </header>

        <input
          className="fdwh-search"
          placeholder="Search Owner or Id..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />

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
                <th></th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((row) => {
                const meta = statusMeta(row)
                return (
                  <tr key={row.id}>
                    <td className="fdwh-id">#{row.id}</td>
                    <td>{row.owner || 'Available for rent'}</td>
                    <td><span className={`fdwh-pill fdwh-pill-${meta.tone}`}>{meta.label}</span></td>
                    <td>{row.economyMode === 'rent' ? formatCountdown(row.rentExpire) : '-'}</td>
                    <td>{formatWeight(row.weightUsed)}/{formatWeight(row.weightMax)}</td>
                    <td>{row.streetLabel}</td>
                    <td className="fdwh-actions">
                      <button className="fdwh-icon-btn fdwh-icon-edit" title="Şifreyi sıfırla" onClick={() => handleResetPassword(row.id)}>⚙</button>
                      <button className="fdwh-icon-btn fdwh-icon-preview" title="Konumu önizle" onClick={() => handlePreview(row.id)}>⌂</button>
                      <button className="fdwh-icon-btn fdwh-icon-delete" title="Sil" onClick={() => handleDelete(row.id)}>🗑</button>
                    </td>
                  </tr>
                )
              })}
              {filtered.length === 0 && (
                <tr><td colSpan={7} className="fdwh-empty">Depo bulunamadı</td></tr>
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
