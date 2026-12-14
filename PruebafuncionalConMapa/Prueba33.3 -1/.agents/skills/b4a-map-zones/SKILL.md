---
name: b4a-map-zones
description: Creacion y manejo de mapas por zonas, niveles o apartados en juegos B4A. Usar cuando el usuario quiera disenar o cargar mapas, usar Tiled, tilemaps, X2TileMap, dividir el juego en zonas o areas, hacer portales y transiciones entre mapas, spawn de enemigos por zona, progresion o dificultad por zona, o guardar el avance por zona, aunque solo diga "apartados" o "escenarios".
---

# Mapas y zonas en B4A

## Herramienta base
El framework X2 (XUI2D) trae **X2TileMap**, que carga mapas del editor gratuito **Tiled** (formato JSON). El mapa define el suelo, los objetos y sus propiedades personalizadas; el codigo del juego (clase `Game`) los convierte en cuerpos y sprites. Tiled requiere importar las propiedades personalizadas del framework la primera vez; seguir los ejemplos oficiales (paquete de ejemplos X2, "Hello World" y "Tiles Map") y no inventar nombres de propiedades. Las firmas exactas de X2TileMap deben verificarse en la version instalada.

## Modelo de zona (data-driven)
Cada zona es **datos**, no codigo. Un modulo `ZoneManager` lee una definicion por zona:
```b4x
Type ZoneDef (Id As String, Name As String, MapFile As String, MusicId As String, _
              Difficulty As Int, EnemyTable As List, PowerRarityBonus As Float, _
              SpawnPoint As String, Exits As Map)
```
- `Exits`: `{"portal_norte": "bosque_2"}` -> que zona carga cada portal y en que `SpawnPoint` aparece el jugador.
- `EnemyTable`: enemigos con peso de aparicion y oleada minima.
- `PowerRarityBonus`: conecta la zona con el sistema de cartas (zonas avanzadas ofrecen mejores rarezas).
Guardar el catalogo en JSON para poder balancear sin recompilar.

## Capas recomendadas en Tiled
| Capa | Contenido |
|---|---|
| Fondo (tiles) | Decoracion lejana, sin colision |
| Suelo (tiles) | Terreno visual |
| Colision (objetos) | Rectangulos/poligonos que se convierten en cuerpos estaticos |
| Entidades (objetos) | `spawn_jugador`, `spawn_enemigo`, cofres, jefes |
| Triggers (objetos) | Portales, zonas de evento (se convierten en **sensores**) |
Nombrar objetos con convenciones estables (`portal_`, `spawn_`, `trigger_`) para leerlos por prefijo.

## Flujo de carga de zona
1. Pausar la simulacion y mostrar fade/pantalla de carga.
2. Destruir cuerpos y sprites de la zona anterior (la lista de cuerpos a destruir se procesa fuera de callbacks de contacto).
3. Liberar del cache los graficos que ya no se usen.
4. Cargar el mapa, crear colisiones y entidades; recentrar el mundo en el mapa (`X2.UpdateWorldCenter` con el centro del mapa, como en los ejemplos).
5. Colocar al jugador en el spawn indicado por el portal de entrada.
6. Cambiar musica y reanudar.
Los portales son **sensores**: al contacto se encola el cambio de zona y se ejecuta al final del tick.

## Diseno de zonas con identidad
Cada zona debe diferenciarse en al menos tres cosas: paleta visual, enemigos y una mecanica o peligro propio. Definir antes: objetivo de la zona, tamano aproximado (tiempo para recorrerla), puntos de descanso/recompensa y dificultad de entrada y salida.

## Escala y rendimiento
- Un mapa por zona mantiene la memoria acotada; para mundos grandes, dividir en zonas conectadas en vez de un mapa gigante.
- Pocas capas de tiles grandes y objetos de colision simplificados (menos vertices).
- Medir tiempo de carga de cada zona en un dispositivo de gama baja.

## Guardado
Guardar `ZoneId`, spawn de reanudacion y estado persistente de la zona (cofres abiertos, jefes derrotados) por Id de objeto del mapa.

## Entrega
Primero una zona de prueba con colisiones, un spawn y un portal funcionando; despues el `ZoneManager` y el catalogo en JSON.
