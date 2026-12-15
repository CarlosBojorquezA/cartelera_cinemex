// API REST mínima (sin dependencias) para la app Cartelera Cinemex.
// Uso: TMDB_API_KEY=xxxx PORT=8080 node server.js
const http = require('node:http');
const catalog = require('./catalog');

const PORT = Number(process.env.PORT) || 8080;
const MAX_BODY = 10 * 1024;

function send(res, status, body) {
  res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8' });
  res.end(JSON.stringify(body));
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > MAX_BODY) reject(new Error('too_large'));
    });
    req.on('end', () => {
      try {
        resolve(JSON.parse(raw || '{}'));
      } catch (e) {
        reject(e);
      }
    });
  });
}

async function route(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const parts = url.pathname.split('/').filter(Boolean); // ['api', ...]
  if (parts[0] !== 'api') return send(res, 404, { error: 'No encontrado.' });
  const [, a, b, c] = parts;

  if (req.method === 'GET' && a === 'health') return send(res, 200, { ok: true, tmdb: Boolean(process.env.TMDB_API_KEY) });
  if (req.method === 'GET' && a === 'cinemas' && !b) return send(res, 200, catalog.CINEMAS);
  if (req.method === 'GET' && a === 'movies' && !b) return send(res, 200, await catalog.nowPlaying());
  if (req.method === 'GET' && a === 'upcoming' && !b) return send(res, 200, await catalog.upcoming());

  if (req.method === 'GET' && a === 'movies' && /^\d+$/.test(b || '')) {
    const id = Number(b);
    if (!c) {
      const detail = await catalog.movieDetail(id);
      return detail ? send(res, 200, detail) : send(res, 404, { error: 'Película no encontrada.' });
    }
    if (c === 'showtimes') {
      const ids = (url.searchParams.get('cinemaIds') || '').split(',').filter(Boolean);
      return send(res, 200, await catalog.showtimesForMovie(id, ids));
    }
  }

  if (req.method === 'GET' && a === 'showtimes' && b && c === 'seats') return send(res, 200, catalog.seatMap(b));

  if (req.method === 'POST' && a === 'reservations' && !b) {
    let body;
    try {
      body = await readJson(req);
    } catch {
      return send(res, 400, { error: 'Solicitud inválida.' });
    }
    const result = catalog.reserve(body);
    return result.error ? send(res, 409, { error: result.error }) : send(res, 201, result.reservation);
  }

  return send(res, 404, { error: 'No encontrado.' });
}

const server = http.createServer((req, res) => {
  route(req, res).catch((err) => {
    console.error(err);
    send(res, 502, { error: 'No se pudo obtener la información de películas.' });
  });
});

if (require.main === module) {
  server.listen(PORT, () => console.log(`API en http://localhost:${PORT}/api (TMDB: ${process.env.TMDB_API_KEY ? 'sí' : 'no, datos simulados'})`));
}

module.exports = server;
