// Lógica del catálogo: cines, funciones y asientos simulados + películas
// reales desde TMDB (si hay TMDB_API_KEY) o simuladas como respaldo.

const TIME_ZONE = process.env.TZ_NAME || 'America/Mazatlan';
const TMDB_KEY = process.env.TMDB_API_KEY || '';
const TMDB_BASE = 'https://api.themoviedb.org/3';
const IMG_BASE = 'https://image.tmdb.org/t/p/w500';

const ROWS = 'ABCDEFGH'.split('');
const SEATS_PER_ROW = 12;
const SHOW_TIMES = ['12:30', '15:00', '17:45', '20:15', '22:30'];
const FORMATS = ['2D', '2D', '3D', 'IMAX'];

// Coordenadas aproximadas por ciudad; los cines son simulados.
const CINEMAS = [
  { id: 'cul-forum', name: 'Cinemex Forum Culiacán', city: 'Culiacán', lat: 24.8069, lng: -107.3940 },
  { id: 'cul-centro', name: 'Cinemex Culiacán Centro', city: 'Culiacán', lat: 24.7994, lng: -107.3879 },
  { id: 'maz-gran', name: 'Cinemex Gran Plaza Mazatlán', city: 'Mazatlán', lat: 23.2494, lng: -106.4111 },
  { id: 'mochis', name: 'Cinemex Los Mochis', city: 'Los Mochis', lat: 25.7904, lng: -108.9859 },
  { id: 'cdmx-reforma', name: 'Cinemex Reforma', city: 'Ciudad de México', lat: 19.4270, lng: -99.1676 },
  { id: 'cdmx-coyoacan', name: 'Cinemex Coyoacán', city: 'Ciudad de México', lat: 19.3467, lng: -99.1617 },
  { id: 'gdl-centro', name: 'Cinemex Guadalajara Centro', city: 'Guadalajara', lat: 20.6597, lng: -103.3496 },
  { id: 'mty-valle', name: 'Cinemex Monterrey Valle', city: 'Monterrey', lat: 25.6514, lng: -100.3550 },
];

// Hash determinista: las mismas entradas dan los mismos datos simulados.
function hash(text) {
  let h = 2166136261;
  for (const ch of text) {
    h ^= ch.charCodeAt(0);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

function localDate(offsetDays = 0, now = new Date()) {
  const d = new Date(now.getTime() + offsetDays * 86400000);
  return d.toLocaleDateString('en-CA', { timeZone: TIME_ZONE }); // YYYY-MM-DD
}

function localNow(now = new Date()) {
  const time = now.toLocaleTimeString('en-GB', { timeZone: TIME_ZONE, hour: '2-digit', minute: '2-digit' });
  return `${localDate(0, now)}T${time}`;
}

function cinemaIdsFor(movieId) {
  const ids = CINEMAS.filter((c) => hash(`${movieId}|${c.id}`) % 4 !== 0).map((c) => c.id);
  return ids.length ? ids : [CINEMAS[0].id];
}

// ---------- Películas: TMDB con caché, o simuladas ----------

// Respaldo sin TMDB_API_KEY: cartelera real tomada de themoviedb.org
// (diciembre 2026). Los pósters se enlazan al servidor público de imágenes de
// TMDB; no se guardan en el repositorio.
// shortcut: lista fija que envejece; con TMDB_API_KEY se usa la cartelera en vivo.
const MOCK_NOW = [
  { id: 1300968, title: 'Los juegos del hambre: Amanecer en la cosecha', originalTitle: 'The Hunger Games: Sunrise on the Reaping', poster: '8K4lZ5oepk3kArMWfQuqSegxSRe.jpg', runtime: 159, trailerKey: 'Mk-IAUhX4IQ', overview: 'Ambientada décadas antes de los eventos liderados por Katniss y Peeta, la historia sigue a Haymitch Abernathy, el enigmático ganador del 50° Torneo de Los juegos del hambre, en una versión más brutal y decisiva de la competencia.' },
  { id: 1437511, title: 'Cómo robar un banco', originalTitle: 'How to Rob a Bank', poster: 'iHqjtNxzLmfWei4poUdckHmsBBz.jpg', runtime: 122, trailerKey: '-TpX_TMQTWw', overview: 'Una banda de ladrones expertos en redes sociales transmite en vivo sus audaces robos bancarios, sin darse cuenta de que su fama viral los ha puesto en la mira de un veterano agente del FBI y una brillante ingeniera de software.' },
  { id: 1538497, title: 'Hechizo: Bienvenidos a Hexe', originalTitle: 'Hexed', poster: 'tTt3P9jEL3VmQ6DKhq04AhlADYz.jpg', runtime: 103, trailerKey: '9ke5KSOUl-U', overview: 'Billie, una adolescente impulsiva, descubre que posee poderes mágicos secretos que la llevan a Hexe, un vasto reino de brujas, donde junto a su madre desvela secretos familiares.' },
  { id: 858035, title: 'Klara y el sol', originalTitle: 'Klara and the Sun', poster: '5bHjVU75RMNAbfYRZidFwuDjniD.jpg', runtime: 116, trailerKey: 'SMcvAjqvme4', overview: 'Klara, una amiga artificial que solo desea encontrar el hogar perfecto, conoce a Josie; su inocencia y lealtad comienzan a sanar a una familia marcada por grandes pérdidas.' },
  { id: 1381071, title: 'Godzilla Minus Zero', originalTitle: 'Godzilla Minus Zero', poster: 'PqwtogA5wRRkboXSQQNuxtXwoy.jpg', runtime: 135, trailerKey: 'TMD8JTe3Q4w', overview: 'Dos años después de que Godzilla sumiera a Japón en la ruina, cuando el país por fin recupera su vida cotidiana, una nueva amenaza irrumpe y aplasta la esperanza en un instante.' },
  { id: 1078446, title: 'Noche sin paz 2', originalTitle: 'Violent Night 2', poster: 'nSyUjEmIcsuL82Ki0uBSBVM7e1V.jpg', runtime: 110, trailerKey: 'FmM2giDwLAE', overview: 'Sin su magia, Santa debe enfrentarse a los matones que amenazan un centro comercial y pedir refuerzos a la única persona con la que ningún villano quiere meterse: la señora Claus.' },
  { id: 1117898, title: 'El gato con sombrero', originalTitle: 'The Cat in the Hat', poster: '5rS3PbnARmbbL3LiLhEX3Tr0l6k.jpg', runtime: 108, trailerKey: 'O64eGC9l9Ig', overview: 'Un astuto gato lleva el caos con sus travesuras a la vida de un par de hermanos que lidian con su mudanza a una nueva ciudad.' },
];

const MOCK_UPCOMING = [
  { id: 1003596, title: 'Avengers: Doomsday', originalTitle: 'Avengers: Doomsday', releaseDate: '2026-12-16', poster: '7WU8xhLhiCYuRB2VcBnUMvo6kST.jpg', runtime: 165, trailerKey: 'ygcH16d4v2w', overview: 'Los queridos héroes de tres universos distintos se ven arrastrados hacia una colisión mortal donde enfrentarán una amenaza existencial como ninguna otra que hayan encontrado.' },
  { id: 1170608, title: 'Duna: Parte tres', originalTitle: 'Dune: Part Three', releaseDate: '2026-12-17', poster: 'qvbjgZjq4DPNHX2LGaXO6wGrchm.jpg', runtime: 150, trailerKey: 'Bv3Odij90K4', overview: 'Como emperador, Paul Atreides se enfrenta a las consecuencias de su ascenso al poder, mientras conspiraciones políticas y una guerra santa que abarca toda la galaxia amenazan el futuro que solo él puede prever.' },
  { id: 1260649, title: 'Jumanji: En el mundo real', originalTitle: 'Jumanji: Open World', releaseDate: '2026-12-25', poster: 'r4C2q6ejnjGmi55WEZtHSFqwFE.jpg', runtime: 121, trailerKey: 'iizTYuNtoSY', overview: 'El juego ha roto los límites de la consola para desatar el caos en nuestro propio mundo, y los héroes de Jumanji tendrán que jugar la partida aquí.' },
  { id: 1300926, title: 'Angry Birds 3: La Película', originalTitle: 'The Angry Birds Movie 3', releaseDate: '2026-12-31', poster: 'Ac6pEfyqB2Aqvw5VQ2gYwESWHNz.jpg', runtime: 96, trailerKey: 'qI_JqLRJh74', overview: 'Un Angry Bird se enfrentará al mayor reto de su vida, la paternidad... y, de paso, salvará el mundo.' },
];

function mockUpcoming() {
  const today = localDate(0);
  return MOCK_UPCOMING.filter((m) => m.releaseDate > today).map((m) => ({
    id: m.id,
    title: m.title,
    releaseDate: m.releaseDate,
    posterUrl: img('/' + m.poster),
  }));
}

const cache = new Map();
const CACHE_MS = 30 * 60 * 1000;

async function tmdb(path, params = {}) {
  const url = new URL(TMDB_BASE + path);
  url.searchParams.set('api_key', TMDB_KEY);
  for (const [k, v] of Object.entries(params)) url.searchParams.set(k, v);
  const key = url.toString();
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < CACHE_MS) return hit.data;
  const res = await fetch(url);
  if (!res.ok) throw new Error(`TMDB ${res.status} en ${path}`);
  const data = await res.json();
  cache.set(key, { at: Date.now(), data });
  return data;
}

const img = (path) => (path ? IMG_BASE + path : null);

async function nowPlaying() {
  if (!TMDB_KEY) {
    return MOCK_NOW.map((m) => ({ id: m.id, title: m.title, posterUrl: img('/' + m.poster), cinemaIds: cinemaIdsFor(m.id) }));
  }
  const data = await tmdb('/movie/now_playing', { language: 'es-MX', region: 'MX', page: '1' });
  return data.results.map((m) => ({
    id: m.id,
    title: m.title,
    posterUrl: img(m.poster_path),
    cinemaIds: cinemaIdsFor(m.id),
  }));
}

async function movieDetail(id) {
  if (!TMDB_KEY) {
    const m = [...MOCK_NOW, ...MOCK_UPCOMING].find((x) => x.id === id);
    if (!m) return null;
    return { id, title: m.title, englishTitle: m.originalTitle, overview: m.overview, posterUrl: img('/' + m.poster), backdropUrl: null, trailerYoutubeKey: m.trailerKey, releaseDate: m.releaseDate || null, runtimeMinutes: m.runtime };
  }
  let es;
  try {
    es = await tmdb(`/movie/${id}`, { language: 'es-MX', append_to_response: 'videos', include_video_language: 'es,en' });
  } catch (e) {
    if (String(e.message).includes('TMDB 404')) return null;
    throw e;
  }
  const en = await tmdb(`/movie/${id}`, { language: 'en-US' });
  const videos = (es.videos?.results || []).filter((v) => v.site === 'YouTube');
  const trailer = videos.find((v) => v.type === 'Trailer') || videos[0];
  return {
    id,
    title: es.title,
    englishTitle: en.title,
    overview: es.overview || en.overview || '',
    posterUrl: img(es.poster_path),
    backdropUrl: es.backdrop_path ? 'https://image.tmdb.org/t/p/w780' + es.backdrop_path : null,
    trailerYoutubeKey: trailer ? trailer.key : null,
    releaseDate: es.release_date || null,
    runtimeMinutes: es.runtime || null,
  };
}

async function upcoming() {
  if (!TMDB_KEY) return mockUpcoming();
  const today = localDate(0);
  const data = await tmdb('/movie/upcoming', { language: 'es-MX', region: 'MX', page: '1' });
  return data.results
    .filter((m) => m.release_date && m.release_date > today)
    .sort((a, b) => a.release_date.localeCompare(b.release_date))
    .map((m) => ({ id: m.id, title: m.title, posterUrl: img(m.poster_path), releaseDate: m.release_date }));
}

// ---------- Funciones y asientos (simulados) ----------

// Solo hay funciones para películas en cartelera (un estreno aún no tiene).
async function showtimesForMovie(movieId, cinemaIds) {
  const playing = (await nowPlaying()).some((m) => m.id === movieId);
  return playing ? showtimes(movieId, cinemaIds) : [];
}

function showtimes(movieId, cinemaIds, now = new Date()) {
  const allowed = new Set(cinemaIdsFor(movieId));
  const current = localNow(now);
  const result = [];
  for (let day = 0; day < 3; day++) {
    const date = localDate(day, now);
    for (const cinemaId of cinemaIds) {
      if (!allowed.has(cinemaId)) continue;
      SHOW_TIMES.forEach((time, i) => {
        const seed = hash(`${movieId}|${cinemaId}|${date}|${time}`);
        if (seed % 3 === 0 && i !== 0) return; // no todas las horas en todos los cines
        const startsAt = `${date}T${time}`;
        if (startsAt <= current) return; // funciones que ya iniciaron
        result.push({
          id: `${movieId}_${cinemaId}_${date}_${time.replace(':', '')}`,
          movieId,
          cinemaId,
          startsAt: `${startsAt}:00`,
          format: FORMATS[seed % FORMATS.length],
        });
      });
    }
  }
  return result.sort((a, b) => a.startsAt.localeCompare(b.startsAt));
}

const SHOWTIME_ID = /^(\d+)_([a-z-]+)_(\d{4}-\d{2}-\d{2})_(\d{4})$/;
const booked = new Map(); // showtimeId -> Set(seat). shortcut: en memoria, se pierde al reiniciar; usar BD si se necesita persistencia.

function isValidShowtimeId(id) {
  const m = SHOWTIME_ID.exec(id);
  return Boolean(m && CINEMAS.some((c) => c.id === m[2]));
}

function seatMap(showtimeId) {
  const occupied = new Set(booked.get(showtimeId) || []);
  for (const row of ROWS) {
    for (let n = 1; n <= SEATS_PER_ROW; n++) {
      if (hash(`${showtimeId}|${row}${n}`) % 100 < 22) occupied.add(`${row}${n}`);
    }
  }
  return { rows: ROWS, seatsPerRow: SEATS_PER_ROW, occupied: [...occupied].sort() };
}

function isSeat(code) {
  const m = /^([A-Z])(\d{1,2})$/.exec(code);
  return Boolean(m && ROWS.includes(m[1]) && Number(m[2]) >= 1 && Number(m[2]) <= SEATS_PER_ROW);
}

// Devuelve { error } o { reservation }.
function reserve({ showtimeId, seats, ticketCount }) {
  if (typeof showtimeId !== 'string' || !isValidShowtimeId(showtimeId)) return { error: 'Función inválida.' };
  if (!Array.isArray(seats) || seats.length === 0) return { error: 'Selecciona al menos un asiento.' };
  if (!Number.isInteger(ticketCount) || ticketCount !== seats.length) return { error: 'El número de boletos no coincide con los asientos.' };
  if (new Set(seats).size !== seats.length) return { error: 'Hay asientos duplicados.' };
  if (!seats.every((s) => typeof s === 'string' && isSeat(s))) return { error: 'Asiento inexistente.' };
  const occupied = new Set(seatMap(showtimeId).occupied);
  const taken = seats.filter((s) => occupied.has(s));
  if (taken.length) return { error: `Asientos ocupados: ${taken.join(', ')}.` };
  const set = booked.get(showtimeId) || new Set();
  seats.forEach((s) => set.add(s));
  booked.set(showtimeId, set);
  const code = 'CMX-' + hash(`${showtimeId}|${seats.join(',')}|${Date.now()}`).toString(36).toUpperCase();
  return { reservation: { code, showtimeId, seats } };
}

module.exports = { CINEMAS, cinemaIdsFor, nowPlaying, movieDetail, upcoming, showtimes, showtimesForMovie, seatMap, reserve, localDate };
