---
name: b4a-game-ux-juice
description: Diseno de experiencia, interfaz y "game feel" para juegos moviles en B4A. Usar cuando el usuario pida que el juego sea dinamico, interactivo, atractivo o con buen feedback, o hable de la pantalla de eleccion de cartas, HUD, animaciones, screenshake, particulas, sonido, curva de dificultad, onboarding, controles tactiles o retencion del jugador.
---

# UX y game feel para juegos moviles (B4A)

## Principios
1. **Cada accion tiene respuesta inmediata** en imagen, sonido y movimiento. Un golpe sin feedback se siente como un bug.
2. **El jugador siempre entiende por que gano o perdio.** Mostrar numeros de dano, estados y causas.
3. **Decisiones significativas, poca carga cognitiva.** Maximo 3 opciones por eleccion.

## Juice: capas de feedback (de mayor a menor impacto/costo)
- Sonido corto y distinto por tipo de evento (X2SoundPool / SoundPool: baja latencia).
- Screenshake breve y escalado al dano (no continuo).
- Hit-stop de 40-80 ms en impactos fuertes.
- Flash blanco del sprite al recibir dano; texto flotante de dano.
- Particulas pequenas reutilizadas con pool.
- Easing en toda animacion de UI (nunca movimientos lineales rigidos).

## Pantalla de eleccion de cartas
- Pausar la simulacion (estado ST_CARD_CHOICE), oscurecer el fondo, animar entrada escalonada de 3 cartas.
- Cada carta: **icono grande, nombre, rareza (color + forma, no solo color), efecto en una linea, preview numerico** ("Dano 10 -> 13").
- Mostrar etiquetas de sinergia y marcar si ya posee el poder (stack N -> N+1).
- Zona tactil minima 48 dp; confirmar con un toque (o seleccionar y confirmar si el costo de error es alto).
- Opciones de **reroll** y **omitir** como recursos limitados: aumentan la sensacion de control.
- Tras elegir: animacion de "absorcion" hacia el personaje o HUD, con sonido y pequena particula.

## Ritmo y curva de dificultad
- Primer poder en los primeros 20-30 s: que el jugador vea la mecanica central pronto.
- Alternar picos de tension (oleada, jefe) y valles de recompensa (eleccion de cartas).
- Ajustar la dificultad con datos de playtest, no por intuicion: registrar donde mueren.

## Controles tactiles
- Joystick virtual flotante o apuntado automatico; los pulgares tapan la pantalla: HUD critico en esquinas superiores y fuera de las zonas de pulgar.
- Dar margen de perdon (coyote time, buffer de entrada).

## Accesibilidad y claridad
- Contraste suficiente, no depender solo del color, textos escalables, opcion de reducir screenshake/flash.

## Checklist de playtest (pedir al usuario que pruebe con 3-5 personas)
- Entienden el objetivo sin explicacion en 30 s?
- Saben decir por que eligieron una carta?
- Alguna carta se elige siempre o nunca?
- En que momento se aburren o se frustran?

## Entrega
Proponer primero 3 mejoras de juice de bajo costo y alto impacto, y despues la UI completa de cartas con codigo B4X.
