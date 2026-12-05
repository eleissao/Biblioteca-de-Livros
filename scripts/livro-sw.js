/* The build script prepends CACHE and FILES from the complete local build. */
const scope = new URL(self.registration.scope);
const localFiles = new Set(FILES.map((file) => new URL(file, scope).pathname));

async function cacheFile(cache, file) {
  const key = new URL(file, scope);
  if (await cache.match(key)) return;

  // Keep installation requests independent of the page's HTTP cache.
  const download = new URL(key);
  download.searchParams.set('livro-offline', CACHE);
  for (let attempt = 1; ; attempt++) {
    try {
      const response = await fetch(download, { cache: 'no-store' });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      await cache.put(key, response);
      return;
    } catch (error) {
      if (attempt === 3) throw new Error(`Falha ao preparar ${file}`, { cause: error });
      await new Promise((resolve) => setTimeout(resolve, attempt * 500));
    }
  }
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    // Limit simultaneous downloads on the local HTTPS server.
    for (let index = 0; index < FILES.length; index += 3) {
      await Promise.all(FILES.slice(index, index + 3).map((file) => cacheFile(cache, file)));
    }
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith('livro-shell-') && key !== CACHE) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  if (url.origin !== scope.origin || !url.pathname.startsWith(scope.pathname)) return;

  if (event.request.mode === 'navigate') {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE);
      return await cache.match(new URL('index.html', scope)) ?? fetch(event.request);
    })());
    return;
  }

  if (localFiles.has(url.pathname)) {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE);
      return await cache.match(url, { ignoreSearch: true }) ?? fetch(event.request);
    })());
  }
});
