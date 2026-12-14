======================================================================
ESPECIFICACIONES DE AUDIO Y ASSETS REQUERIDOS (Mega Man X / Roguelite)
Skill de referencia: b4a-audio-sound
======================================================================

Colocar los siguientes archivos de audio directamente en la carpeta Files/:

1. EFECTOS DE SONIDO (SFX)
Formato: OGG (Vorbis) o WAV (16-bit PCM), Mono, 44.1 kHz, normalizados a -1 dB.
- sfx_puerta_abrir.ogg    -> Sonido hidráulico/persiana metálica de subida.
- sfx_puerta_cerrar.ogg   -> Golpe seco y pesado de sellado metálico contra el suelo.
- sfx_buster.ogg          -> Disparo estándar de Mega Buster.
- sfx_charged.ogg         -> Disparo condensado cargado.
- sfx_jump.ogg            -> Impulso de salto o rebote en pared (Wall kick).
- sfx_dash.ogg            -> Fricción y propulsión del dash a ras de suelo.
- sfx_hurt.ogg            -> Alerta de impacto y daño recibido.
- sfx_boss_explode.ogg    -> Estallido cinemático de jefe.
- sfx_low_health.ogg      -> Alarma rítmica de advertencia de vida crítica.

[STAGE SELECT & UI]
- sfx_cursor.ogg          -> Pitido digital agudo y limpio al tocar casilla de jefe.
- sfx_stage_start.ogg     -> Sonido icónico de confirmación / rayo de teletransporte.
- sfx_error.ogg           -> Tono grave de denegación al tocar jefe derrotado.

[BURN DINOREX - SECTOR 1]
- sfx_dinorex_roar.ogg    -> Rugido grave metálico prehistórico (aparición y Overdrive).
- sfx_flamethrower.ogg    -> Sonido sostenido de combustión / llamarada.
- sfx_rocket_rush.ogg     -> Silbido ascendente de propulsores encendiéndose.
- sfx_wall_smash.ogg      -> Golpe demoledor y estruendo metálico al chocar con la pared.
- sfx_dinorex_stomp.ogg   -> Impacto pesado al caer de su salto pisotón.

2. MÚSICA DE FONDO (BGM)
Formato: OGG (Vorbis), Estéreo, 44.1 kHz, Loop sin costuras (seamless loop).
- mus_stage_select.ogg   -> Música del mapa de selección de 8 jefes.
- mus_stage_0.ogg        -> Música Autopista Central (Nivel 0 / Intro).
- mus_stage_1.ogg        -> Fundición de Crusher (Nivel 1).
- mus_stage_2.ogg        -> Fortaleza de Titan (Nivel 2).
- mus_stage_3.ogg        -> Matriz Cuántica de Phantom (Nivel 3).
- mus_stage_4.ogg        -> Santuario de Sigma (Nivel 4).
- mus_boss_1.ogg         -> Tema de combate contra Boss Burn Dinorex.
- mus_victory.ogg        -> Fanfarria de nivel completado / victoria.

El motor GestorAudio maneja degradación segura: si los archivos aún no están
en Files/, el juego compilará y funcionará con normalidad sin crashear.
======================================================================
