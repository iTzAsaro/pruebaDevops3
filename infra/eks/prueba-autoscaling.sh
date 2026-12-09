#!/usr/bin/env bash
# Demostración del HPA: un pod del frontend genera carga al backend durante 3 minutos.
# El tráfico viaja dentro de la malla, cifrado con mTLS. Ver en otra terminal:
#   kubectl -n vicity get hpa -w
source "$(dirname "$0")/config.sh"
need kubectl
kubectl -n vicity exec -i deploy/vicity-frontend -c frontend -- node - <<'JS'
const url = new URL('/api/catalog', process.env.BACKEND_URL);
const end = Date.now() + 180_000;
let ok = 0, fail = 0;
const worker = async () => {
  while (Date.now() < end) {
    try { const r = await fetch(url); await r.text(); if (r.ok) ok++; else fail++; } catch { fail++; }
  }
};
Promise.all(Array.from({ length: 10 }, worker)).then(() => console.log(`Respuestas correctas: ${ok}, fallidas: ${fail}`));
JS
