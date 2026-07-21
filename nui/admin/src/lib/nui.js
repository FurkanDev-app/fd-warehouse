const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : 'fd-warehouse'

export async function fetchNui(eventName, data = {}) {
  // Tarayıcıda (npm run dev) çalışırken gerçek NUI yok, mock'la geliştirmeye izin ver.
  if (!window.invokeNative) {
    console.log('[nui:mock]', eventName, data)
    return mock(eventName, data)
  }
  const resp = await fetch(`https://${resourceName}/${eventName}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data),
  })
  return resp.json()
}

function mock(eventName) {
  if (eventName === 'admin:listUnits') {
    return [
      { id: 1, owner: 'Hajbert Kalshi', status: 'offline', economyMode: 'rent', price: 0, rentExpire: new Date(Date.now() + 6.79 * 3600e3).toISOString(), weightUsed: 5000, weightMax: 100000, streetLabel: 'Olympic Freeway' },
      { id: 2, owner: null, status: 'for_sale', economyMode: 'rent', price: 2, rentExpire: null, weightUsed: 0, weightMax: 0, streetLabel: 'Olympic Freeway' },
      { id: 3, owner: 'Daniello Capricioza', status: 'online', economyMode: 'rent', price: 0, rentExpire: new Date(Date.now() + 6.95 * 3600e3).toISOString(), weightUsed: 0, weightMax: 100000, streetLabel: 'Olympic Freeway' },
      { id: 8, owner: null, status: 'for_sale', economyMode: 'rent', price: 6741, rentExpire: null, weightUsed: 0, weightMax: 0, streetLabel: 'Marathon Ave' },
      { id: 13, owner: null, status: 'auction', economyMode: 'auction', price: 2200, rentExpire: null, weightUsed: 0, weightMax: 0, streetLabel: 'Aguja St' },
    ]
  }
  if (eventName === 'laptop:getStatus') {
    return {
      unitId: 1,
      economyMode: 'rent',
      rentExpire: new Date(Date.now() + 6.79 * 3600e3).toISOString(),
      price: 2500,
      weightUsed: 63000,
      weightMax: 100000,
      weightTier: 1,
      nextTier: { index: 2, label: '500kg', cost: 5000 },
      streetLabel: 'Olympic Freeway',
    }
  }
  return { ok: true }
}
