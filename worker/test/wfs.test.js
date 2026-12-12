import { test, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import {
  toD96,
  toInspireParcel,
  getParcelByPoint,
  getParcelByKoAndNumber,
  getParcelsByBbox,
} from '../src/wfs.js';

// One feature as SI.GURS.KN:PARCELE returns it (geometry trimmed).
const gursFeature = {
  type: 'Feature',
  id: 'PARCELE.100100000278025157',
  geometry: { type: 'Polygon', coordinates: [[[14.5044, 46.0493], [14.5045, 46.0493], [14.5045, 46.0492], [14.5044, 46.0493]]] },
  properties: {
    EID: '100100000278025157',
    PARCELA_ID: 27802515,
    KO_ID: 1728,
    NAZIV: '1728 LJUBLJANA MESTO',
    ST_PARCELE: '154/11',
    POVRSINA: 2854,
    E_CEN: 461634.63,
    N_CEN: 101033.73,
  },
};

/** Minimal Hono context. */
function ctx({ query = {}, param = {} } = {}) {
  return {
    req: { query: () => query, param: () => param },
    json: (body, status = 200) => ({ body, status }),
  };
}

const realFetch = globalThis.fetch;
let requested;
function stubFetch(body, status = 200) {
  requested = [];
  globalThis.fetch = async (url) => {
    requested.push(new URL(url));
    return new Response(JSON.stringify(body), { status });
  };
}
afterEach(() => { globalThis.fetch = realFetch; });

test('toD96 projects WGS84 to EPSG:3794', () => {
  // Centroid of parcel 1728 154/11 as GURS gives it (E_CEN, N_CEN).
  const [e, n] = toD96(14.5042496, 46.0480285);
  assert.ok(Math.abs(e - 461634.63) < 0.05, `e=${e}`);
  assert.ok(Math.abs(n - 101033.73) < 0.05, `n=${n}`);
});

test('toInspireParcel keeps the shape the app parses', () => {
  const f = toInspireParcel(gursFeature);
  assert.equal(f.properties.inspireId.localId, '100100000278025157');
  assert.equal(f.properties.label, '154/11');
  assert.equal(f.properties.nationalCadastralReference, '1728 154/11');
  assert.deepEqual(f.properties.areaValue, { value: 2854, uom: 'm2' });
  assert.equal(f.properties.koName, 'LJUBLJANA MESTO');
  const [lon, lat] = f.properties.referencePoint.coordinates;
  assert.ok(Math.abs(lon - 14.50425) < 1e-5 && Math.abs(lat - 46.04803) < 1e-5);
  assert.deepEqual(f.geometry, gursFeature.geometry);
});

test('point lookup asks the KN service with a D96 INTERSECTS filter', async () => {
  stubFetch({ type: 'FeatureCollection', features: [gursFeature] });
  const res = await getParcelByPoint(ctx({ query: { lat: '46.0490', lon: '14.5044' } }));
  assert.equal(res.status, 200);
  assert.equal(res.body.features[0].properties.label, '154/11');
  const url = requested[0];
  assert.equal(url.origin + url.pathname, 'https://ipi.eprostor.gov.si/wfs-si-gurs-kn/wfs');
  assert.equal(url.searchParams.get('TYPENAMES'), 'SI.GURS.KN:PARCELE');
  assert.match(url.searchParams.get('CQL_FILTER'), /^INTERSECTS\(GEOM, POINT\(\d+(\.\d+)? \d+(\.\d+)?\)\)$/);
});

test('KO lookup validates input before it reaches the CQL filter', async () => {
  stubFetch({ type: 'FeatureCollection', features: [gursFeature] });
  const ok = await getParcelByKoAndNumber(ctx({ param: { koNumber: '1728', parcelNumber: '154/11' } }));
  assert.equal(ok.status, 200);
  assert.equal(requested[0].searchParams.get('CQL_FILTER'), "KO_ID=1728 AND ST_PARCELE='154/11'");

  const bad = await getParcelByKoAndNumber(ctx({ param: { koNumber: '1728', parcelNumber: "1' OR '1'='1" } }));
  assert.equal(bad.status, 400);
  const badKo = await getParcelByKoAndNumber(ctx({ param: { koNumber: '17a', parcelNumber: '1' } }));
  assert.equal(badKo.status, 400);
  assert.equal(requested.length, 1);
});

test('bbox lookup sends a D96 bbox', async () => {
  stubFetch({ type: 'FeatureCollection', features: [gursFeature] });
  const res = await getParcelsByBbox(ctx({ query: { minLon: '14.50', minLat: '46.04', maxLon: '14.51', maxLat: '46.05' } }));
  assert.equal(res.status, 200);
  assert.match(requested[0].searchParams.get('BBOX'), /^4\d{5}(\.\d+)?,\d{6}(\.\d+)?,4\d{5}(\.\d+)?,\d{6}(\.\d+)?,EPSG:3794$/);
});

test('upstream failure becomes 502', async () => {
  stubFetch({ error: 'x' }, 403);
  const res = await getParcelByPoint(ctx({ query: { lat: '46.05', lon: '14.5' } }));
  assert.equal(res.status, 502);
});
