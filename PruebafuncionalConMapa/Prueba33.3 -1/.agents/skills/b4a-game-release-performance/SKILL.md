---
name: b4a-game-release-performance
description: Optimizacion, depuracion y publicacion de juegos Android hechos en B4A. Usar cuando el usuario tenga lag, FPS bajos, consumo de memoria, crashes, problemas de bitmaps o sonido, ciclo de vida de la Activity, o quiera compilar en Release, firmar, generar APK/AAB, subir a Google Play o preparar el juego para lanzamiento.
---

# Rendimiento y publicacion de juegos B4A

## Diagnostico de rendimiento (en este orden)
1. **Probar en Release**, en un dispositivo real de gama baja. Debug distorsiona los FPS.
2. Medir tiempo por frame (`DateTime.Now` al inicio y fin del tick) y registrar el promedio, no cada frame.
3. Activar debug draw de fisicas solo para entender, luego apagarlo.
4. Sospechosos habituales: asignaciones por frame, bitmaps escalados cada frame, demasiados cuerpos dinamicos, `Log` en el loop, strings concatenados en el HUD cada frame.

## Memoria y graficos
- Cargar bitmaps con `LoadBitmapSample` cuando sean mas grandes que la pantalla.
- Usar atlas/spritesheets y una cache de sprites; liberar lo que no se use entre niveles.
- Texto del HUD: actualizar solo cuando el valor cambie.
- Pools para balas, particulas y textos flotantes.

## Sonido
- Efectos cortos con SoundPool (baja latencia); musica con MediaPlayer.
- Pausar y reanudar en el ciclo de vida; limitar sonidos simultaneos.

## Ciclo de vida y guardado
- Guardar progreso en pausa y en puntos seguros (fin de oleada, tras elegir carta).
- Manejar rotacion/cambio de configuracion si la Activity puede recrearse; fijar orientacion si el juego lo permite.

## Antes de publicar (verificar requisitos vigentes)
Los requisitos de Google Play cambian cada ano. **Consultar la documentacion actual** de Google Play y de B4A antes de publicar para confirmar:
- API objetivo (target SDK) minimo exigido y la version de SDK/Build Tools soportada por tu version de B4A.
- Formato exigido (AAB en lugar de APK) y como lo genera tu version de B4A.
- Firma de la app: conservar el keystore con copias de seguridad; perderlo impide actualizar la app.
- Politica de privacidad, clasificacion de contenido y formulario de seguridad de datos.
- Si se usan anuncios o compras, SDKs y permisos adicionales.

## Checklist de lanzamiento
- [ ] Probado en al menos 2-3 dispositivos (gama baja y alta)
- [ ] Build Release firmado y probado (no solo Debug)
- [ ] Guardado y reanudacion probados (rotar, minimizar, llamada entrante)
- [ ] Iconos, capturas y descripcion listos
- [ ] Prueba cerrada con testers antes de produccion
