// Perantara SIPADI di Cloudflare Workers untuk cuaca dan gambar panduan.
// Menyimpan kunci WeatherAPI dan Google Drive di sisi server, membatasi
// permintaan, dan hanya meneruskan koordinat kasar.
// Cara memasang: server/cuaca/README.md

import { BERANDA, PRIVASI } from './halaman.js';

const ASAL = 'https://api.weatherapi.com/v1';
const SIMPAN_DETIK = 600;

const jawab = (isi, status = 200) =>
  new Response(JSON.stringify(isi), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });

const bulat = (x) => (Math.round(x * 100) / 100).toFixed(2);

/** Koordinat di sekitar Indonesia, atau null. */
export function titik(url) {
  const [a, b] = [url.searchParams.get('lat'), url.searchParams.get('lon')];
  if (!a || !b) return null;
  const [lat, lon] = [Number(a), Number(b)];
  const sah = lat >= -12 && lat <= 7 && lon >= 94 && lon <= 142;
  return sah ? `${bulat(lat)},${bulat(lon)}` : null;
}

export function ringkasCuaca(j) {
  const k = j.current;
  return {
    tempat: j.location.name,
    kini: {
      waktu: k.last_updated_epoch,
      suhu: k.temp_c,
      terasa: k.feelslike_c,
      kode: k.condition.code,
      teks: k.condition.text,
      siang: k.is_day,
      lembap: k.humidity,
      hujan: k.precip_mm,
      angin: k.wind_kph,
    },
    hari: j.forecast.forecastday.map((h) => ({
      tanggal: h.date,
      kode: h.day.condition.code,
      teks: h.day.condition.text,
      maks: h.day.maxtemp_c,
      min: h.day.mintemp_c,
      peluang: Number(h.day.daily_chance_of_rain),
    })),
  };
}

const ARAH = {
  North: 'Utara', South: 'Selatan', West: 'Barat', East: 'Timur', Central: 'Tengah', Southeast: 'Tenggara',
};
const PULAU = { Java: 'Jawa', Sumatra: 'Sumatera' };

/** "Central Java" menjadi "Jawa Tengah". Nama lain dibiarkan. */
export function provinsi(nama) {
  const [, arah, pulau] = /^(North|South|West|East|Central|Southeast) (.+)$/.exec(nama ?? '') ?? [];
  return arah ? `${PULAU[pulau] ?? pulau} ${ARAH[arah]}` : nama || null;
}

export const ringkasWilayah = (j) => ({
  hasil: j
    .filter((w) => w.country === 'Indonesia')
    .map((w) => ({ nama: w.name, daerah: provinsi(w.region), lat: w.lat, lon: w.lon })),
});

async function ambil(jalur, isi, env) {
  const u = new URL(`${ASAL}/${jalur}.json`);
  for (const [k, v] of Object.entries({ ...isi, key: env.WEATHERAPI_KEY })) u.searchParams.set(k, v);
  const r = await fetch(u);
  // Pesan asli bisa memuat alamat berisi kunci, jadi hanya statusnya yang dicatat.
  if (!r.ok) throw new Error(`WeatherAPI ${r.status}`);
  return r.json();
}

const GAMBAR_MAKS = 5_000_000;
const JENIS_GAMBAR = /^image\/(jpeg|png|webp)$/;

/** Gambar panduan yang sudah dibuka lewat tautan oleh admin. */
async function gambar(id, kunci, env, ctx) {
  const alamat = `https://sipadi.internal/gambar/${id}?kunci=${kunci}`;
  const ada = await caches.default.match(alamat);
  if (ada) return ada;
  const r = await fetch(`https://www.googleapis.com/drive/v3/files/${id}?alt=media&key=${env.DRIVE_KEY}`, {
    headers: kunci ? { 'x-goog-drive-resource-keys': `${id}/${kunci}` } : {},
  });
  if (r.status === 404) return jawab({ galat: 'gambar' }, 404);
  const jenis = r.headers.get('content-type') ?? '';
  const besar = Number(r.headers.get('content-length') ?? 0);
  if (!r.ok || !JENIS_GAMBAR.test(jenis) || besar > GAMBAR_MAKS) {
    console.error(`Drive ${r.status} ${jenis} ${besar}`);
    return jawab({ galat: 'layanan' }, 503);
  }
  const isi = await r.arrayBuffer();
  if (isi.byteLength > GAMBAR_MAKS) return jawab({ galat: 'layanan' }, 503);
  const hasil = new Response(isi, {
    headers: {
      'content-type': jenis,
      'cache-control': 'public, max-age=86400',
      'x-content-type-options': 'nosniff',
    },
  });
  ctx.waitUntil(caches.default.put(alamat, hasil.clone()));
  return hasil;
}

export default {
  async fetch(minta, env, ctx) {
    const url = new URL(minta.url);
    if (minta.method !== 'GET') return jawab({ galat: 'metode' }, 405);

    const halaman = { '/': BERANDA, '/privasi': PRIVASI }[url.pathname];
    if (halaman) return new Response(halaman, { headers: { 'content-type': 'text/html; charset=utf-8' } });

    let kunci, kerja;
    const [, id] = /^\/gambar\/([\w-]{10,100})$/.exec(url.pathname) ?? [];
    const kunciGambar = url.searchParams.get('kunci') ?? '';
    if (id) {
      if (!/^[\w-]{0,100}$/.test(kunciGambar)) return jawab({ galat: 'gambar' }, 400);
    } else if (url.pathname === '/cuaca') {
      const q = titik(url);
      if (!q) return jawab({ galat: 'lokasi' }, 400);
      kunci = `cuaca?q=${q}`;
      kerja = async () => ringkasCuaca(await ambil('forecast', { q, days: '3' }, env));
    } else if (url.pathname === '/wilayah') {
      const q = (url.searchParams.get('cari') ?? '').trim().toLowerCase();
      if (q.length < 3 || q.length > 60) return jawab({ galat: 'cari' }, 400);
      kunci = `wilayah?q=${encodeURIComponent(q)}`;
      kerja = async () => ringkasWilayah(await ambil('search', { q }, env));
    } else {
      return jawab({ galat: 'jalur' }, 404);
    }

    if (env.PEMBATAS) {
      const ip = minta.headers.get('cf-connecting-ip') ?? 'tanpa-ip';
      if (!(await env.PEMBATAS.limit({ key: ip })).success) return jawab({ galat: 'batas' }, 429);
    }

    if (id) return gambar(id, kunciGambar, env, ctx);

    const cache = caches.default;
    const alamat = `https://sipadi.internal/${kunci}`;
    const kini = Math.floor(Date.now() / 1000);
    const ada = await cache.match(alamat);
    if (ada) {
      const { diambil, ...isi } = await ada.json();
      return jawab({ umur: Math.max(0, kini - diambil), ...isi });
    }
    try {
      const isi = await kerja();
      const simpan = jawab({ diambil: kini, ...isi });
      simpan.headers.set('cache-control', `max-age=${SIMPAN_DETIK}`);
      ctx.waitUntil(cache.put(alamat, simpan));
      return jawab({ umur: 0, ...isi });
    } catch (e) {
      console.error(e.message);
      return jawab({ galat: 'layanan' }, 503);
    }
  },
};
