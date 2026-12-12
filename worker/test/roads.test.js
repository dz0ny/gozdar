import { test, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { repairMojibake, distanceToLine, getRoadByNumber, getRoadByPoint } from '../src/roads.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const c = (q, p) => ({ req: { query: () => q, param: (k) => p?.[k] }, json: (b, s = 200) => ({ s, b }) });

test('repairMojibake undoes UTF-8 read as cp1250', () => {
  assert.equal(repairMojibake('KmeÄŤke p.'), 'Kmečke p.');
  assert.equal(repairMojibake('KurilniĹˇka ul.'), 'Kurilniška ul.');
  // A cut through the last character drops it.
  assert.equal(repairMojibake('KmeÄ'), 'Kme');
});

test('repairMojibake leaves clean text alone', () => {
  assert.equal(repairMojibake('Prijateljeva ul.'), 'Prijateljeva ul.');
  assert.equal(repairMojibake('Kmečka pot'), 'Kmečka pot');
  assert.equal(repairMojibake(null), null);
});

test('distanceToLine measures metres to the nearest segment', () => {
  const line = { type: 'LineString', coordinates: [[14.5, 46.0], [14.501, 46.0]] };
  const d = distanceToLine(14.5005, 46.0001, line);
  assert.ok(d > 10 && d < 12, String(d));
});

test('road number keeps digits only and is checked', async () => {
  const urls = [];
  globalThis.fetch = async (u) => { urls.push(new URL(u)); return Response.json({ features: [] }); };
  const ok = await getRoadByNumber(c({}, { number: 'JP 720041' }));
  assert.equal(ok.s, 200);
  assert.equal(urls[0].searchParams.get('CQL_FILTER'), "GJI_TEMATIKA_ID=1 AND GJI_ATR4_ID='720041'");
  // Quotes never reach the filter: only digits are kept.
  await getRoadByNumber(c({}, { number: "720' OR '1'='1" }));
  assert.equal(urls[1].searchParams.get('CQL_FILTER'), "GJI_TEMATIKA_ID=1 AND GJI_ATR4_ID='72011'");
  const bad = await getRoadByNumber(c({}, { number: 'JP' }));
  assert.equal(bad.s, 400);
});

test('point lookup picks the nearest road and its manager', async () => {
  const near = { properties: { EID_LINIJA: '2', GJI_ATR4_ID: '720041', GJI_ATR1_NAZIV_SL: 'javna pot' }, geometry: { type: 'LineString', coordinates: [[14.4999, 46.0], [14.5001, 46.0]] } };
  const far = { properties: { EID_LINIJA: '1', GJI_ATR4_ID: '1' }, geometry: { type: 'LineString', coordinates: [[14.4999, 46.0002], [14.5001, 46.0002]] } };
  const urls = [];
  globalThis.fetch = async (u) => {
    const url = new URL(u);
    urls.push(url);
    if (url.searchParams.get('TYPENAMES') === 'SI.GURS.KGI:LINIJE') return Response.json({ features: [far, near] });
    if (url.searchParams.get('TYPENAMES') === 'pregledovalnik:gozdne_ceste') return Response.json({ features: [] });
    return Response.json({ features: [{ properties: { EID_LINIJA: '2', VRSTA_UDELEZENCA: 'Upravljavec', NAZIV: 'OBČINA', NASLOV: 'Trg 1' } }] });
  };
  const r = await getRoadByPoint(c({ lat: '46.00001', lon: '14.5' }));
  assert.equal(r.s, 200);
  assert.equal(r.b.roads.length, 1);
  assert.equal(r.b.roads[0].number, '720041');
  assert.deepEqual(r.b.roads[0].manager, { name: 'OBČINA', address: 'Trg 1' });
  assert.match(urls[0].searchParams.get('CQL_FILTER'), /^GJI_TEMATIKA_ID=1 AND BBOX\(GEOM,[\d.]+,[\d.]+,[\d.]+,[\d.]+\)$/);
  assert.equal(urls.at(-1).searchParams.get('CQL_FILTER'), 'EID_LINIJA=2');
});

test('point lookup rejects bad coordinates', async () => {
  assert.equal((await getRoadByPoint(c({ lat: 'x', lon: '14' }))).s, 400);
});

test('point lookup names a nearer forest road', async () => {
  const road = { properties: { EID_LINIJA: '1', GJI_ATR4_ID: '1' }, geometry: { type: 'LineString', coordinates: [[14.4999, 46.0002], [14.5001, 46.0002]] } };
  const forest = { properties: { cesta_sifra: '010102', cesta_naziv: 'SUHI POTOK', ggo_naziv: 'TOLMIN', dolzina: 1014 }, geometry: { type: 'LineString', coordinates: [[14.4999, 46.0], [14.5001, 46.0]] } };
  globalThis.fetch = async (u) => {
    const t = new URL(u).searchParams.get('TYPENAMES');
    return Response.json({ features: t === 'pregledovalnik:gozdne_ceste' ? [forest] : t === 'SI.GURS.KGI:LINIJE' ? [road] : [] });
  };
  const r = await getRoadByPoint(c({ lat: '46.00001', lon: '14.5' }));
  assert.deepEqual(
    { category: r.b.roads[0].category, number: r.b.roads[0].number, description: r.b.roads[0].description, region: r.b.roads[0].region, lengthM: r.b.roads[0].lengthM },
    { category: 'gozdna cesta', number: '010102', description: 'SUHI POTOK', region: 'TOLMIN', lengthM: 1014 },
  );
});

test('a failing forest service still answers with public roads', async () => {
  const road = { properties: { EID_LINIJA: '1', GJI_ATR4_ID: '720041' }, geometry: { type: 'LineString', coordinates: [[14.4999, 46.0], [14.5001, 46.0]] } };
  globalThis.fetch = async (u) => {
    const t = new URL(u).searchParams.get('TYPENAMES');
    if (t === 'pregledovalnik:gozdne_ceste') return new Response('down', { status: 503 });
    return Response.json({ features: t === 'SI.GURS.KGI:LINIJE' ? [road] : [] });
  };
  const r = await getRoadByPoint(c({ lat: '46.00001', lon: '14.5' }));
  assert.equal(r.b.roads[0].number, '720041');
});
