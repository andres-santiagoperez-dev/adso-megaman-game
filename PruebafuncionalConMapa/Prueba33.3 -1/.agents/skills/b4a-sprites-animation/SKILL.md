---
name: b4a-sprites-animation
description: Manejo e implementacion correcta de sprites, hojas de sprites y animaciones en juegos B4A. Usar cuando el usuario trabaje con spritesheets, X2SpriteGraphicCache, GraphicCache.PutGraphic, X2.ReadSprites, animaciones por estados (idle, caminar, atacar), tamanos y escala de sprites, pixel art, flipping, pivotes, hitbox contra sprite, rendimiento de graficos, iconos de cartas o efectos visuales en B4A o B4X.
---

# Sprites y animacion en B4A

## Pipeline correcto
1. **Definir la especificacion de arte antes de dibujar**: tamano base de celda (p. ej. 32x32 o 64x64), escala consistente entre personajes/enemigos/tiles, paleta limitada, direccion de la luz.
2. **Una hoja (spritesheet) por entidad** con filas = animaciones y columnas = cuadros; cuadros del mismo tamano.
3. **Cargar una vez** al iniciar el juego/zona y guardar en cache; **nunca** cargar ni escalar bitmaps dentro del loop.
4. Asociar el grafico al cuerpo/entidad por nombre y estado.

## Con el framework X2
Los ejemplos oficiales cargan una hoja con `X2.ReadSprites(bitmap, filas, columnas, ancho, alto)`, que devuelve una lista de cuadros, y la registran con `X2.GraphicCache.PutGraphic("nombre", lista)`. Para un solo cuadro se pasa un arreglo con ese cuadro. Los fondos se cargan con `X2.LoadBmp(...)`. El `X2SpriteGraphicCache` es critico para el rendimiento: dibuja/escala una vez y reutiliza.
Convencion de nombres de grafico: `entidad + estado + direccion`, p. ej. `jugador caminar derecha`, `slime golpeado`. Verificar firmas contra la version instalada de X2.

## Animacion por estados
- Maquina de estados de animacion: `idle`, `walk`, `attack`, `hit`, `die`. Un solo estado activo; las transiciones las decide la logica, no el dibujo.
- **Tiempo, no frames**: el cuadro actual sale de `tiempoTranscurrido / duracionCuadro`, para que la animacion no dependa de los FPS.
- Animaciones de una sola vez (ataque, muerte) frente a ciclicas (caminar): definir `loop` y evento al terminar.
- Reutilizar cuadros espejados (flip) para izquierda/derecha cuando el arte sea simetrico, en vez de duplicar hojas.

## Sprite vs. hitbox
El **sprite es visual y el cuerpo de fisicas es la colision**. Mantener el collider mas pequeno que el sprite (sin incluir capa, cola o sombra) y centrado en los pies/cuerpo. Definir el **pivote** (normalmente centro-abajo) y usarlo igual en todas las entidades.

## Tamanos y escala
- Definir el tamano de cada entidad en **metros del mundo** y convertir a pixeles al preparar el grafico segun la pantalla.
- Para pixel art, usar escalas enteras (2x, 3x) y desactivar el suavizado para evitar bordes borrosos.
- Estimar memoria: `ancho x alto x 4 bytes` por cuadro; hojas muy grandes y muchas resoluciones agotan RAM en gama baja. Cargar solo lo de la zona actual.

## Capas y orden de dibujo
Fondo -> suelo -> objetos/entidades (ordenadas por Y si es vista cenital) -> efectos -> HUD. Documentar el orden en un solo lugar.

## Archivos
Assets planos y en minusculas con prefijo: `spr_jugador.png`, `spr_slime.png`, `tile_bosque.png`, `fx_explosion.png`, `ico_carta_fuego.png`. Fondo transparente real (PNG) y sin margenes inconsistentes entre cuadros.

## Efectos y UI
- Particulas y efectos cortos con pool de objetos y hojas pequenas.
- Iconos de cartas/poderes: un set uniforme (mismo tamano y estilo) con marco por rareza; incluir una version grande para la eleccion y una pequena para el HUD.

## Errores comunes
- Jitter o desfase del sprite: pivote distinto al origen del cuerpo.
- Animacion mas rapida en equipos potentes: ligada a frames en vez de a tiempo.
- Cuadros cortados o vecinos visibles: celdas mal dimensionadas o sin separacion exacta.
- Lag al aparecer enemigos: carga o escalado de graficos durante el juego.

## Entrega
Primero un personaje con idle y walk funcionando, con el collider ajustado; luego generalizar a un modulo de carga y un catalogo de animaciones en datos.
