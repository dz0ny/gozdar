/**
 * Public roads from the GURS infrastructure cadastre (KGI).
 *
 *   GET /api/roads/point?lat=&lon=&tol=  the road nearest a WGS84 point
 *   GET /api/roads/number/:number        every section of one road
 *
 * The point lookup also looks at the forest roads of the Slovenian Forest
 * Service (ZGS), category "gozdna cesta".
 *
 * Each answer is { roads: [...] }, one entry per section (a road is cut into
 * sections where its manager or source changes). A section carries its
 * category ("javna pot", "lokalna cesta", ...), road number, description,
 * length in metres, manager, source and WGS84 line geometry.
 */

import { toD96 } from './wfs.js';

const KGI_WFS = 'https://ipi.eprostor.gov.si/wfs-si-gurs-kgi/wfs';
const ZGS_WFS = 'https://prostor.zgs.gov.si/geoserver/wfs';
const FOREST_ROADS = 'pregledovalnik:gozdne_ceste';
const LINES = 'SI.GURS.KGI:LINIJE';
const MANAGERS = 'SI.GURS.KGI:LINIJE_UPRAVLJAVCI_IZVAJALCI';
// GJI_TEMATIKA_ID 1 is road infrastructure.
const ROADS = 'GJI_TEMATIKA_ID=1';
const PROPS = 'EID_LINIJA,GJI_ATR1_NAZIV_SL,GJI_ATR4_ID,OPIS,DOLZINA_OBJEKTA,DATUM_VIRA,GJI_VIRI_NAZIV_SL,GEOM';

/** Road numbers are digits; the app may send "JP 720041". */
const ROAD_NUMBER = /^\d{3,10}$/;
const EID = /^\d{1,25}$/;

function url(typeName, extra, base = KGI_WFS) {
  const params = new URLSearchParams({
    SERVICE: 'WFS',
    VERSION: '2.0.0',
    REQUEST: 'GetFeature',
    TYPENAMES: typeName,
    OUTPUTFORMAT: 'application/json',
    SRSNAME: 'EPSG:4326',
    ...extra,
  });
  return `${base}?${params.toString()}`;
}

async function features(u) {
  const res = await fetch(u, { headers: { 'User-Agent': 'Gozdar/1.0 (Cloudflare Worker)' } });
  if (!res.ok) throw new Error(`WFS ${res.status}`);
  const data = await res.json();
  return Array.isArray(data.features) ? data.features : [];
}

// cp1250 bytes 0x80-0xFF in order; '�' marks the unused ones.
const CP1250_HIGH =
  '€�‚�„…†‡�‰Š‹ŚŤŽŹ�‘’“”•–—�™š›śťžź ˇ˘Ł¤Ą¦§¨©Ş«¬­®Ż°±˛ł´µ¶·¸ąş»Ľ˝ľżŔÁÂĂÄĹĆÇČÉĘËĚÍÎĎĐŃŇÓÔŐÖ×ŘŮÚŰÜÝŢßŕáâăäĺćçčéęëěíîďđńňóôőö÷řůúűüýţ˙';
const CP1250 = new Map([...CP1250_HIGH].map((ch, i) => [ch, 0x80 + i]));

/**
 * KGI stores OPIS as UTF-8 read back as cp1250 ("KmeÄŤke" for "Kmečke"),
 * cut to 30 characters. Undo that; text that isn't such mojibake comes back
 * unchanged.
 */
export function repairMojibake(text) {
  if (typeof text !== 'string' || !/[\u0080-￿]/.test(text)) return text;
  const bytes = [];
  for (const ch of text) {
    const code = ch.codePointAt(0);
    if (code < 0x80) bytes.push(code);
    else if (CP1250.has(ch) && ch !== '�') bytes.push(CP1250.get(ch));
    else return text;
  }
  const decoder = new TextDecoder('utf-8', { fatal: true });
  // The cut may split the last character: drop up to 3 trailing bytes.
  for (let drop = 0; drop <= 3 && drop < bytes.length; drop++) {
    try {
      return decoder.decode(new Uint8Array(bytes.slice(0, bytes.length - drop)));
    } catch {
      // try a shorter tail
    }
  }
  return text;
}

function toRoad(f, managers) {
  const p = f.properties ?? {};
  const eid = String(p.EID_LINIJA ?? '');
  return {
    id: eid,
    category: p.GJI_ATR1_NAZIV_SL ?? null,
    number: p.GJI_ATR4_ID ?? null,
    description: repairMojibake(p.OPIS ?? null),
    lengthM: typeof p.DOLZINA_OBJEKTA === 'number' ? p.DOLZINA_OBJEKTA : null,
    sourceDate: p.DATUM_VIRA ?? null,
    source: p.GJI_VIRI_NAZIV_SL ?? null,
    manager: managers.get(eid) ?? null,
    region: null,
    geometry: f.geometry ?? null,
  };
}

/** A ZGS forest road in the shape of [toRoad]. */
function toForestRoad(f) {
  const p = f.properties ?? {};
  return {
    id: `zgs-${p.cesta_sifra ?? f.id ?? ''}`,
    category: 'gozdna cesta',
    number: p.cesta_sifra ?? null,
    description: p.cesta_naziv ?? null,
    lengthM: typeof p.dolzina === 'number' ? p.dolzina : null,
    sourceDate: null,
    source: 'Zavod za gozdove Slovenije',
    manager: null,
    // Forest management region (GGO), e.g. "TOLMIN".
    region: p.ggo_naziv ?? null,
    geometry: f.geometry ?? null,
  };
}

/** Managers of [eids], keyed by EID: { name, address }. */
async function managersOf(eids) {
  const ids = [...new Set(eids)].filter((e) => EID.test(e)).slice(0, 20);
  if (ids.length === 0) return new Map();
  const filter = ids.map((e) => `EID_LINIJA=${e}`).join(' OR ');
  const rows = await features(url(MANAGERS, { CQL_FILTER: filter, PROPERTYNAME: 'EID_LINIJA,VRSTA_UDELEZENCA,NAZIV,NASLOV' }));
  const out = new Map();
  for (const r of rows) {
    const p = r.properties ?? {};
    if (p.VRSTA_UDELEZENCA !== 'Upravljavec' || out.has(String(p.EID_LINIJA))) continue;
    out.set(String(p.EID_LINIJA), { name: p.NAZIV ?? null, address: p.NASLOV ?? null });
  }
  return out;
}

/** Squared distance in metres² from [lon, lat] to a segment, flat-earth. */
function segmentDist2(px, py, ax, ay, bx, by) {
  const dx = bx - ax;
  const dy = by - ay;
  const len2 = dx * dx + dy * dy;
  const t = len2 === 0 ? 0 : Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / len2));
  const x = ax + t * dx - px;
  const y = ay + t * dy - py;
  return x * x + y * y;
}

/** Distance in metres from (lon, lat) to a GeoJSON line. */
export function distanceToLine(lon, lat, geometry) {
  if (!geometry) return Infinity;
  const kx = 111320 * Math.cos((lat * Math.PI) / 180);
  const ky = 110540;
  const lines = geometry.type === 'MultiLineString' ? geometry.coordinates
    : geometry.type === 'LineString' ? [geometry.coordinates] : [];
  let best = Infinity;
  for (const line of lines) {
    for (let i = 0; i + 1 < line.length; i++) {
      const [ax, ay] = line[i];
      const [bx, by] = line[i + 1];
      const d = segmentDist2(lon * kx, lat * ky, ax * kx, ay * ky, bx * kx, by * ky);
      if (d < best) best = d;
    }
  }
  return Math.sqrt(best);
}

async function answer(c, work) {
  try {
    return c.json({ roads: await work() });
  } catch (e) {
    console.error(`Roads lookup failed: ${e.message}`);
    return c.json({ error: `Roads lookup failed: ${e.message}` }, 502);
  }
}

/** The road nearest a point, within tol metres (default 25, at most 200). */
export async function getRoadByPoint(c) {
  const { lat, lon, tol } = c.req.query();
  const latitude = parseFloat(lat);
  const longitude = parseFloat(lon);
  if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) {
    return c.json({ error: 'Invalid coordinates' }, 400);
  }
  const radius = Math.min(Math.max(parseFloat(tol) || 25, 1), 200);
  const [e, n] = toD96(longitude, latitude);
  return answer(c, async () => {
    const box = [e - radius, n - radius, e + radius, n + radius].map((v) => v.toFixed(2)).join(',');
    const [publicRoads, forestRoads] = await Promise.all([
      features(url(LINES, {
        CQL_FILTER: `${ROADS} AND BBOX(GEOM,${box})`,
        PROPERTYNAME: PROPS,
        COUNT: '50',
      })),
      // Forest roads are a bonus: their service failing still answers with
      // the public roads.
      features(url(FOREST_ROADS, {
        CQL_FILTER: `BBOX(geom,${box})`,
        PROPERTYNAME: 'cesta_sifra,cesta_naziv,ggo_naziv,dolzina,geom',
        COUNT: '50',
      }, ZGS_WFS)).catch((err) => {
        console.error(`Forest roads failed: ${err.message}`);
        return [];
      }),
    ]);
    const nearest = [
      ...publicRoads.map((f) => ({ f, forest: false })),
      ...forestRoads.map((f) => ({ f, forest: true })),
    ]
      .map((r) => ({ ...r, d: distanceToLine(longitude, latitude, r.f.geometry) }))
      .filter(({ d }) => d <= radius)
      .sort((a, b) => a.d - b.d)[0];
    if (!nearest) return [];
    if (nearest.forest) return [toForestRoad(nearest.f)];
    const eid = String(nearest.f.properties?.EID_LINIJA ?? '');
    return [toRoad(nearest.f, await managersOf([eid]))];
  });
}

/** Every section of a road by its number: "720041", "JP 720041". */
export async function getRoadByNumber(c) {
  const number = String(c.req.param('number') ?? '').replace(/\D/g, '');
  if (!ROAD_NUMBER.test(number)) {
    return c.json({ error: 'Invalid road number' }, 400);
  }
  return answer(c, async () => {
    const found = await features(url(LINES, {
      CQL_FILTER: `${ROADS} AND GJI_ATR4_ID='${number}'`,
      PROPERTYNAME: PROPS,
      COUNT: '200',
    }));
    const managers = await managersOf(found.map((f) => String(f.properties?.EID_LINIJA ?? '')));
    return found.map((f) => toRoad(f, managers));
  });
}
