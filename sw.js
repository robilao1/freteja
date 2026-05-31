const CACHE_NAME = 'freteja-v1';
const ASSETS = [
  '/',
  '/index.html',
  '/auth.html',
  '/frete-cliente.html',
  '/frete-fretante.html',
  '/historico.html',
  '/painel-fretante.html',
  '/manifest.json'
];

// INSTALL — faz cache dos arquivos principais
self.addEventListener('install', e => {
  e.waitUntil(
    caches.open(CACHE_NAME).then(cache => cache.addAll(ASSETS))
  );
  self.skipWaiting();
});

// ACTIVATE — limpa caches antigos
self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys().then(keys =>
      Promise.all(keys.filter(k => k !== CACHE_NAME).map(k => caches.delete(k)))
    )
  );
  self.clients.claim();
});

// FETCH — serve do cache se offline, atualiza em background
self.addEventListener('fetch', e => {
  // Não faz cache de chamadas ao Supabase ou Mapbox
  if (e.request.url.includes('supabase.co') ||
      e.request.url.includes('mapbox.com') ||
      e.request.url.includes('googleapis.com')) {
    return;
  }

  e.respondWith(
    caches.match(e.request).then(cached => {
      const network = fetch(e.request).then(response => {
        if (response && response.status === 200 && response.type === 'basic') {
          const clone = response.clone();
          caches.open(CACHE_NAME).then(cache => cache.put(e.request, clone));
        }
        return response;
      }).catch(() => cached);

      return cached || network;
    })
  );
});
