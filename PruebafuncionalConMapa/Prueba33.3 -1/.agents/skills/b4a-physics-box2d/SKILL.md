---
name: b4a-physics-box2d
description: Fisicas 2D con Box2D / XUI2D en B4A. Usar cuando el usuario trabaje con cuerpos, colisiones, gravedad, proyectiles, sensores, filtros de colision, contact listener, debug draw, saltos o movimiento fisico en un juego B4A o B4X, o tenga problemas como balas que atraviesan paredes, cuerpos que se destruyen mal, jitter o rendimiento de fisicas.
---

# Fisicas Box2D en B4A (XUI2D)

Basarse siempre en los ejemplos oficiales del framework X2/XUI2D para las firmas exactas; este skill da los conceptos y patrones, y el codigo concreto debe validarse contra la version instalada.

## Conceptos clave
- **Unidades en metros**, no pixeles. Box2D esta calibrado para objetos de ~0.1 a 10 m. Definir una escala unica (p. ej. 1 m = 32-64 px) y convertir solo al dibujar.
- **Tipos de cuerpo**: static (suelo, paredes), kinematic (plataformas moviles), dynamic (jugador, enemigos, proyectiles).
- **Fixtures**: forma + densidad + friccion + restitucion. Un **sensor** detecta solapamiento sin colisionar fisicamente (ideal para zonas de poder, recogibles, areas de efecto).
- **Filtros por categoria/mascara**: definir una tabla clara desde el inicio.

| Categoria | Colisiona con |
|---|---|
| Jugador | Mundo, Enemigos, Recogibles(sensor) |
| BalaJugador | Mundo, Enemigos |
| Enemigo | Mundo, Jugador, BalaJugador |
| AreaPoder (sensor) | Enemigos |

## Reglas que evitan los bugs mas comunes
1. **Nunca destruir ni modificar cuerpos dentro del callback de contacto.** Encolar en una lista `toDestroy` y procesarla al final del tick.
2. **Tunneling**: proyectiles rapidos y pequenos atraviesan paredes. Marcarlos como `bullet`, agrandar el fixture o usar raycast corto por frame.
3. **Paso fijo** (p. ej. 1/60) con iteraciones de velocidad/posicion estandar; no pasar `dt` variable al mundo.
4. **Pocos cuerpos dinamicos activos**: despawnear lo que sale de pantalla; reutilizar cuerpos con un pool cuando sea posible.
5. **Debug draw** (X2DebugDraw) activado en desarrollo para ver formas, sensores y centros de masa; apagarlo en release.
6. Dato de gameplay en el `UserData` del cuerpo (tipo de entidad, referencia al objeto de juego) en lugar de buscarlo por nombre.

## Patron: poderes que afectan a la fisica
- Poder de **empuje/explosion**: aplicar un impulso a los cuerpos dentro de un sensor circular.
- Poder de **velocidad**: no tocar el cuerpo directo; multiplicar la stat `speed` (ver b4a-card-power-system) y aplicarla al calcular la fuerza o velocidad objetivo.
- Poder de **proyectiles extra**: cambiar el numero de balas al disparar, no la fisica.

## Cuando NO usar Box2D
Si el juego es de cartas puras o movimiento por casillas, las fisicas sobran. Usar GameView o simple logica con BitmapCreator.
