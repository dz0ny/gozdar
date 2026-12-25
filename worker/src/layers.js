const GEOSERVER = 'https://prostor.zgs.gov.si/geoserver/wms';
// GURS IPI services. They answer 403 to any request outside their rules
// (known parameters only), see worker/src/wfs.js.
const GURS_KN = 'https://ipi.eprostor.gov.si/wms-si-gurs-kn/wms';
const GURS_DTS = 'https://ipi.eprostor.gov.si/wms-si-gurs-dts/wms';
const GURS_DTM = 'https://ipi.eprostor.gov.si/wms-si-gurs-dtm/wms';
const GURS_KGI = 'https://ipi.eprostor.gov.si/wms-si-gurs-kgi/wms';
// const GEOWEBCACHE = 'https://prostor.zgs.gov.si/geowebcache/service/wms'; // Not used to allow on-the-fly rendering

// Base layers (mutually exclusive)
export const BASE_LAYERS = {
  'osm': { name: 'OpenStreetMap', external: true, url: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png' },
  'otm': { name: 'OpenTopoMap', external: true, url: 'https://tile.opentopomap.org/{z}/{x}/{y}.png' },
  'esri': { name: 'ESRI Satelit', external: true, url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}' },
  'ortofoto': { name: 'Ortofoto (najnovejši)', proxy: true },
  'ortofoto-2023': { name: 'Ortofoto 2023', proxy: true },
  'ortofoto-2022': { name: 'Ortofoto 2022', proxy: true },
  'dof-ir': { name: 'Ortofoto IR', proxy: true },
  'dmr': { name: 'DMR (relief)', proxy: true },
  'dtk-50': { name: 'Topografska karta 1 : 50 000', proxy: true },
  'ttn': { name: 'Topografski nacrt 1 : 5000', proxy: true },
  'lidar': { name: 'Lidarski relief', proxy: true },
};

// Overlay layers organized by category
export const OVERLAY_LAYERS = {
  'Administrativno': {
    'kataster': { name: 'Kataster' },
    'kataster-nazivi': { name: 'Kataster z nazivi' },
    'katastrske-obcine': { name: 'Katastrske obcine' },
    'obcine': { name: 'Obcine' },
    'upravne-enote': { name: 'Upravne enote' },
    'statisticne-regije': { name: 'Statisticne regije' },
    'naselja': { name: 'Naselja' },
    'hisne-stevilke': { name: 'Hisne stevilke' },
    'drzavna-meja': { name: 'Drzavna meja' },
  },
  'Infrastruktura': {
    'gozdne-ceste': { name: 'Gozdne ceste' },
    'glavne-ceste': { name: 'Ceste' },
    'zeleznice': { name: 'Zeleznice' },
    'planinske-poti': { name: 'Planinske poti' },
    'elektrovodi': { name: 'Elektrovodi' },
    'zicnice': { name: 'Zicnice' },
  },
  'Relief in vode': {
    'plastnice': { name: 'Plastnice' },
    'vode': { name: 'Vode' },
  },
  'Gozdno gospodarstvo': {
    'sestoji': { name: 'Sestoji' },
    'odseki': { name: 'Odseki' },
    'revirji': { name: 'Revirji' },
    'gozdna-maska': { name: 'Gozdna maska' },
    'gge': { name: 'GGE' },
    'ggo': { name: 'GGO' },
  },
  'Zavarovana obmocja': {
    'gozdni-rezervati': { name: 'Gozdni rezervati' },
    'varovalni-gozdovi': { name: 'Varovalni gozdovi' },
    'natura-2000': { name: 'Natura 2000' },
    'zavarovana-obmocja': { name: 'Zavarovana obmocja' },
    'naravne-vrednote': { name: 'Naravne vrednote' },
    'ekolosko-obmocja': { name: 'Ekolosko pomembna obmocja' },
    'koridorji': { name: 'Ekoloski koridorji' },
    'ekocelice': { name: 'Ekocelice' },
    'habitatna-drevesa': { name: 'Habitatna drevesa' },
  },
  'Nevarnosti in skode': {
    'pozarna-ogrozenost': { name: 'Pozarna ogrozenost' },
    'gozdni-pozari': { name: 'Gozdni pozari' },
    'protipozarne-preseke': { name: 'Protipozarne preseke' },
    'vetrolom-2017': { name: 'Vetrolom 2017' },
    'vetrolom-2018': { name: 'Vetrolom 2018' },
    'zled-2014': { name: 'Zled 2014' },
    'podlubniki': { name: 'Podlubniki 2015-2019' },
    'krcitve': { name: 'Krcitve' },
  },
  'Funkcije gozda': {
    'lesna-proizvodnja': { name: 'Lesna proizvodnja' },
    'varovalna-funkcija': { name: 'Varovalna funkcija' },
    'rekreacija': { name: 'Rekreacija' },
  },
  'Posebno': {
    'lovisca': { name: 'Lovisca' },
  },
};

export const LAYERS = {
  // ============ BASE LAYERS ============
  'ortofoto': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:DOF25',
    format: 'image/jpeg',
    transparent: false,
    minZoom: 8,
  },
  'ortofoto-2023': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:DOF_2023',
    format: 'image/jpeg',
    transparent: false,
    minZoom: 8,
  },
  'ortofoto-2022': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:DOF_2022',
    format: 'image/jpeg',
    transparent: false,
    minZoom: 8,
  },
  'dof-ir': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:DOF_IR',
    format: 'image/jpeg',
    transparent: false,
    minZoom: 8,
  },
  'dmr': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:DMR',
    format: 'image/jpeg',
    transparent: false,
    minZoom: 8,
  },

  // GURS IPI maps. `minZoom` is the lowest zoom the proxy serves (default
  // 15); `base` layers skip the R2 cache.
  'dtk-50': {
    baseUrl: GURS_DTS,
    layers: 'SI.GURS.DK:DTK50',
    format: 'image/jpeg',
    transparent: false,
    base: true,
    minZoom: 8,
  },
  // TTN5/TTN10 draws only below 1 : 11 000, that is from zoom 16.
  'ttn': {
    baseUrl: GURS_DTS,
    layers: 'SI.GURS.DK:TTN5_TTN10',
    format: 'image/jpeg',
    transparent: false,
    base: true,
    minZoom: 16,
  },
  'lidar': {
    baseUrl: GURS_DTS,
    layers: 'SI.GURS.ZPDZ:LIDAR',
    format: 'image/jpeg',
    transparent: false,
    base: true,
    minZoom: 8,
  },

  // ============ GURS IPI OVERLAYS ============
  // DTM and cadastre layers draw only below 1 : 10 100 (zoom 16); contour
  // lines below 1 : 25 000 (zoom 14). `opacity` thins filled layers so the
  // base map shows through.
  'plastnice': {
    baseUrl: GURS_DTM,
    layers: 'SI.GURS.DTM:EL_PLASTNICE_L',
    format: 'image/png',
    transparent: true,
    minZoom: 14,
  },
  'vode': {
    baseUrl: GURS_DTM,
    layers: 'SI.GURS.DTM:HY_TEKOCEVODE_P,SI.GURS.DTM:HY_STOJECEVODE_P,SI.GURS.DTM:HY_TEKOCEVODE_L',
    styles: ',,',
    format: 'image/png',
    transparent: true,
    minZoom: 16,
    opacity: 0.6,
  },
  'elektrovodi': {
    baseUrl: GURS_DTM,
    layers: 'SI.GURS.DTM:US_ELEKTROVODI_L',
    format: 'image/png',
    transparent: true,
    minZoom: 16,
  },
  'zicnice': {
    baseUrl: GURS_DTM,
    layers: 'SI.GURS.DTM:TN_ZICNICE_L',
    format: 'image/png',
    transparent: true,
    // The service draws it only this close.
    minZoom: 16,
  },
  // ============ ADMINISTRATIVE ============
  'kataster': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:kn_parcele',
    styles: 'parcele',
    format: 'image/png',
    transparent: true,
  },
  'kataster-nazivi': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:kn_parcele',
    styles: 'parcele_nazivi',
    format: 'image/png',
    transparent: true,
  },
  'katastrske-obcine': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:kn_katastrske_obcine',
    format: 'image/png',
    transparent: true,
  },
  'katastrsk-obcine': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:kn_katastrske_obcine',
    format: 'image/png',
    transparent: true,
  },
  'obcine': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:rpe_obcine',
    format: 'image/png',
    transparent: true,
  },
  'upravne-enote': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:rpe_upravne_enote',
    format: 'image/png',
    transparent: true,
  },
  'statisticne-regije': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:rpe_statisticne_regije',
    format: 'image/png',
    transparent: true,
  },
  'naselja': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:rpe_naselja',
    format: 'image/png',
    transparent: true,
  },
  'hisne-stevilke': {
    baseUrl: GURS_KN,
    layers: 'SI.GURS.KN:HISNE_STEVILKE',
    format: 'image/png',
    transparent: true,
    // The service draws it only this close.
    minZoom: 17,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },
  'hisnestevilke': {
    baseUrl: GURS_KN,
    layers: 'SI.GURS.KN:HISNE_STEVILKE',
    format: 'image/png',
    transparent: true,
    // The service draws it only this close.
    minZoom: 17,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },
  'drzavna-meja': {
    // ZGS has no border line any more: its Slovenia mask is white outside
    // the country, so faded it shades everything across the border.
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:maska_slo',
    format: 'image/png',
    transparent: true,
    minZoom: 8,
    opacity: 0.45,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },

  // ============ INFRASTRUCTURE ============
  'gozdne-ceste': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gozdne_ceste',
    styles: 'gozdne_ceste',
    format: 'image/png',
    transparent: true,
  },
  'glavne-ceste': {
    // Public roads from the infrastructure cadastre: every category down
    // to javne poti, the same data /api/roads describes.
    baseUrl: GURS_KGI,
    layers: 'SI.GURS.KGI:LINIJE_CESTE_G',
    format: 'image/png',
    transparent: true,
    minZoom: 13,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },
  'zeleznice': {
    baseUrl: GURS_DTM,
    layers: 'SI.GURS.DTM:TN_ZELEZNICE_L',
    format: 'image/png',
    transparent: true,
    // The service draws it only this close.
    minZoom: 16,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },
  'planinske-poti': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gji_poti',
    format: 'image/png',
    transparent: true,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },

  // ============ FOREST MANAGEMENT ============
  'sestoji': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:sestoji',
    format: 'image/png',
    transparent: true,
  },
  'odseki': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:odseki_gozdni',
    format: 'image/png',
    transparent: true,
  },
  'odseki-gozdni': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:odseki_gozdni',
    format: 'image/png',
    transparent: true,
  },
  'revirji': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:revirji',
    format: 'image/png',
    transparent: true,
  },
  'gozdna-maska': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:DMK_2023_2025',
    format: 'image/png',
    transparent: true,
    // New source: keep its tiles apart from the old ones in R2.
    rev: 2,
  },
  'gge': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gge',
    format: 'image/png',
    transparent: true,
  },
  'ggo': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:ggo',
    format: 'image/png',
    transparent: true,
  },

  // ============ PROTECTED AREAS ============
  'gozdni-rezervati': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gozdni_rezervati',
    format: 'image/png',
    transparent: true,
  },
  'varovalni-gozdovi': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:varovalni_gozdovi',
    format: 'image/png',
    transparent: true,
  },
  'natura-2000': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:natura2000',
    format: 'image/png',
    transparent: true,
  },
  'zavarovana-obmocja': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:nv_zavarovana_obmocja_poligoni',
    format: 'image/png',
    transparent: true,
  },
  'naravne-vrednote': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:nv_naravne_vrednote_poligoni',
    format: 'image/png',
    transparent: true,
  },
  'ekolosko-obmocja': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:nv_epo_poligoni',
    format: 'image/png',
    transparent: true,
  },
  'koridorji': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:koridorji',
    format: 'image/png',
    transparent: true,
  },
  'ekocelice': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gozdni_sklad_ekocelice',
    format: 'image/png',
    transparent: true,
  },
  'habitatna-drevesa': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gozdni_sklad_habitatna_drevesa',
    format: 'image/png',
    transparent: true,
  },

  // ============ HAZARDS & DISASTERS ============
  'pozarna-ogrozenost': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:pozarna_ogrozenost',
    format: 'image/png',
    transparent: true,
  },
  'gozdni-pozari': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:gozdni_pozari',
    format: 'image/png',
    transparent: true,
  },
  'protipozarne-preseke': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:protipozarne_preseke',
    format: 'image/png',
    transparent: true,
  },
  'vetrolom-2017': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:vetrolom_2017',
    format: 'image/png',
    transparent: true,
  },
  'vetrolom-2018': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:vetrolom_2018',
    format: 'image/png',
    transparent: true,
  },
  'zled-2014': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:zled_2014',
    format: 'image/png',
    transparent: true,
  },
  'podlubniki': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:podlubniki_2015_2019',
    format: 'image/png',
    transparent: true,
  },
  'krcitve': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:krcitve',
    format: 'image/png',
    transparent: true,
  },

  // ============ FOREST FUNCTIONS ============
  'lesna-proizvodnja': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:on21_fun_lesnoproizvodna_p',
    format: 'image/png',
    transparent: true,
  },
  'varovalna-funkcija': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:on21_fun_varovalna_p',
    format: 'image/png',
    transparent: true,
  },
  'rekreacija': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:on21_fun_rekreacijska_p',
    format: 'image/png',
    transparent: true,
  },

  // ============ SPECIAL ============
  'lovisca': {
    baseUrl: GEOSERVER,
    layers: 'pregledovalnik:lovisca',
    format: 'image/png',
    transparent: true,
  }
};
