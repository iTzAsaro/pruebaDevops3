// Pruebas de aceptación: recorren la aplicación desplegada como lo haría un cliente.
// Uso: BASE_URL=http://localhost:5000 node --test tests/acceptance/*.test.mjs
import { test, before } from 'node:test';
import assert from 'node:assert/strict';

const BASE_URL = (process.env.BASE_URL || 'http://localhost:5000').replace(/\/$/, '');
const READY_TIMEOUT_MS = Number(process.env.READY_TIMEOUT_MS || 90_000);
const MAX_LATENCY_MS = 2000;
let cookie = ''; // Istio usa una cookie para mantener al cliente en el mismo pod.

async function call(path, { method = 'GET', body } = {}) {
  const res = await fetch(BASE_URL + path, {
    method,
    headers: { ...(body && { 'content-type': 'application/json' }), ...(cookie && { cookie }) },
    body: body && JSON.stringify(body),
    signal: AbortSignal.timeout(10_000),
  });
  const set = res.headers.getSetCookie().map(c => c.split(';')[0]).join('; ');
  if (set) cookie = set;
  return res;
}

before(async () => {
  const limit = Date.now() + READY_TIMEOUT_MS;
  for (;;) {
    try { if ((await call('/api/health')).ok) return; } catch { /* todavía arrancando */ }
    if (Date.now() > limit) throw new Error(`${BASE_URL} no respondió en ${READY_TIMEOUT_MS} ms`);
    await new Promise(r => setTimeout(r, 2000));
  }
});

test('la página principal carga', async () => {
  const res = await call('/');
  assert.equal(res.status, 200);
  assert.match(res.headers.get('content-type'), /text\/html/);
  assert.match(await res.text(), /id="navbar"/);
});

test('el backend informa estado saludable', async () => {
  const res = await call('/api/health');
  assert.equal(res.status, 200);
  assert.equal((await res.json()).status, 'ok');
});

test('el catálogo tiene plataformas y ediciones', async () => {
  const body = await (await call('/api/catalog')).json();
  assert.ok(body.platforms.length > 0);
  assert.ok(body.editions.length > 0);
});

test('un cliente puede crear, consultar, cancelar y borrar una preventa', async () => {
  const created = await call('/api/orders', { method: 'POST', body: {
    customer: { fullName: 'Prueba Aceptación', email: 'aceptacion@example.com' },
    selection: { platformId: 'ps5', editionId: 'deluxe', format: 'digital' },
    payment: { method: 'card' },
  } });
  assert.equal(created.status, 201);
  const { order } = await created.json();
  try {
    const read = await call(`/api/orders/${order.orderNumber}`);
    assert.equal(read.status, 200);
    assert.equal((await read.json()).customer.email, 'aceptacion@example.com');
    const cancelled = await call(`/api/orders/${order.orderNumber}/cancel`, { method: 'PATCH' });
    assert.equal(cancelled.status, 200);
    assert.equal((await cancelled.json()).order.status, 'cancelada');
  } finally {
    assert.equal((await call(`/api/orders/${order.orderNumber}`, { method: 'DELETE' })).status, 200);
  }
});

test('una preventa incompleta se rechaza con 400', async () => {
  const res = await call('/api/orders', { method: 'POST', body: { customer: {} } });
  assert.equal(res.status, 400);
});

test('una ruta de API inexistente responde 404', async () => {
  assert.equal((await call('/api/no-existe')).status, 404);
});

test(`el catálogo responde en menos de ${MAX_LATENCY_MS} ms`, async () => {
  const start = performance.now();
  await (await call('/api/catalog')).text();
  assert.ok(performance.now() - start < MAX_LATENCY_MS);
});
