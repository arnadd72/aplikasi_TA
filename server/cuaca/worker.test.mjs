// node --test server/cuaca/worker.test.mjs
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { beforeEach, test } from 'node:test';

import worker, { provinsi } from './worker.js';

const asli = {
  location: { name: 'Sokaraja', country: 'Indonesia' },
  current: {
    last_updated_epoch: 1798767000, temp_c: 27.2, feelslike_c: 30.1, is_day: 1,
    condition: { code: 1006, text: 'Cloudy' }, humidity: 78, precip_mm: 5.1, wind_kph: 8.3,
  },
  forecast: {
    forecastday: [1, 2, 3].map((d) => ({
      date: `2027-01-0${d}`,
      day: { condition: { code: 1183, text: 'Light rain' }, maxtemp_c: 30, mintemp_c: 23, daily_chance_of_rain: '70' },
    })),
  },
};

let diminta, kepala, balasan, isiCache;
const env = { WEATHERAPI_KEY: 'rahasia' };
const ctx = { waitUntil: () => {} };
const buka = (jalur, e = env, opsi) => worker.fetch(new Request(`https://x.dev${jalur}`, opsi), e, ctx);

beforeEach(() => {
  diminta = [];
  kepala = [];
  isiCache = new Map();
  balasan = () => Response.json(asli);
  globalThis.fetch = async (u, o) => (diminta.push(new URL(u)), kepala.push(o?.headers), balasan());
  globalThis.caches = {
    default: {
      match: async (k) => isiCache.get(k)?.clone(),
      put: async (k, r) => void isiCache.set(k, r.clone()),
    },
  };
});

test('cuaca diringkas, koordinat dibulatkan, kunci tidak ikut keluar', async () => {
  const r = await buka('/cuaca?lat=-7.45678&lon=109.28912');
  const teks = await r.text();
  const j = JSON.parse(teks);
  assert.equal(r.status, 200);
  assert.deepEqual([j.umur, j.tempat, j.kini.suhu, j.hari.length, j.hari[0].peluang], [0, 'Sokaraja', 27.2, 3, 70]);
  assert.equal(diminta[0].searchParams.get('q'), '-7.46,109.29');
  assert.ok(!teks.includes('rahasia'));
});

test('permintaan kedua memakai cache dan menyebut umurnya', async () => {
  const jam = Date.now;
  try {
    Date.now = () => 1_000_000_000;
    await buka('/cuaca?lat=-7.46&lon=109.29');
    Date.now = () => 1_000_300_000;
    const j = await (await buka('/cuaca?lat=-7.4601&lon=109.2899')).json();
    assert.deepEqual([j.umur, diminta.length, 'diambil' in j], [300, 1, false]);
  } finally {
    Date.now = jam;
  }
});

test('lokasi kosong, rusak, atau di luar Indonesia ditolak tanpa memakai kuota', async () => {
  for (const q of ['', '?lat=&lon=', '?lat=abc&lon=1', '?lat=51.5&lon=0.1']) {
    assert.equal((await buka(`/cuaca${q}`)).status, 400, q);
  }
  assert.equal(diminta.length, 0);
});

test('pencarian hanya memuat wilayah Indonesia', async () => {
  balasan = () => Response.json([
    { name: 'Sokaraja', region: 'Central Java', country: 'Indonesia', lat: -7.46, lon: 109.29 },
    { name: 'Soka', region: '', country: 'Japan', lat: 35, lon: 139 },
  ]);
  const j = await (await buka('/wilayah?cari=Soka')).json();
  assert.deepEqual(j.hasil, [{ nama: 'Sokaraja', daerah: 'Jawa Tengah', lat: -7.46, lon: 109.29 }]);
  assert.equal((await buka('/wilayah?cari=so')).status, 400);
});

test('nama provinsi', () => {
  assert.deepEqual(['West Sumatra', 'South Kalimantan', 'Bali', ''].map(provinsi),
    ['Sumatera Barat', 'Kalimantan Selatan', 'Bali', null]);
});

test('kuota habis menjadi 503 dan tidak disimpan', async () => {
  const catat = console.error;
  console.error = () => {};
  balasan = () => new Response('{}', { status: 403 });
  assert.equal((await buka('/cuaca?lat=-7&lon=109')).status, 503);
  console.error = catat;
  assert.equal(isiCache.size, 0);
});

test('pembatas, metode, dan jalur lain', async () => {
  const e = { ...env, PEMBATAS: { limit: async () => ({ success: false }) } };
  assert.equal((await buka('/cuaca?lat=-7&lon=109', e)).status, 429);
  assert.equal((await buka('/cuaca?lat=-7&lon=109', env, { method: 'POST' })).status, 405);
  assert.equal((await buka('/lain')).status, 404);
});

const gambar = (isi = 'jpg', jenis = 'image/jpeg') => () =>
  new Response(isi, { headers: { 'content-type': jenis, 'content-length': String(isi.length) } });
const ID = 'berkas_Drive-123';
const envGambar = { DRIVE_KEY: 'rahasia-drive' };

test('gambar panduan diteruskan utuh, kunci hanya ke Google, lalu memakai cache', async () => {
  balasan = gambar('isi-foto');
  for (let i = 0; i < 2; i++) {
    const r = await buka(`/gambar/${ID}?kunci=0-AbC_1`, envGambar);
    assert.deepEqual([r.status, r.headers.get('content-type'), await r.text()], [200, 'image/jpeg', 'isi-foto']);
    assert.equal(r.headers.get('x-content-type-options'), 'nosniff');
  }
  assert.equal(diminta.length, 1);
  assert.equal(diminta[0].href, `https://www.googleapis.com/drive/v3/files/${ID}?alt=media&key=rahasia-drive`);
  assert.equal(kepala[0]['x-goog-drive-resource-keys'], `${ID}/0-AbC_1`);
});

test('alamat gambar yang aneh ditolak tanpa memakai kuota', async () => {
  for (const j of ['/gambar/', '/gambar/pendek', '/gambar/../../x', `/gambar/${ID}/lain`, `/gambar/${ID}?kunci=a,b/c`]) {
    assert.ok([400, 404].includes((await buka(j, envGambar)).status), j);
  }
  assert.equal(diminta.length, 0);
});

test('bukan gambar, terlalu besar, atau tidak ada: ditolak dan tidak disimpan', async () => {
  const catat = console.error;
  console.error = () => {};
  const besar = () => new Response('x', { headers: { 'content-type': 'image/jpeg', 'content-length': '9000000' } });
  for (const [b, status] of [
    [gambar('<html>', 'text/html'), 503],
    [gambar('<svg>', 'image/svg+xml'), 503],
    [besar, 503],
    [() => new Response('{}', { status: 404 }), 404],
    [() => new Response('{}', { status: 403 }), 503],
  ]) {
    balasan = b;
    assert.equal((await buka(`/gambar/${ID}`, envGambar)).status, status);
  }
  console.error = catat;
  assert.equal(isiCache.size, 0);
});

// Google meminta beranda dan kebijakan privasi yang bisa dibuka siapa pun.
test('beranda terbuka dan menaut ke kebijakan privasi', async () => {
  const r = await buka('/');
  const teks = await r.text();
  assert.equal(r.status, 200);
  assert.match(r.headers.get('content-type'), /^text\/html/);
  assert.ok(teks.includes('SIPADI') && teks.includes('href="/privasi"'));
  assert.equal(diminta.length, 0);
});

test('halaman privasi memuat seluruh isi docs/KEBIJAKAN_PRIVASI.md', async () => {
  const r = await buka('/privasi');
  assert.equal(r.status, 200);
  const halaman = (await r.text()).replace(/<[^>]+>/g, ' ').replace(/&quot;/g, '"').replace(/\s+/g, '');
  const naskah = readFileSync(new URL('../../docs/KEBIJAKAN_PRIVASI.md', import.meta.url), 'utf8');
  for (const baris of naskah.split(/\r?\n/)) {
    const isi = baris.replace(/^#+ |^- |\*\*|`/g, '');
    if (!isi || /^\|[-| ]+\|$/.test(isi)) continue;
    for (const bagian of isi.split('|')) {
      assert.ok(halaman.includes(bagian.replace(/\s+/g, '')), `hilang: ${bagian}`);
    }
  }
});
