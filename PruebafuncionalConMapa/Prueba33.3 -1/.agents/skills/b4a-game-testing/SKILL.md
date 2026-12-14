---
name: b4a-game-testing
description: Estrategia y casos de prueba para juegos B4A. Usar cuando el usuario quiera probar, testear, depurar o validar su juego, disenar casos de prueba, checklists de QA, pruebas de regresion, simular balance de poderes, probar logica sin emulador, encontrar bugs o asegurar que algo no se rompa al agregar contenido, aunque no use la palabra "testing".
---

# Testing de juegos B4A

B4A no trae un framework de pruebas unitarias propio. La estrategia es **separar la logica del dibujo** para poder probar la logica sola, y cubrir el resto con checklists manuales y logs.

## Piramide de pruebas
1. **Logica pura (automatizable)**: sorteo de cartas, calculo de stats, dano, economia, guardado/carga. Sin vistas ni fisicas.
2. **Integracion en dispositivo**: fisicas, colisiones, estados, UI de cartas.
3. **Playtest humano**: diversion, claridad, dificultad.

## Probar la logica sin emulador (B4J)
El codigo de modulos y clases sin UI es compartible entre B4X. Crear un proyecto **B4J no-UI (consola)** que agregue los mismos modulos (`PowerSystem`, `Types`) como archivos compartidos y ejecute aserciones. Esto corre en segundos en el PC.
```b4x
Sub Process_Globals
    Private passed, failed As Int
End Sub
Sub AppStart(Args() As String)
    Test_StatsMultiplicativos
    Test_SorteoNoRepiteCartas
    Log($"OK: ${passed}  FALLOS: ${failed}"$)
End Sub
Private Sub Assert(cond As Boolean, name As String)
    If cond Then
        passed = passed + 1
    Else
        failed = failed + 1
        Log("FALLO: " & name)
    End If
End Sub
```
Si el modulo depende de librerias exclusivas de Android, aislar esa dependencia detras de una funcion para poder sustituirla en la prueba.

## Casos minimos para el sistema de poderes
- Stat con 0 poderes = valor base.
- Aditivo y multiplicativo combinados dan el orden correcto (base + aditivos, luego multiplicadores).
- Stacks maximos: no se ofrece un poder al limite.
- Sorteo sin reemplazo: 3 opciones distintas siempre que el pool lo permita.
- Pool con menos de 3 poderes: no falla ni se cuelga.
- Guardar y cargar: el resultado es identico (mismos Ids y stacks).
- Semilla fija del azar para reproducir fallos (`Rnd` con una semilla controlada en modo prueba).

## Simulacion de balance (headless)
Simular miles de partidas en B4J con una politica simple ("elige la carta de mayor dano") y medir: tiempo medio de supervivencia, poder elegido con mas frecuencia, builds que rompen el juego. Reportar la distribucion, no solo el promedio.

## Checklist manual en dispositivo
- Arranque limpio y arranque tras instalar sobre version anterior.
- Menu -> jugar -> morir -> reintentar, 10 veces seguidas (fugas de memoria o estado).
- Pausa/minimizar/llamada entrante y volver: el juego continua o guarda bien.
- Rotar pantalla (si aplica).
- Elegir cada carta una vez y confirmar que su efecto es visible y correcto.
- Dos cartas que interactuan (sinergias) en ambos ordenes de eleccion.
- Pantallas de diferentes tamanos/densidades.
- Gama baja: FPS estable en el pico de enemigos.

## Reporte de bug (plantilla)
Pasos exactos - Esperado - Obtenido - Frecuencia - Dispositivo/Android - Logs - Captura o video.

## Regresion
Cada bug corregido se convierte en un caso de prueba nuevo (en la suite de logica o en el checklist). Ejecutar la suite completa antes de cada build que se comparta.
