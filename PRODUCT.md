# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Público general que va al cine en México. Revisa la cartelera de los cines
cercanos, elige función y asiento, y aparta estrenos que le interesan. La usa
tanto planeando con calma en casa como en el momento, ya en la plaza o en el
cine, a veces con poca luz y con prisa. (El proyecto es académico y el profesor
lo evalúa en su teléfono como si fuera este usuario.)

## Product Purpose

Consultar desde el celular la cartelera de los cines más cercanos, ver detalle
de cada película (título en inglés, sinopsis, tráiler), horarios por cine,
simular la compra de boletos con selección de asientos y tipo de boleto, y
recibir un aviso un día antes del estreno de películas guardadas.

## Operating Context

App Flutter Android con backend Node propio. Películas desde TMDB (región MX);
cines, funciones, asientos y compras simulados. Ubicación por GPS, con
Culiacán como respaldo.

## Capabilities and Constraints

- Compra simulada: no hay cobro real y debe decirse así.
- Precios por tipo de boleto (adulto, niño, adulto mayor, estudiante) y formato
  (2D, 3D, IMAX).
- Sin key de TMDB no hay pósters ni tráileres: la UI debe verse bien con
  marcadores de posición.

## Brand Commitments

- Temática de cine inspirada en Cinemex sin copiar su marca: no usar su
  logotipo, tipografía ni identidad gráfica. El nombre "Cartelera Cinemex"
  viene del enunciado del proyecto.
- Nada extravagante (pedido explícito del usuario).

## Evidence on Hand

Sin assets de marca propios. No hay testimonios, precios reales ni datos de
Cinemex; los precios y cines son simulados.

## Product Principles

1. Encontrar función y asiento en pocos toques, también con prisa.
2. Honestidad: lo simulado se dice simulado.
3. La película es la protagonista; la interfaz acompaña.
