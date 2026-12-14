---
name: b4a-audio-sound
description: Manejo de sonido, efectos y musica en juegos B4A. Usar cuando el usuario trabaje con X2SoundPool, SoundPool, MediaPlayer, efectos de sonido, musica de fondo, volumenes, mute, latencia de audio, formatos de audio, sonidos que se cortan o se solapan, musica por zona, o integrar audio con eventos del juego como golpes, poderes y eleccion de cartas.
---

# Audio en juegos B4A

## Herramientas
- **Efectos cortos**: `X2SoundPool` del framework X2 (oculta las diferencias entre librerias de baja latencia). Los ejemplos oficiales registran cada sonido con un nombre y un archivo de assets; verificar el metodo exacto en la version instalada. Sin X2, usar la libreria `SoundPool` de B4A.
- **Musica y ambiente largos**: `MediaPlayer` (streaming, mas latencia, no apto para efectos).

## Archivos
- Efectos: WAV u OGG cortos (< 2-3 s), mono, 44.1 kHz. Musica: OGG o MP3 con loop limpio.
- Normalizar volumen entre archivos para no mezclar sonidos muy fuertes con muy bajos.
- B4A guarda los assets en una carpeta **plana** (sin subcarpetas) y Android distingue mayusculas: usar prefijos y minusculas, p. ej. `sfx_golpe.ogg`, `sfx_carta_elegir.ogg`, `mus_zona_bosque.ogg`.

## Arquitectura: modulo `AudioManager`
Una sola puerta de entrada para todo el audio, para no esparcir llamadas por el codigo:
- `PlaySfx(id)`, `PlayMusic(id)`, `StopMusic`, `SetMusicVolume`, `SetSfxVolume`, `Mute`.
- **Tabla evento -> sonido** en datos (Map/JSON) para cambiar sonidos sin tocar la logica.
- Cargar todos los efectos al iniciar la zona o el juego, nunca durante el loop.
- Guardar volumenes y mute en los ajustes del usuario.

## Reglas de calidad
1. **Variacion**: pequena variacion de volumen/tono en sonidos repetitivos (golpes, pasos) para evitar fatiga.
2. **Limite de voces**: maximo N sonidos simultaneos y prioridad (jugador > enemigos > ambiente); evita saturacion y el corte de sonidos importantes.
3. **Cooldown por sonido**: no reproducir el mismo efecto en cada frame (un enjambre de enemigos no debe sonar 40 veces a la vez).
4. **Ducking**: bajar la musica mientras se muestra la eleccion de cartas o se reproduce un efecto importante, y subirla despues.
5. **Fundidos** de entrada/salida al cambiar de zona; no cortar la musica en seco.
6. **Ciclo de vida**: pausar musica y efectos en `Pause`, reanudar en `Resume`, liberar el MediaPlayer al salir.
7. Respetar mute del sistema y ofrecer ajustes dentro del juego.

## Sonidos que no pueden faltar (checklist)
Menu: seleccionar/confirmar. Combate: disparo, impacto, dano recibido, muerte enemiga. Cartas: aparecer, resaltar, elegir, rareza alta. Progresion: subir nivel, nueva zona. Fin: game over. Cada poder nuevo, un sonido reconocible.

## Licencias
Registrar la fuente y licencia de cada audio (CC0, CC-BY con credito, comprado). Dejar una lista de creditos en el juego.

## Depuracion frecuente
- Latencia alta -> se usa MediaPlayer para efectos: pasar a SoundPool/X2SoundPool.
- Sonido que no suena -> nombre mal escrito o mayusculas distintas, o no se cargo antes de reproducir.
- Cortes o crujidos -> demasiadas voces simultaneas o archivos con recorte brusco.
