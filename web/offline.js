const status = document.querySelector('#offline-status');

function showStatus(message) {
  status.textContent = message;
  status.hidden = false;
}

if (!('serviceWorker' in navigator)) {
  showStatus('Abra o Livro pelo endereço HTTPS para ativar a leitura offline.');
} else if (!navigator.serviceWorker.controller) {
  showStatus('Preparando a leitura offline. Mantenha o Livro aberto.');
  navigator.serviceWorker.addEventListener('controllerchange', () => {
    if (navigator.serviceWorker.controller) {
      showStatus('Livro pronto para leitura offline.');
      setTimeout(() => { status.hidden = true; }, 6000);
    }
  }, { once: true });
}

if ('serviceWorker' in navigator) {
  // Let an installed copy start immediately even while the Mac is offline.
  navigator.serviceWorker.register('sw.js').then((registration) => {
    const installation = registration.installing;
    installation?.addEventListener('statechange', () => {
      if (installation.state === 'redundant' && !navigator.serviceWorker.controller) {
        showStatus('A preparação offline falhou. Recarregue com o Mac conectado.');
      }
    });
  }).catch(() => {
    if (!navigator.serviceWorker.controller) {
      showStatus('A preparação offline falhou. Recarregue com o Mac conectado.');
    }
  });
}
