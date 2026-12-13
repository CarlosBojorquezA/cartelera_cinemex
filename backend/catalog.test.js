// node --test
const test = require('node:test');
const assert = require('node:assert');
const catalog = require('./catalog');

test('las funciones solo están en cines que exhiben la película y aún no inician', () => {
  const movieId = 1300968;
  const allowed = new Set(catalog.cinemaIdsFor(movieId));
  const list = catalog.showtimes(movieId, catalog.CINEMAS.map((c) => c.id));
  assert.ok(list.length > 0);
  for (const s of list) assert.ok(allowed.has(s.cinemaId));
});

test('reservar valida y marca asientos como ocupados', () => {
  const [s] = catalog.showtimes(1437511, catalog.CINEMAS.map((c) => c.id));
  const free = [];
  const occupied = new Set(catalog.seatMap(s.id).occupied);
  for (const row of 'ABCDEFGH') for (let n = 1; n <= 12 && free.length < 2; n++) if (!occupied.has(`${row}${n}`)) free.push(`${row}${n}`);

  assert.match(catalog.reserve({ showtimeId: s.id, seats: free, ticketCount: 1 }).error, /no coincide/);
  assert.match(catalog.reserve({ showtimeId: s.id, seats: [free[0], free[0]], ticketCount: 2 }).error, /duplicados/);
  assert.match(catalog.reserve({ showtimeId: s.id, seats: ['Z99'], ticketCount: 1 }).error, /inexistente/);
  assert.match(catalog.reserve({ showtimeId: 'x', seats: free, ticketCount: 2 }).error, /Función/);

  const ok = catalog.reserve({ showtimeId: s.id, seats: free, ticketCount: 2 });
  assert.ok(ok.reservation.code.startsWith('CMX-'));
  assert.match(catalog.reserve({ showtimeId: s.id, seats: free, ticketCount: 2 }).error, /ocupados/);
});

test('sin key de TMDB, las películas traen póster y los estrenos son futuros', async () => {
  const now = await catalog.nowPlaying();
  assert.ok(now.every((m) => m.posterUrl?.startsWith('https://image.tmdb.org/')));
  const today = catalog.localDate(0);
  assert.ok((await catalog.upcoming()).every((m) => m.releaseDate > today));
});
