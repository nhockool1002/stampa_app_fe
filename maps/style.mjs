// Sinh 2 style Stampa (light = Giấy Hộ chiếu, dark = Night Atlas) cho dữ liệu Protomaps.
// Dùng: node style.mjs <URL gốc, VD https://stampa-maps.nhutnm.id.vn> <thư mục ra> <phiên bản dữ liệu>
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
const req = createRequire(new URL('./work/npm/package.json', import.meta.url));
const load = (n) => import(pathToFileURL(req.resolve(n)));
const { layers, namedFlavor } = await load('@protomaps/basemaps');
const spec = await load('@maplibre/maplibre-gl-style-spec');
const { convertFilter, validateStyleMin } = spec.convertFilter ? spec : spec.default;

const [base, out, version] = process.argv.slice(2);
const { archipelagos, approved_labels } = JSON.parse(readFileSync(new URL('./archipelagos.json', import.meta.url)));

// Màu lấy từ app/lib/core/tokens.dart
const palette = {
  light: { land: '#EDE6D6', water: '#DCE6E4', green: '#DDE0C6', green2: '#D3DABD', block: '#E5DCC8', sand: '#EFE3C4', build: '#DDD2BC', road: '#FBF8F1', roadEdge: '#D6CBB4', minor: '#F4EFE4', rail: '#C4BBA6', border: '#8E8A78', text: '#181C19', soft: '#5A625C', halo: '#F7F1E4', sea: '#5F7F80', island: '#1F4D36' },
  dark: { land: '#1A1D1B', water: '#101312', green: '#1C2620', green2: '#1D2B23', block: '#1F2320', sand: '#25251F', build: '#242925', road: '#343A35', roadEdge: '#141715', minor: '#272C28', rail: '#30352F', border: '#5C655E', text: '#D9DCD6', soft: '#9DA39E', halo: '#121412', sea: '#6C8280', island: '#E8E6DC' },
};

function flavor(name) {
  const c = palette[name], f = structuredClone(namedFlavor(name));
  for (const k of Object.keys(f)) {
    if (typeof f[k] !== 'string') continue;
    if (/_halo$/.test(k)) f[k] = c.halo;
    else if (/casing/.test(k)) f[k] = c.roadEdge;
    else if (/_(highway|major)$|^(highway|major|link)$|_link$/.test(k)) f[k] = c.road;
    else if (/minor|other|^pier$|runway/.test(k)) f[k] = c.minor;
    else if (/park|wood|scrub|zoo/.test(k)) f[k] = /_b$/.test(k) ? c.green2 : c.green;
    else if (/hospital|industrial|school|pedestrian|aerodrome|military|glacier/.test(k)) f[k] = c.block;
  }
  Object.assign(f, {
    background: c.water, earth: c.land, water: c.water, sand: c.sand, beach: c.sand, buildings: c.build, railway: c.rail, boundaries: c.border,
    roads_label_minor: c.soft, roads_label_major: c.soft, ocean_label: c.sea, subplace_label: c.soft, city_label: c.text, state_label: c.soft, country_label: c.soft,
    landcover: { grassland: c.green, barren: c.sand, urban_area: c.block, farmland: c.land, glacier: c.halo, scrub: c.green, forest: c.green2 },
  });
  const poi = name === 'light' ? '#1F4D36' : '#7FBF9A';
  for (const k of Object.keys(f.pois)) f.pois[k] = poi;
  return f;
}

// Tiếng Việt → tên gốc nếu là chữ Latin → tiếng Anh → tên gốc.
const label = ['coalesce', ['get', 'name:vi'], ['case', ['has', 'script'], ['coalesce', ['get', 'name:en'], ['get', 'name']], ['get', 'name']]];
const TRAVEL = ['beach', 'forest', 'marina', 'park', 'peak', 'zoo', 'garden', 'aerodrome', 'station', 'ferry_terminal', 'stadium', 'attraction', 'museum', 'theatre'];
const outside = archipelagos.map((a) => ['!', ['within', { type: 'Polygon', coordinates: [a.ring] }]]);
// Hai nguồn chồng nhau: thế giới (z0-6, phóng to khi zoom sâu) ở dưới, Việt Nam (z7-14) đè lên.
// Nhãn của nguồn thế giới tắt trong vùng chi tiết từ z7 để không lặp với nhãn của nguồn Việt Nam.
const detail = JSON.parse(readFileSync(new URL('./coverage.geojson', import.meta.url))).geometry;
const worldOnly = ['any', ['<', ['zoom'], 7], ['!', ['within', detail]]];
const points = (list) => ({ type: 'geojson', data: { type: 'FeatureCollection', features: list.map((a) => ({ type: 'Feature', properties: { name: a.name }, geometry: { type: 'Point', coordinates: a.label } })) } });

mkdirSync(`${out}/styles/v1`, { recursive: true });
for (const name of ['light', 'dark']) {
  const c = palette[name];
  const base0 = layers('stampa-vn', flavor(name), { lang: 'vi' }).filter((l) => l.id !== 'address_label');
  for (const l of base0) {
    if (l.filter) l.filter = convertFilter(l.filter);
    if (l.id === 'pois') l.filter = ['all', ['in', ['get', 'kind'], ['literal', TRAVEL]], ['>=', ['zoom'], ['+', ['get', 'min_zoom'], 0]]];
    // Lớp bảo vệ thứ hai cho Hoàng Sa, Trường Sa: dữ liệu đã sạch, style vẫn chặn.
    if (l.type === 'symbol' || l['source-layer'] === 'boundaries') l.filter = ['all', ...outside, ...(l.filter ? [l.filter] : [])];
    if (l.type === 'symbol' && JSON.stringify(l.layout['text-field'] ?? '').includes('name')) l.layout['text-field'] = label;
  }
  const world = base0.filter((l) => l.type !== 'background' && !(l.minzoom >= 7)).map((l) => ({
    ...structuredClone(l), id: `world_${l.id}`, source: 'stampa-world',
    ...(l.type === 'symbol' ? { filter: ['all', worldOnly, ...(l.filter ? [l.filter] : [])] } : {}),
  }));
  const sym = (l) => l.type === 'symbol';
  const list = [base0[0], ...world.filter((l) => !sym(l)), ...base0.slice(1).filter((l) => !sym(l)), ...world.filter(sym), ...base0.filter(sym)];
  const vector = (file) => ({ type: 'vector', url: `pmtiles://${base}/tiles/${version}/${file}.pmtiles`, attribution: 'Protomaps © OpenStreetMap' });
  const text = (id, source, size) => ({
    id, type: 'symbol', source,
    layout: { 'text-field': ['get', 'name'], 'text-font': ['Noto Sans Regular'], 'text-size': size, 'text-allow-overlap': true },
    paint: { 'text-color': c.island, 'text-halo-color': c.halo, 'text-halo-width': 1.4 },
  });
  const sources = {
    'stampa-world': vector('world'),
    'stampa-vn': vector('vn'),
    'stampa-vn-archipelagos': points(archipelagos),
  };
  if (approved_labels.length) { // danh sách tên đảo do PM duyệt
    sources['stampa-vn-islands'] = points(approved_labels);
    const l = text('stampa-vn-islands-label', 'stampa-vn-islands', ['interpolate', ['linear'], ['zoom'], 8, 10, 12, 13]);
    // Tên dày thì nhường nhau: "Đảo" trước, "Đá", "Cồn", "Bãi" sau; hiện dần khi phóng to.
    l.layout = { ...l.layout, 'text-allow-overlap': false, 'text-anchor': 'top', 'text-offset': [0, 0.5], 'text-padding': 4, 'symbol-sort-key': ['match', ['slice', ['get', 'name'], 0, 3], 'Đảo', 0, 1] };
    list.push({ ...l, minzoom: 8 });
  }
  // Lớp trên cùng được xếp chỗ trước: tên quần đảo luôn hiện, tên khác tránh ra.
  list.push(text('stampa-vn-archipelagos-label', 'stampa-vn-archipelagos', ['interpolate', ['linear'], ['zoom'], 3, 9, 6, 12, 10, 16]));
  const style = {
    version: 8, name: `Stampa ${name === 'light' ? 'Giấy Hộ chiếu' : 'Night Atlas'}`, metadata: { 'stampa:schema': 'protomaps-4', 'stampa:data': version },
    glyphs: `${base}/fonts/v1/{fontstack}/{range}.pbf`, sprite: `${base}/sprites/v1/${name}`, sources, layers: list,
  };
  const errors = validateStyleMin(style);
  if (errors.length) { console.error(errors.slice(0, 8).map((e) => e.message)); process.exit(1); }
  writeFileSync(`${out}/styles/v1/${name}.json`, JSON.stringify(style));
  console.log(name, list.length, 'lớp, fonts', [...new Set(JSON.stringify(list).match(/Noto Sans [A-Za-z0-9 ]+/g))]);
}
