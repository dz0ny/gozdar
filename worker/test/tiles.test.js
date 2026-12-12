import { test, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { decode, encode } from 'fast-png';
import { fadePng, handleTileRequest } from '../src/tiles.js';
import { LAYERS } from '../src/layers.js';

// Cloudflare's edge cache does not exist under node.
globalThis.caches = { default: { put: async () => {} } };

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

function ctx(layer, z, x, y) {
  return {
    req: { param: () => ({ layer, z: String(z), x: String(x), filename: `${y}.png` }), url: `https://w/tiles/${layer}/${z}/${x}/${y}.png`, raw: {} },
    env: {},
    executionCtx: { waitUntil() {} },
    json: (body, status = 200) => new Response(JSON.stringify(body), { status }),
  };
}

test('fadePng scales the alpha channel only', () => {
  const data = new Uint8Array([10, 20, 30, 255, 40, 50, 60, 100]);
  const png = encode({ width: 2, height: 1, data, channels: 4, depth: 8 });
  const out = decode(new Uint8Array(fadePng(png.buffer.slice(png.byteOffset, png.byteOffset + png.byteLength), 0.5)));
  assert.deepEqual([...out.data], [10, 20, 30, 128, 40, 50, 60, 50]);
});

test('fadePng leaves non-PNG data alone', () => {
  const buf = new Uint8Array([1, 2, 3]).buffer;
  assert.equal(fadePng(buf, 0.5), buf);
});

test('every GURS IPI layer sends only parameters the service allows', async () => {
  const allowed = new Set(['SERVICE', 'VERSION', 'REQUEST', 'FORMAT', 'TRANSPARENT', 'LAYERS', 'SRS', 'STYLES', 'WIDTH', 'HEIGHT', 'BBOX']);
  const ipi = Object.entries(LAYERS).filter(([, l]) => l.baseUrl.includes('ipi.eprostor.gov.si'));
  assert.ok(ipi.length >= 7);
  for (const [slug, layer] of ipi) {
    let url;
    globalThis.fetch = async (u) => { url = new URL(u); return new Response(new Uint8Array(4000), { headers: { 'content-type': 'image/jpeg' } }); };
    // A tile over Bled, at zoom 16 or the layer's own first zoom.
    const k = 2 ** Math.max(0, (layer.minZoom ?? 16) - 16);
    const res = await handleTileRequest(ctx(slug, 16 + Math.log2(k), 35336 * k, 23244 * k));
    assert.equal(res.status, 200, slug);
    for (const key of url.searchParams.keys()) assert.ok(allowed.has(key), `${slug}: ${key}`);
    assert.equal(url.searchParams.get('LAYERS'), layer.layers);
    // One style per layer.
    assert.equal(url.searchParams.get('STYLES').split(',').length, layer.layers.split(',').length, slug);
  }
});

test('a layer is served from its own minZoom', async () => {
  let calls = 0;
  globalThis.fetch = async () => { calls++; return new Response(new Uint8Array(4000), { headers: { 'content-type': 'image/jpeg' } }); };
  // Zoom 10 over Slovenia: DTK50 and the orthophoto reach upstream, the
  // cadastre (default zoom 15) does not.
  await handleTileRequest(ctx('dtk-50', 10, 552, 363));
  await handleTileRequest(ctx('ortofoto', 10, 552, 363));
  assert.equal(calls, 2);
  const res = await handleTileRequest(ctx('kataster', 10, 552, 363));
  assert.equal(calls, 2);
  assert.equal(res.headers.get('content-type'), 'image/png');
  assert.equal(res.headers.get('x-empty-tile'), '1');
});

test('a WMS error from upstream becomes an empty tile', async () => {
  const xml = '<ServiceExceptionReport><ServiceException code="LayerNotDefined"/></ServiceExceptionReport>';
  globalThis.fetch = async () => new Response(xml, { headers: { 'content-type': 'application/vnd.ogc.se_xml;charset=UTF-8' } });
  const res = await handleTileRequest(ctx('sestoji', 16, 35336, 23244));
  assert.equal(res.status, 200);
  assert.equal(res.headers.get('content-type'), 'image/png');
  assert.equal(res.headers.get('x-empty-tile'), '1');
});
