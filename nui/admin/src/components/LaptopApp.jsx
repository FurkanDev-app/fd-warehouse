import { useEffect, useState } from 'react'
import { fetchNui } from '../lib/nui.js'
import { formatCountdown, formatWeight } from '../lib/format.js'
import './LaptopApp.css'

const TABS = [
  { id: 'overview', label: 'Genel Bakış' },
  { id: 'password', label: 'Şifre' },
  { id: 'upgrades', label: 'Yükseltmeler' },
  { id: 'settings', label: 'Ayarlar' },
]

export default function LaptopApp({ unitId, onClose }) {
  const [tab, setTab] = useState('overview')
  const [status, setStatus] = useState(null)
  const [code, setCode] = useState('')
  const [message, setMessage] = useState(null)

  async function refresh() {
    const res = await fetchNui('laptop:getStatus', { unitId })
    setStatus(res)
  }

  useEffect(() => { refresh() }, [unitId])

  async function submitPassword(e) {
    e.preventDefault()
    if (!/^\d{4}$/.test(code)) {
      setMessage({ type: 'error', text: '4 haneli bir kod gir.' })
      return
    }
    const res = await fetchNui('laptop:setPassword', { unitId, code })
    setMessage(res?.ok ? { type: 'success', text: 'Şifre güncellendi.' } : { type: 'error', text: res?.error || 'Hata oluştu.' })
    setCode('')
  }

  async function renew() {
    const res = await fetchNui('laptop:renewRent', { unitId })
    setMessage(res?.ok ? { type: 'success', text: 'Kira yenilendi.' } : { type: 'error', text: res?.error || 'Hata oluştu.' })
    refresh()
  }

  async function purchaseUpgrade() {
    if (!status?.nextTier) return
    const res = await fetchNui('laptop:purchaseUpgrade', { unitId, targetTier: status.nextTier.index })
    setMessage(res?.ok ? { type: 'success', text: 'Kapasite yükseltildi.' } : { type: 'error', text: res?.error || 'Hata oluştu.' })
    refresh()
  }

  if (!status) {
    return (
      <div className="fdwh-laptop-overlay">
        <div className="fdwh-laptop-screen fdwh-laptop-loading">Yükleniyor…</div>
      </div>
    )
  }

  const usedPct = status.weightMax ? Math.min(100, Math.round((status.weightUsed / status.weightMax) * 100)) : 0

  return (
    <div className="fdwh-laptop-overlay">
      <div className="fdwh-laptop-screen">
        <div className="fdwh-laptop-topbar">
          <span>fd-warehouse OS — Depo #{unitId}</span>
          <button onClick={onClose}>×</button>
        </div>

        <nav className="fdwh-laptop-tabs">
          {TABS.map((t) => (
            <button key={t.id} className={tab === t.id ? 'active' : ''} onClick={() => setTab(t.id)}>
              {t.label}
            </button>
          ))}
        </nav>

        <div className="fdwh-laptop-body">
          {message && <div className={`fdwh-laptop-msg ${message.type}`}>{message.text}</div>}

          {tab === 'overview' && (
            <div className="fdwh-laptop-card">
              <div className="fdwh-laptop-row">
                <span>Konum</span><b>{status.streetLabel}</b>
              </div>
              <div className="fdwh-laptop-row">
                <span>Ağırlık</span><b>{formatWeight(status.weightUsed)} / {formatWeight(status.weightMax)}</b>
              </div>
              <div className="fdwh-laptop-bar"><div style={{ width: `${usedPct}%` }} /></div>
              {status.economyMode === 'rent' && (
                <>
                  <div className="fdwh-laptop-row">
                    <span>Kira Süresi</span><b>{formatCountdown(status.rentExpire)}</b>
                  </div>
                  <button className="fdwh-laptop-action" onClick={renew}>Kirayı Yenile (${status.price})</button>
                </>
              )}
            </div>
          )}

          {tab === 'password' && (
            <form className="fdwh-laptop-card" onSubmit={submitPassword}>
              <p className="fdwh-laptop-hint">Keypad'de kullanılacak 4 haneli kodu belirle.</p>
              <input
                className="fdwh-laptop-code-input"
                value={code}
                onChange={(e) => setCode(e.target.value.replace(/\D/g, '').slice(0, 4))}
                placeholder="••••"
                inputMode="numeric"
              />
              <button className="fdwh-laptop-action" type="submit">Şifreyi Güncelle</button>
            </form>
          )}

          {tab === 'upgrades' && (
            <div className="fdwh-laptop-card">
              {status.nextTier ? (
                <>
                  <div className="fdwh-laptop-row">
                    <span>Sıradaki kapasite</span><b>{status.nextTier.label}</b>
                  </div>
                  <button className="fdwh-laptop-action" onClick={purchaseUpgrade}>
                    Yükselt (${status.nextTier.cost})
                  </button>
                </>
              ) : (
                <p className="fdwh-laptop-hint">Maksimum kapasitedesin.</p>
              )}
            </div>
          )}

          {tab === 'settings' && (
            <div className="fdwh-laptop-card">
              <p className="fdwh-laptop-hint">Depo modu: {status.economyMode}</p>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
