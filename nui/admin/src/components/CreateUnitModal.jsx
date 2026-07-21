import { useEffect, useState } from 'react'
import { MapPin, Package, Wallet, ChevronDown } from 'lucide-react'
import { fetchNui } from '../lib/nui.js'
import './CreateUnitModal.css'

const WEIGHT_TIERS = [
  { value: 1, label: '250kg' },
  { value: 2, label: '500kg' },
  { value: 3, label: '1000kg' },
]

const ECONOMY_MODES = [
  { value: 'rent', label: 'Kiralama' },
  { value: 'owned', label: 'Kalıcı Satın Alma' },
  { value: 'auction', label: 'Mezat' },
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

  // Yerleştirme adımında NUI'nin kendisi görünmez (client/placement.lua SetNuiFocus(false,false)
  // yapıp lib.showTextUI ile native "E / Backspace" ipucunu gösteriyor) -- 3D dünya tamamen açık kalsın.
  if (step === 'placement') return null

  return (
    <div className="fdwh-modal-overlay">
      <div className="fdwh-modal">
        <h2>Yeni Depo</h2>

        <label className="fdwh-field">
          <span><MapPin size={12} strokeWidth={2} /> Konum</span>
          <input value={streetLabel} onChange={(e) => setStreetLabel(e.target.value)} />
        </label>

        <label className="fdwh-field">
          <span><Wallet size={12} strokeWidth={2} /> Ekonomi Modu</span>
          <div className="fdwh-select-wrap">
            <select value={economyMode} onChange={(e) => setEconomyMode(e.target.value)}>
              {ECONOMY_MODES.map((m) => <option key={m.value} value={m.value}>{m.label}</option>)}
            </select>
            <ChevronDown size={14} strokeWidth={2} className="fdwh-select-chevron" />
          </div>
        </label>

        {economyMode !== 'auction' && (
          <label className="fdwh-field">
            <span>Fiyat</span>
            <input type="number" min={0} value={price} onChange={(e) => setPrice(e.target.value)} />
          </label>
        )}

        <label className="fdwh-field">
          <span><Package size={12} strokeWidth={2} /> Ağırlık Kapasitesi</span>
          <div className="fdwh-select-wrap">
            <select value={weightTier} onChange={(e) => setWeightTier(Number(e.target.value))}>
              {WEIGHT_TIERS.map((t) => <option key={t.value} value={t.value}>{t.label}</option>)}
            </select>
            <ChevronDown size={14} strokeWidth={2} className="fdwh-select-chevron" />
          </div>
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
