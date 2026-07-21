import { useEffect, useState } from 'react'
import { fetchNui } from '../lib/nui.js'
import './CreateUnitModal.css'

const WEIGHT_TIERS = [
  { value: 1, label: '250kg' },
  { value: 2, label: '500kg' },
  { value: 3, label: '1000kg' },
]

export default function CreateUnitModal({ onClose, onCreated }) {
  const [step, setStep] = useState('placement') // 'placement' | 'form'
  const [placement, setPlacement] = useState(null)
  const [economyMode, setEconomyMode] = useState('rent')
  const [price, setPrice] = useState(2500)
  const [weightTier, setWeightTier] = useState(1)
  const [streetLabel, setStreetLabel] = useState('')
  const [submitting, setSubmitting] = useState(false)

  useEffect(() => {
    fetchNui('admin:startPlacement')
    function onMessage(e) {
      const { action, ok, data } = e.data || {}
      if (action !== 'placementResult') return
      if (ok) {
        setPlacement(data)
        setStreetLabel(data.streetLabel || '')
        setStep('form')
      } else {
        onClose()
      }
    }
    window.addEventListener('message', onMessage)
    return () => window.removeEventListener('message', onMessage)
  }, [onClose])

  async function submit() {
    if (!placement) return
    setSubmitting(true)
    const res = await fetchNui('admin:createUnit', {
      coords: { x: placement.x, y: placement.y, z: placement.z },
      heading: placement.heading,
      economyMode,
      price: Number(price) || 0,
      weightTier,
      streetLabel,
    })
    setSubmitting(false)
    if (res?.ok) onCreated(res)
  }

  if (step === 'placement') {
    return (
      <div className="fdwh-modal-overlay">
        <div className="fdwh-modal fdwh-modal-placement">
          <p>Dünyada bir konuma bak ve <b>E</b> ile onayla…</p>
        </div>
      </div>
    )
  }

  return (
    <div className="fdwh-modal-overlay">
      <div className="fdwh-modal">
        <h2>Yeni Depo</h2>

        <label className="fdwh-field">
          <span>Konum</span>
          <input value={streetLabel} onChange={(e) => setStreetLabel(e.target.value)} />
        </label>

        <label className="fdwh-field">
          <span>Ekonomi Modu</span>
          <select value={economyMode} onChange={(e) => setEconomyMode(e.target.value)}>
            <option value="rent">Kiralama</option>
            <option value="owned">Kalıcı Satın Alma</option>
            <option value="auction">Mezat</option>
          </select>
        </label>

        {economyMode !== 'auction' && (
          <label className="fdwh-field">
            <span>Fiyat</span>
            <input type="number" min={0} value={price} onChange={(e) => setPrice(e.target.value)} />
          </label>
        )}

        <label className="fdwh-field">
          <span>Ağırlık Kapasitesi</span>
          <select value={weightTier} onChange={(e) => setWeightTier(Number(e.target.value))}>
            {WEIGHT_TIERS.map((t) => <option key={t.value} value={t.value}>{t.label}</option>)}
          </select>
        </label>

        <div className="fdwh-modal-actions">
          <button className="fdwh-btn-secondary" onClick={onClose}>İptal</button>
          <button className="fdwh-btn-confirm" disabled={submitting} onClick={submit}>
            {submitting ? 'Oluşturuluyor…' : 'Oluştur'}
          </button>
        </div>
      </div>
    </div>
  )
}
