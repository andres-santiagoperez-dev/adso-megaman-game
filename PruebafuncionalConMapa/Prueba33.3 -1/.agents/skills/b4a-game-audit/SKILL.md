---
name: b4a-game-audit
description: Auditoria y verificacion del estado actual de un juego B4A existente. Usar cuando el usuario suba o pegue codigo, archivos .b4a, .bas, .b4xlib, logs, capturas o describa el estado de su juego y pida revisar si funciona, encontrar errores, evaluar la arquitectura, verificar el funcionamiento actual, hacer code review, diagnosticar por que falla o saber que falta para terminar.
---

# Auditoria del estado actual de un juego B4A

## Limite honesto
Claude no puede compilar ni ejecutar B4A en este entorno. La verificacion es **estatica** (lectura de codigo/logs) y **analitica**. Nunca afirmar que "funciona" sin prueba: decir "no veo errores en la revision estatica" y listar que debe confirmarse en dispositivo.

## Paso 1: reunir evidencia
Si el usuario no la dio, pedir (en una sola peticion corta) lo que falte:
- Archivos del proyecto (.b4a y modulos .bas/.bas de clases) o los pegados relevantes.
- Version de B4A y librerias usadas (con version).
- Log de errores/Logs del IDE o logcat, y que dispositivo/Android.
- Que deberia pasar y que pasa realmente.
Si hay archivos subidos, leerlos desde /mnt/user-data/uploads antes de opinar (un .b4a es texto; las clases .bas tambien).

## Paso 2: inventario
Listar modulos y clases, su responsabilidad, librerias referenciadas, Types y variables globales. Dibujar el flujo de estados real (menu -> juego -> cartas -> game over) tal como esta en el codigo.

## Paso 3: revision por areas (marcar OK / Riesgo / Fallo con evidencia)
| Area | Que buscar |
|---|---|
| Game loop | Paso fijo, logica atada a FPS, trabajo pesado por frame |
| Memoria | Objetos/Maps/Bitmaps creados cada frame, bitmaps sin cachear, sin liberar |
| Fisicas | Destruccion dentro de callbacks, unidades en pixeles, balas sin tratamiento anti-tunneling, filtros de colision |
| Estados | Transiciones imposibles, estado no reiniciado al reintentar, cartas que no reanudan el juego |
| Poderes | Stats recalculados cada frame, stacks sin limite, sorteo con duplicados o pool vacio |
| UI | Zonas tactiles pequenas, texto fijo en pixeles, vistas no ajustadas a distintas pantallas |
| Ciclo de vida | Sin pausa al perder foco, sin guardado, Activity recreada |
| Errores tipicos B4A | Variables sin inicializar (`Initialize` faltante), `Null` sin comprobar, uso de la UI desde Service, Sleep dentro del loop, asumir cortocircuito en And/Or |
| Logs | Excepciones repetidas, `Log` en el loop |

## Paso 4: informe
Usar siempre esta estructura:
1. **Resumen en 3 lineas**: estado general y mayor riesgo.
2. **Lo que funciona** (con evidencia: archivo/linea o log).
3. **Problemas**, ordenados por severidad (Critico / Alto / Medio / Bajo), cada uno con: ubicacion, causa probable, correccion propuesta (codigo cuando sea corto).
4. **No verificable desde aqui**: lista de pruebas que el usuario debe hacer en dispositivo (referir al checklist de b4a-game-testing).
5. **Siguiente paso recomendado**: una sola accion concreta.

## Diagnostico de un fallo concreto
Reproducir mentalmente el camino del codigo desde el evento hasta el sintoma, citar las lineas implicadas, proponer 1-2 hipotesis ordenadas por probabilidad y un cambio minimo de depuracion (un `Log` o un asercion) para confirmarlas. No reescribir modulos enteros salvo que se pida.

## Tono
Directo y constructivo: señalar lo bueno primero cuando exista, ser claro con la severidad y no inflar problemas menores.
