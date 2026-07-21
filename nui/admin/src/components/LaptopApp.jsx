import { useEffect, useRef, useState } from 'react'
import { LayoutGrid, KeyRound, ArrowUpCircle, Settings, X, Package, Clock, RefreshCw, CheckCircle2, AlertCircle } from 'lucide-react'
import { fetchNui } from '../lib/nui.js'
import { formatCountdown, formatWeight } from '../lib/format.js'
import './LaptopApp.css'

const TABS = [
  { id: 'overview', label: 'Genel', icon: LayoutGrid },
  { id: 'password', label: 'Şifre', icon: KeyRound },
  { id: 'upgrades', label: 'Yükselt', icon: ArrowUpCircle },
  { id: 'settings', label: 'Ayarlar', icon: Settings },
]

export default function LaptopApp({ unitId, onClose }) {
  const [tab, setTab] = useState('overview')
  const [status, setStatus] = useState(null)
  const [digits, setDigits] = useState(['', '', '', ''])
  const [message, setMessage] = useState(null)
  const inputRefs = [useRef(), useRef(), useRef(), useRef()]

  async function refresh() {
    const res = await fetchNui('laptop:getStatus', { unitId })
    setStatus(res)
  }

  useEffect(() => { refresh() }, [unitId])
  useEffect(() => { if (message) { const t = setTimeout(() => setMessage(null), 3200); return () => clearTimeout(t) } }, [message])

  function setDigit(i, value) {
    const v = value.replace(/\D/g, '').slice(-1)
    const next = [...digits]
    next[i] = v
    setDigits(next)
    if (v && i < 3) inputRefs[i + 1].current?.focus()
  }

  function handleKeyDown(i, e) {
    if (e.key === 'Backspace' && !digits[i] && i > 0) inputRefs[i - 1].current?.focus()
  }

  async function submitPassword(e) {
    e.preventDefault()
    const code = digits.join('')
    if (!/^\d{4}$/.test(code)) {
      setMessage({ type: 'error', text: '4 haneli bir kod gir.' })
      return
    }
    const res = await fetchNui('laptop:setPassword', { unitId, code })
    setMessage(res?.ok ? { type: 'success', text: 'Şifre güncellendi.' } : { type: 'error', text: res?.error || 'Hata oluştu.' })
    setDigits(['', '', '', ''])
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
        <div className="fdwh-laptop-screen fdwh-laptop-loading">
          <div className="fdwh-laptop-spinner" />
        </div>
      </div>
    )
  }

  const usedPct = status.weightMax ? Math.min(100, Math.round((status.weightUsed / status.weightMax) * 100)) : 0

  return (
    <div className="fdwh-laptop-overlay">
      <div className="fdwh-laptop-screen">
        <div className="fdwh-laptop-topbar">
          <span>fd-warehouse OS — Depo #{unitId}</span>
          <button onClick={onClose} aria-label="Kapat"><X size={15} strokeWidth={2} /></button>
        </div>

        <nav className="fdwh-laptop-tabs">
          {TABS.map((t) => {
            const Icon = t.icon
            return (
              <button key={t.id} className={tab === t.id ? 'active' : ''} onClick={() => setTab(t.id)}>
                <Icon size={13} strokeWidth={2} />
                {t.label}
              </button>
            )
          })}
        </nav>

        <div className="fdwh-laptop-body">
          {message && (
            <div className={`fdwh-laptop-msg ${message.type}`}>
              {message.type === 'success' ? <CheckCircle2 size={14} strokeWidth={2} /> : <AlertCircle size={14} strokeWidth={2} />}
              {message.text}
            </div>
          )}

          {tab === 'overview' && (
            <div className="fdwh-laptop-card">
              <div className="fdwh-laptop-row">
                <span>Konum</span><b>{status.streetLabel}</b>
              </div>
              <div className="fdwh-laptop-row">
                <span><Package size={12} strokeWidth={2} /> Ağırlık</span>
                <b>{formatWeight(status.weightUsed)} / {formatWeight(status.weightMax)}</b>
              </div>
              <div className="fdwh-laptop-bar"><div style={{ width: `${usedPct}%` }} /></div>
              {status.economyMode === 'rent' && (
                <>
                  <div className="fdwh-laptop-row">
                    <span><Clock size={12} strokeWidth={2} /> Kira Süresi</span><b>{formatCountdown(status.rentExpire)}</b>
                  </div>
                  <button className="fdwh-laptop-action" onClick={renew}>
                    <RefreshCw size={13} strokeWidth={2} /> Kirayı Yenile (${status.price})
                  </button>
                </>
              )}
            </div>
          )}

          {tab === 'password' && (
            <form className="fdwh-laptop-card" onSubmit={submitPassword}>
              <p className="fdwh-laptop-hint">Keypad'de kullanılacak 4 haneli kodu belirle.</p>
              <div className="fdwh-code-group">
                {digits.map((d, i) => (
                  <input
                    key={i}
                    ref={inputRefs[i]}
                    className="fdwh-code-digit"
                    value={d}
                    onChange={(e) => setDigit(i, e.target.value)}
                    onKeyDown={(e) => handleKeyDown(i, e)}
                    inputMode="numeric"
                    maxLength={1}
                  />
                ))}
              </div>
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
                    <ArrowUpCircle size={13} strokeWidth={2} /> Yükselt (${status.nextTier.cost})
                  </button>
                </>
              ) : (
                <p className="fdwh-laptop-hint">Maksimum kapasitedesin.</p>
              )}
            </div>
          )}

          {tab === 'settings' && (
            <div className="fdwh-laptop-card">
              <div className="fdwh-laptop-row">
                <span>Depo Modu</span><b>{status.economyMode}</b>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
