---
name: b4a-map-rendering
description: Renderizado, camara y actualizacion de mapas 2D en B4A con X2/XUI2D. Usar cuando el usuario trabaje con dibujar el mapa, X2TileMap, DrawScreen, DrawingComplete, DrawingTasks, tamano de tiles, UpdateWorldCenter, camara que sigue al jugador, scroll, capas de tiles, orden de dibujo, parallax, costuras o lineas entre tiles, objetos que tiemblan al mover la camara, mapa descentrado, pantalla negra, rendimiento del dibujado, o cambiar y actualizar el mapa en tiempo de ejecucion o durante el desarrollo.
---

# Renderizado y actualizacion del mapa 2D (B4A + X2)

Este skill cubre **como se dibuja y se mantiene el mapa**. Para disenar zonas, portales y datos de cada nivel, ver `b4a-map-zones`; para sprites y animaciones, `b4a-sprites-animation`.

## Como funciona el dibujado en X2 (verificado en los ejemplos oficiales)
- X2 son 6 clases B4X (no una libreria). `X2TileMap` dibuja capas de tiles de forma eficiente a partir de tilesets y crea cuerpos Box2D desde plantillas en las capas de objetos.
- En cada `Tick (GS As X2GameStep)` se llama `TileMap.DrawScreen(Array("Tile Layer 1"), GS.DrawingTasks)`. El **arreglo de nombres define las capas y su orden de dibujo**; el ejemplo de Mario usa dos capas: `Array("Tile Layer 1", "Tile Layer 2")`.
- Las tareas de dibujo se ejecutan de forma **asincrona** y al terminar se llama a `DrawingComplete`, donde hay que invocar `TileMap.DrawingComplete`.
```b4x
Public Sub Tick (GS As X2GameStep)
    TileMap.DrawScreen(Array("Tile Layer 1", "Tile Layer 2"), GS.DrawingTasks)
End Sub

Public Sub DrawingComplete
    TileMap.DrawingComplete
End Sub
```
Los nombres de capa deben coincidir **exactamente** con los del mapa de Tiled (mayusculas y espacios incluidos).

## Tamano de tiles y centrado
Para evitar costuras o lineas entre tiles, cada tile debe tener **tamano entero en pixeles y ser cuadrado**. Patron oficial para un mapa de una sola pantalla:
```b4x
Dim TileSize As Int = Min(X2.MainBC.mWidth / TileMap.TilesPerRow, _
                          X2.MainBC.mHeight / TileMap.TilesPerColumn)
TileMap.SetSingleTileDimensionsInBCPixels(TileSize, TileSize)
X2.UpdateWorldCenter(TileMap.MapAABB.Center)   'el mapa no igualara exactamente la pantalla: centrarlo
```
Para mapas mas grandes que la pantalla, mantener el mismo principio (tile entero) y mover el centro del mundo con la camara.

## Camara
- La camara se controla con `X2.UpdateWorldCenter(vector)`; `X2.ScreenAABB` describe el area visible en unidades del mundo.
- **Seguir al jugador**: calcular el centro deseado a partir de la posicion del cuerpo del jugador y llamar `UpdateWorldCenter`.
- **Limitar la camara** a los bordes del mapa (`TileMap.MapAABB`) para no mostrar vacio fuera del mapa.
- **Suavizado**: acercar el centro actual al objetivo con interpolacion (lerp) en vez de saltar.
- **Orden dentro del tick**: actualizar el centro **antes** de dibujar los objetos. Un caso reportado en el foro de B4X es que los objetos de la capa de objetos "temblaban" al moverse la camara mientras el fondo de tiles se veia bien, y la sospecha fue que el centro se actualizaba despues de que los objetos ya estaban dibujados. Revisar este orden ante cualquier temblor.
- **Screenshake**: sumar un desplazamiento aleatorio breve y decreciente al centro de camara y retirarlo al terminar (ver `b4a-game-ux-juice`).

## Capas y orden de dibujo
| Orden | Capa | Notas |
|---|---|---|
| 1 | Fondo lejano | Sin colision; puede ir mas lento (parallax) |
| 2 | Suelo / decoracion | Capa de tiles |
| 3 | Entidades (jugador, enemigos, proyectiles) | Dibujadas por X2 desde los cuerpos |
| 4 | Primer plano (copas de arboles, techos) | Capa de tiles dibujada despues |
| 5 | Efectos y HUD | HUD preferiblemente como vistas B4X sobre el juego |
Separar capas por **funcion**, no por comodidad del dibujo. Pocas capas bien definidas rinden mejor que muchas.
El parallax y las capas por encima de las entidades dependen de como se organice el dibujo en tu version de X2; seguir los ejemplos del paquete oficial y marcar "verificar" si no esta claro.

## Crear el mapa (flujo de trabajo)
1. Disenar en **Tiled** con tamano de tile constante y un solo tileset por capa cuando sea posible.
2. Exportar a JSON, agregarlo a la pestana **Files** de B4A (carpeta plana; nombres en minusculas con prefijo, p. ej. `map_bosque_1.json`).
3. Cargar con `X2TileMap`, fijar tamano de tile, centrar el mundo y crear los cuerpos de la capa de objetos.
4. Activar `X2.EnableDebugDraw` para comprobar que **colisiones y tiles coinciden**; apagarlo en release.

## Actualizar el mapa
**Durante el desarrollo**: tras editar en Tiled, re-exportar y reemplazar el JSON y los PNG del tileset en Files (mismo nombre), limpiar/recompilar el proyecto y verificar que las rutas del tileset dentro del JSON siguen siendo validas.
**En tiempo de ejecucion** (zonas, puertas que se abren, bloques destruidos):
- Cambiar de zona: descargar y cargar mapa completo (ver `b4a-map-zones`).
- Cambios de estado visual: como el arreglo de capas que se pasa a `DrawScreen` se decide cada tick, se pueden **activar o desactivar capas** (por ejemplo, una capa "puerta cerrada" frente a "puerta abierta").
- Cambios fisicos (destruir un bloque): destruir el cuerpo correspondiente fuera de los callbacks de contacto y ocultar el tile asociado con una capa alternativa.
- Para editar tiles individuales en ejecucion, revisar en `X2TileMap` si existe un metodo para ello en tu version; si no, usar los enfoques anteriores. No asumir que existe.

## Resolucion y pantallas distintas
- Disenar con un tamano de tile base y calcular el entero que quepa en pantalla; aceptar barras o recorte en lugar de tiles fraccionarios.
- Probar en proporciones 16:9, 18:9 y 20:9, y con barras de navegacion visibles.
- Para pixel art, preferir escalas enteras.

## Rendimiento
- `DrawScreen` dibuja solo lo necesario de las capas; aun asi, reducir capas y tamano del tileset ayuda en gama baja.
- Sin asignaciones por frame en `Tick` (no crear Lists, Maps, vectores ni Strings nuevos cada tick; reutilizar).
- Cuantos menos cuerpos dinamicos y objetos activos fuera de camara, mejor: despawnear lo lejano.
- Medir en **Release** y en dispositivo real (ver `b4a-game-release-performance`).

## Problemas frecuentes
| Sintoma | Causa probable | Solucion |
|---|---|---|
| Lineas o costuras entre tiles | Tamano de tile fraccionario | Tile entero y cuadrado |
| Pantalla negra / no dibuja | Nombre de capa distinto o mapa no cargado | Igualar nombres con Tiled; comprobar carga |
| Mapa desplazado o cortado | No se centro el mundo | `UpdateWorldCenter(MapAABB.Center)` |
| Objetos tiemblan al mover la camara | Centro actualizado despues de dibujar | Mover la actualizacion de camara antes del dibujo |
| Colisiones no coinciden con el dibujo | Escala o unidades mezcladas | Debug draw y revisar la conversion metros-pixeles |
| Tiles borrosos | Escalado no entero o suavizado | Escala entera y sin suavizado en pixel art |
| FPS bajos solo en Debug | Modo Debug | Probar en Release |

## Entrega
Primero un mapa de una pantalla dibujado y centrado; luego scroll con camara limitada y suavizada; despues varias capas y cambios de estado en tiempo de ejecucion. Marcar "verificar firma" en cualquier metodo no confirmado contra el paquete de ejemplos de X2.
