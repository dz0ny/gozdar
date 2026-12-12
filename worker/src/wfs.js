/**
 * WFS client for Slovenian cadastral parcels.
 *
 * Source: the GURS IPI real-estate cadastre WFS
 * (https://ipi.eprostor.gov.si/wfs-si-gurs-kn/wfs, layer SI.GURS.KN:PARCELE).
 * It replaced the INSPIRE service (wfs-si-gurs-ins/cp/wfs), which now 404s.
 *
 * Responses keep the INSPIRE CadastralParcel shape the app parses
 * (inspireId.localId, label, nationalCadastralReference, areaValue,
 * referencePoint), so installed app versions keep working.
 *
 * The service rejects (403) any request outside its rules: GET only, known
 * parameters only, CQL strings without quotes or parentheses, geometry in the
 * layer's CRS (EPSG:3794). See GURS "Spletne storitve WMS in WFS - navodila
 * za pripravo zahtevkov" (2026-12).
 */

import proj4 from 'proj4';

const WFS_BASE_URL = 'https://ipi.eprostor.gov.si/wfs-si-gurs-kn/wfs';
const PARCEL_LAYER = 'SI.GURS.KN:PARCELE';
const KO_LAYER = 'SI.GURS.KN:KATASTRSKE_OBCINE';
const PARCEL_PROPS = 'EID,KO_ID,NAZIV,ST_PARCELE,POVRSINA,E_CEN,N_CEN,GEOM';

proj4.defs('EPSG:3794', '+proj=tmerc +lat_0=0 +lon_0=15 +k=0.9999 +x_0=500000 +y_0=-5000000 +ellps=GRS80 +towgs84=0,0,0,0,0,0,0 +units=m +no_defs +type=crs');

/** WGS84 [lon, lat] to EPSG:3794 [e, n], rounded to centimetres. */
export function toD96(lon, lat) {
  const [e, n] = proj4('EPSG:4326', 'EPSG:3794', [lon, lat]);
  return [Math.round(e * 100) / 100, Math.round(n * 100) / 100];
}

/** EPSG:3794 [e, n] to WGS84 [lon, lat]. */
function toWgs84(e, n) {
  return proj4('EPSG:3794', 'EPSG:4326', [e, n]);
}

/** Parcel number as GURS writes it: digits, letters, '/', '*', '.', '-'. */
const PARCEL_NUMBER = /^[0-9A-Za-z*/.-]{1,50}$/;

/** Map one SI.GURS.KN:PARCELE feature to the INSPIRE CadastralParcel shape. */
export function toInspireParcel(feature) {
  const p = feature.properties || {};
  const eid = p.EID != null ? String(p.EID) : '';
  const number = p.ST_PARCELE != null ? String(p.ST_PARCELE) : '';
  const ko = p.KO_ID;
  let referencePoint = null;
  if (Number.isFinite(p.E_CEN) && Number.isFinite(p.N_CEN)) {
    const [lon, lat] = toWgs84(p.E_CEN, p.N_CEN);
    referencePoint = { type: 'Point', coordinates: [lon, lat] };
  }
  return {
    type: 'Feature',
    id: eid ? `CadastralParcel.${eid}` : feature.id,
    geometry: feature.geometry,
    properties: {
      inspireId: { localId: eid, namespace: 'SI.GURS.KN' },
      label: number,
      nationalCadastralReference: ko != null ? `${ko} ${number}` : number,
      areaValue: { value: p.POVRSINA ?? null, uom: 'm2' },
      referencePoint,
      koName: typeof p.NAZIV === 'string' ? p.NAZIV.replace(/^\d+\s+/, '') : null,
    },
  };
}

/** Map one SI.GURS.KN:KATASTRSKE_OBCINE feature to INSPIRE CadastralZoning. */
function toInspireZoning(feature) {
  const p = feature.properties || {};
  return {
    type: 'Feature',
    id: feature.id,
    geometry: feature.geometry,
    properties: {
      inspireId: { localId: p.EID_KATASTRSKA_OBCINA != null ? String(p.EID_KATASTRSKA_OBCINA) : '', namespace: 'SI.GURS.KN' },
      label: p.NAZIV ?? '',
      nationalCadastalZoningReference: p.KO_ID != null ? String(p.KO_ID) : '',
    },
  };
}

/** Build a GetFeature URL. Only parameters the GURS service allows. */
export function buildGetFeatureUrl(typeName, extra) {
  const params = new URLSearchParams({
    SERVICE: 'WFS',
    VERSION: '2.0.0',
    REQUEST: 'GetFeature',
    TYPENAMES: typeName,
    OUTPUTFORMAT: 'application/json',
    SRSNAME: 'EPSG:4326',
    ...extra,
  });
  return `${WFS_BASE_URL}?${params.toString()}`;
}

/** Fetch [url] and answer with its features mapped by [mapFeature]. */
async function respond(c, url, mapFeature, pick) {
  try {
    const response = await fetch(url, {
      headers: { 'User-Agent': 'Gozdar/1.0 (Cloudflare Worker)' },
    });
    if (!response.ok) {
      const text = await response.text();
      console.error(`WFS error: ${response.status}`, text.slice(0, 500));
      return c.json({ error: `WFS request failed: ${response.status}` }, 502);
    }
    const data = await response.json();
    let features = Array.isArray(data.features) ? data.features : [];
    if (pick) features = pick(features);
    return c.json({ type: 'FeatureCollection', features: features.map(mapFeature) });
  } catch (e) {
    console.error(`WFS request error: ${e.message}`);
    return c.json({ error: `Request failed: ${e.message}` }, 500);
  }
}

/** Parcel under a WGS84 point: GET /api/wfs/parcel/point?lat=&lon= */
export async function getParcelByPoint(c) {
  const { lat, lon } = c.req.query();
  if (!lat || !lon) {
    return c.json({ error: 'Missing lat or lon query parameters' }, 400);
  }
  const latitude = parseFloat(lat);
  const longitude = parseFloat(lon);
  if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) {
    return c.json({ error: 'Invalid coordinates' }, 400);
  }

  const [e, n] = toD96(longitude, latitude);
  const url = buildGetFeatureUrl(PARCEL_LAYER, {
    PROPERTYNAME: PARCEL_PROPS,
    CQL_FILTER: `INTERSECTS(GEOM, POINT(${e} ${n}))`,
    COUNT: '1',
  });
  return respond(c, url, toInspireParcel);
}

/** Parcel by its GURS EID: GET /api/wfs/parcel/:id */
export async function getParcelById(c) {
  const { id } = c.req.param();
  if (!id) {
    return c.json({ error: 'Missing parcel ID' }, 400);
  }
  // Accept the bare EID or a feature id such as "CadastralParcel.<EID>".
  const eid = String(id).split('.').pop();
  if (!/^\d{1,30}$/.test(eid)) {
    return c.json({ error: 'Invalid parcel ID' }, 400);
  }

  const url = buildGetFeatureUrl(PARCEL_LAYER, {
    PROPERTYNAME: PARCEL_PROPS,
    CQL_FILTER: `EID='${eid}'`,
    COUNT: '1',
  });
  return respond(c, url, toInspireParcel);
}

/** Parcels in a WGS84 bbox: GET /api/wfs/parcels/bbox?minLon=&minLat=&maxLon=&maxLat= */
export async function getParcelsByBbox(c) {
  const { minLon, minLat, maxLon, maxLat } = c.req.query();
  if (!minLon || !minLat || !maxLon || !maxLat) {
    return c.json({ error: 'Missing bbox parameters (minLon, minLat, maxLon, maxLat)' }, 400);
  }
  const box = [minLon, minLat, maxLon, maxLat].map(parseFloat);
  if (!box.every(Number.isFinite)) {
    return c.json({ error: 'Invalid bbox' }, 400);
  }

  // Reject if bbox is too large (approximately zoom < 15)
  const lonDiff = Math.abs(box[2] - box[0]);
  const latDiff = Math.abs(box[3] - box[1]);
  const MAX_BBOX_SIZE = 0.05;
  if (lonDiff > MAX_BBOX_SIZE || latDiff > MAX_BBOX_SIZE) {
    return c.json({
      error: 'Bounding box too large. Please zoom in to level 15 or higher.',
      maxSize: MAX_BBOX_SIZE,
      currentSize: { lon: lonDiff, lat: latDiff }
    }, 400);
  }

  // Project all four corners; TM grid lines are not parallel to meridians.
  const corners = [
    toD96(box[0], box[1]), toD96(box[0], box[3]),
    toD96(box[2], box[1]), toD96(box[2], box[3]),
  ];
  const es = corners.map((p) => p[0]);
  const ns = corners.map((p) => p[1]);
  const bbox = [Math.min(...es), Math.min(...ns), Math.max(...es), Math.max(...ns)];

  const url = buildGetFeatureUrl(PARCEL_LAYER, {
    PROPERTYNAME: PARCEL_PROPS,
    BBOX: `${bbox.join(',')},EPSG:3794`,
  });
  return respond(c, url, toInspireParcel);
}

/** Parcel by KO and number: GET /api/wfs/parcel/ko/:koNumber/:parcelNumber */
export async function getParcelByKoAndNumber(c) {
  const { koNumber, parcelNumber } = c.req.param();
  if (!koNumber || !parcelNumber) {
    return c.json({ error: 'Missing koNumber or parcelNumber' }, 400);
  }
  if (!/^\d{1,5}$/.test(koNumber)) {
    return c.json({ error: 'Invalid koNumber' }, 400);
  }
  // Hono has already decoded the path parameter ("154%2F11" -> "154/11").
  const number = parcelNumber.trim();
  if (!PARCEL_NUMBER.test(number)) {
    return c.json({ error: 'Invalid parcelNumber' }, 400);
  }

  const url = buildGetFeatureUrl(PARCEL_LAYER, {
    PROPERTYNAME: PARCEL_PROPS,
    CQL_FILTER: `KO_ID=${Number(koNumber)} AND ST_PARCELE='${number}'`,
    COUNT: '1',
  });
  return respond(c, url, toInspireParcel);
}

/** All cadastral municipalities: GET /api/wfs/zoning */
export async function getCadastralZoning(c) {
  const url = buildGetFeatureUrl(KO_LAYER, {
    PROPERTYNAME: 'EID_KATASTRSKA_OBCINA,KO_ID,NAZIV,GEOM',
  });
  return respond(c, url, toInspireZoning);
}
