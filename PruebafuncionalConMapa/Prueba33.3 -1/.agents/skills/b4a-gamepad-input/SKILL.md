---
name: b4a-gamepad-input
description: Soporte de gamepad (mando/control) en juegos B4A, tanto para jugar como para navegar menus y elegir cartas o poderes. Usar cuando el usuario quiera usar un mando Bluetooth o USB, Xbox, PlayStation, sticks analogicos, D-pad, botones A/B/X/Y, gatillos, zona muerta, Activity_KeyPress, Activity_OnGenericMotionEvent, la clase GamePad, navegacion por foco en la interfaz, deteccion de conexion o desconexion del mando, remapeo de botones, o controles unificados tactil mas mando en B4A o B4X.
---

# Gamepad en B4A: jugar y navegar la interfaz

## Como llega el mando a B4A (verificado en el foro de B4X)
- **Botones** (A, B, X, Y, bumpers, Start, Select, D-pad en muchos mandos): llegan por `Activity_KeyPress (KeyCode As Int) As Boolean`.
- **Sticks analogicos y gatillos**: llegan por `Activity_OnGenericMotionEvent (Event As Object)`. Requiere agregar las librerias **Generic Motion Event** y **JavaObject**, y el atributo de Activity `#Extends: anywheresoftware.b4a.objects.ActivityEx`.
- Existe una clase comunitaria **`GamePad.bas`** (andymc, "Generic GamePad Support") que lee ejes (`AXIS_X`, `AXIS_Y`, `AXIS_Z`, `AXIS_RZ`, gatillos) con zona muerta configurable, p. ej. `Controller.Initialize(0, 0.1)` (primer mando, 10 % de zona muerta). Es codigo de 2015-2016: probarlo en tu version de B4A/Android o escribir una capa propia con JavaObject si falla. Verificar licencia y version antes de incluirla.
- Con **B4XPages**, estos dos eventos siguen siendo eventos de la Activity: se declaran en el modulo `Main` y se **reenvian** al `InputManager`. Verificar que se disparan en tu proyecto.
- Los mandos de PlayStation pueden necesitar configuracion extra en Android; Xbox y mandos genericos suelen funcionar sin mas. Probar con el mando real que usaras.

## Referencia de codigos Android
| Accion fisica | KeyCode |
|---|---|
| D-pad arriba/abajo/izq/der | 19 / 20 / 21 / 22 |
| A / B / X / Y | 96 / 97 / 99 / 100 |
| L1 / R1 | 102 / 103 |
| L2 / R2 (si llegan como boton) | 104 / 105 |
| Stick izq. / der. pulsado | 106 / 107 |
| Start / Select | 108 / 109 |
Ejes: stick izquierdo X/Y (0/1), stick derecho Z/RZ (11/14), gatillos (17/18), D-pad como hat X/Y (15/16) en algunos mandos. Usar las constantes de la clase GamePad o de `KeyCodes` si existen; si no, los numeros anteriores con comentario.

## Arquitectura: una capa de entrada unica (`InputManager`)
El juego **nunca** lee el mando directamente. Lee **acciones logicas**; el `InputManager` traduce teclado, toque y mando a esas acciones.

| Accion logica | Mando | Toque (existente) |
|---|---|---|
| Move (vector) | Stick izquierdo / D-pad | Joystick virtual |
| Aim (vector) | Stick derecho | Toque / auto-aim |
| Confirm | A | Tocar carta/boton |
| Cancel / Back | B | Boton volver |
| Ability / Dash | X o R1 | Boton en pantalla |
| Pause | Start | Boton pausa |
| NavLeft/Right/Up/Down | D-pad o stick | Tocar elemento |
| Reroll / Skip (cartas) | X / Y | Botones de la UI |

Principios:
1. **Estado, no eventos, para el movimiento**: los eventos solo actualizan variables (`moveX`, `moveY`, botones presionados); el `Tick` del juego lee ese estado una vez por frame.
2. **Flancos para pulsaciones**: calcular `JustPressed` comparando el estado actual con el del tick anterior; asi un boton mantenido no confirma diez cartas.
3. **Dispositivo activo = el ultimo usado**. Si llega un evento del mando, ocultar los controles tactiles y mostrar los iconos del mando; si el jugador toca la pantalla, volver al tactil.

## Zona muerta radial y normalizacion
Una zona muerta por eje deforma las diagonales; usar la **radial**:
```b4x
Private Sub ApplyDeadzone(x As Float, y As Float, dz As Float) As Float()
    Dim mag As Float = Sqrt(x * x + y * y)
    If mag < dz Then Return Array As Float(0, 0)
    If mag > 1 Then mag = 1
    Dim k As Float = ((mag - dz) / (1 - dz)) / Sqrt(x * x + y * y)
    Return Array As Float(x * k, y * k)
End Sub
```
Valores de partida: zona muerta 0.15-0.2 (algunos mandos con deriva necesitan mas), y opcion de **sensibilidad** y **zona muerta** en ajustes.

## Navegar la interfaz (cartas, poderes, menus)
La eleccion de cartas debe poder hacerse **solo con el mando**, sin tocar la pantalla.
- Mantener un **indice de foco** (`focusIndex`) sobre los elementos navegables y un **indicador de foco** claro (borde brillante, escala 1.08, sombra) distinto del estado seleccionado.
- Izquierda/derecha cambian el foco (con envoltura), A confirma, B cancela o vuelve, X/Y accionan reroll u omitir.
```b4x
Public Sub OnUiAction(action As Int)
    Select action
        Case ACT_LEFT:    focusIndex = (focusIndex - 1 + cardCount) Mod cardCount
        Case ACT_RIGHT:   focusIndex = (focusIndex + 1) Mod cardCount
        Case ACT_CONFIRM: ChooseCard(focusIndex)
        Case ACT_CANCEL:  CloseOrSkip
    End Select
    RefreshFocusVisuals
End Sub
```
- **Stick como menu**: convertir el stick en eventos discretos con umbral (p. ej. 0.6), un evento al cruzar el umbral, luego **repeticion** tras ~350 ms y despues cada ~120 ms; exigir volver al centro para un nuevo "flanco".
- Foco inicial predecible (la primera carta o la ultima usada) y **foco siempre visible**: nunca dejar la UI sin elemento enfocado.
- Cada elemento enfocable debe responder igual a toque y a mando (misma funcion de confirmacion).
- Durante la eleccion de cartas la simulacion esta pausada (ver `b4a-game-architecture`), pero la lectura de entrada y la animacion del foco **siguen activas**.

## Juego (movimiento y combate)
- Movimiento: aplicar el vector `Move` al cuerpo (velocidad objetivo o fuerza) dentro del `Tick`, escalado por la stat de velocidad del jugador (ver `b4a-card-power-system`).
- Apuntado: stick derecho para direccion; sin entrada, mantener la ultima direccion o activar auto-apuntado.
- **Ayuda de apuntado** (aim assist) suave en mando: ligero giro hacia el enemigo mas cercano dentro de un cono.
- Gatillos analogicos: tratarlos como boton con umbral o como valor 0-1 si el juego lo aprovecha.
- Evitar acciones que dependan de dos manos tactiles: el esquema de mando debe ser jugable completo.

## Conexion y desconexion
- Detectar si hay mando conectado (la clase GamePad ofrece `Plugged_In`; en una capa propia, consultar los dispositivos de entrada con JavaObject).
- Si el mando se desconecta durante la partida: **pausar**, mostrar un aviso "Reconecta el mando o toca la pantalla para continuar" y ofrecer pasar al control tactil.
- Re-inicializar la lectura al reconectar.

## Prompts de botones en pantalla
Mostrar los iconos del dispositivo activo: **A / B / X / Y** (esquema tipo Xbox, lo que reporta Android por defecto). Guardar los textos de ayuda como datos con marcadores (`{CONFIRM}`) y sustituirlos segun el dispositivo activo. Respetar licencias de iconos de botones.

## Remapeo y ajustes
Tabla `accion -> KeyCode` en datos (Map/JSON) y pantalla de remapeo opcional; guardar en los ajustes del usuario. Ajustes minimos: zona muerta, sensibilidad, invertir eje Y, vibracion (si se soporta), mostrar/ocultar controles tactiles.

## Botones del sistema
`KEYCODE_BACK` del sistema y el boton B del mando pueden coincidir en algunos dispositivos. Decidir el comportamiento (volver en menus, pausar en juego) y probarlo.

## Pruebas (necesitan hardware)
- Probar con un mando **real** por Bluetooth y por USB OTG; los emuladores no reproducen bien los sticks.
- Casos: zona muerta (el personaje no se mueve solo), diagonales a velocidad uniforme, mantener un boton no repite confirmaciones, navegar y elegir una carta solo con mando, desconectar a mitad de partida, alternar toque y mando sin reiniciar.
- Probar al menos un mando de marca conocida y uno generico.
- Claude no puede verificar esto sin hardware: marcar siempre "probar en dispositivo con mando".

## Errores comunes
| Sintoma | Causa probable |
|---|---|
| Los botones funcionan pero los sticks no | Falta `Activity_OnGenericMotionEvent`, la libreria Generic Motion Event o `#Extends` de la Activity |
| El personaje se mueve solo | Zona muerta insuficiente o deriva del stick |
| Una pulsacion confirma varias cartas | Se usa "esta presionado" en vez de "recien presionado" |
| El D-pad no responde | Llega como eje hat y no como KeyCode (leer ambos) |
| Tras reconectar no responde | No se re-inicializo la lectura del mando |
| Se ven controles tactiles con mando activo | Falta la logica de "dispositivo activo" |

## Entrega
1) `InputManager` con acciones logicas y estado, 2) movimiento y una accion con mando, 3) navegacion con foco en la pantalla de cartas, 4) deteccion de desconexion, 5) ajustes y remapeo. Marcar "verificar" en cualquier firma de la clase GamePad o JavaObject no confirmada en la version instalada.
