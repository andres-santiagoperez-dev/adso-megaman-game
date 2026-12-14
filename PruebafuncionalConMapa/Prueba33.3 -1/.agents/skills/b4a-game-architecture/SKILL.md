---
name: b4a-game-architecture
description: Arquitectura base para juegos 2D en B4A (Basic4Android/B4X). Usar siempre que el usuario hable de crear, estructurar o ampliar un juego en B4A, game loop, B4XPages, XUI2D, X2Utils, BitmapCreator, GameView, estados de juego (menu, jugando, eleccion de cartas, game over) o de como organizar modulos y clases de un juego Android en B4X, aunque no pida explicitamente "arquitectura".
---

# Arquitectura de juegos 2D en B4A

## Stack recomendado
- **B4XPages + XUI**: pantallas y vistas multiplataforma (`B4XView`).
- **XUI2D (wrapper de Box2D) + BitmapCreator + clases X2** (X2Utils, X2BodyWrapper, X2SoundPool, X2DebugDraw, X2SpriteGraphicCache): es el framework de juegos 2D con fisicas del ecosistema B4X. Su game loop vive en X2Utils.
- **GameView**: alternativa muy liviana (~7 KB) solo si el juego NO necesita fisicas reales.
- Antes de escribir codigo, confirmar con el usuario que librerias tiene instaladas (Libraries Manager) y su version de B4A. Los nombres y firmas exactas de metodos de X2/XUI2D deben tomarse de los ejemplos oficiales (p. ej. WalkingCharacter) y no de memoria: si no estas seguro de una firma, dilo y marca el codigo como "verificar firma".

## Estructura de proyecto sugerida
```
Main            -> solo arranca B4XPages
MainPage        -> menu
GamePage        -> B4XPage que aloja el mundo y el HUD
GameWorld       -> clase: mundo Box2D, spawn, tick de logica
Player / Enemy  -> clases con su body y su sprite
PowerSystem     -> modulo de codigo: catalogo, stats, sorteo (ver skill b4a-card-power-system)
CardUI          -> clase: pantalla/overlay de eleccion de cartas
SaveManager     -> modulo: guardar progreso y ajustes
Types           -> modulo de codigo con Type compartidos (en Process_Globals)
```
Los `Type` que varias clases comparten van en un modulo de codigo (Process_Globals); un Type en Class_Globals no es visible desde otras clases.

## Maquina de estados
Separar el estado del juego de la logica de dibujo. La eleccion de cartas debe congelar la simulacion (no el render), para que la UI siga animandose.
```b4x
Private Const ST_MENU As Int = 0
Private Const ST_PLAYING As Int = 1
Private Const ST_CARD_CHOICE As Int = 2
Private Const ST_PAUSED As Int = 3
Private Const ST_GAMEOVER As Int = 4
Private state As Int

Private Sub UpdateLogic(dt As Float)
    Select state
        Case ST_PLAYING
            'avanzar mundo, enemigos, cooldowns de poderes
        Case ST_CARD_CHOICE
            'mundo congelado; solo animar las cartas
    End Select
End Sub
```

## Reglas de oro del game loop
1. **Paso fijo** para la logica y fisicas (X2Utils ya lo gestiona); nunca atar el movimiento a los FPS.
2. **Cero asignaciones en el loop**: no crear Maps, Lists, Strings ni Bitmaps por frame. Reutilizar objetos o usar pools (balas, particulas, textos flotantes).
3. **Cachear graficos** (X2SpriteGraphicCache o bitmaps precargados); escalar una vez, no por frame.
4. Sin `Log` dentro del loop en release; solo en depuracion.
5. Medir rendimiento en **modo Release**: en Debug el juego se ve entrecortado aunque en Release vaya bien.
6. Coordenadas del juego en unidades virtuales/metros, convertir a pixeles solo al dibujar.

## Ciclo de vida
- Pausar la simulacion al perder foco (`B4XPage_Disappear` / `Activity_Pause`) y guardar estado.
- Liberar sonidos y recursos pesados al salir; no confiar en que la Activity sobreviva en segundo plano.

## Como responder al usuario
- Entregar modulos completos y compilables, con comentarios breves en espanol.
- Proponer primero un "vertical slice" (jugador + un enemigo + una carta funcionando) antes de ampliar contenido.
- Al final, listar riesgos (rendimiento, tunneling de balas, memoria) y el siguiente paso recomendado.
