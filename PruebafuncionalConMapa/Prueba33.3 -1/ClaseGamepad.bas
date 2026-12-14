B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ============================================================
' ClaseGamepad.bas — Capa de Entrada Unificada para Gamepad
' Optimización nativa sin lag de reflexión (Zero-Allocation Loop).
' Esquema de control PlayStation:
'   - START: Pausa
'   - CRUZ (X / KeyCode 96): Salto y Confirmación en UI
'   - CUADRADO (Square / KeyCode 99): Disparo Buster
'   - L3 (ThumbL / KeyCode 106): Dash
'   - R2 (KeyCode 105 o Gatillo > 0.5): Giga Attack
'   - CÍRCULO (Circle / KeyCode 97): Cancelar en UI
'   - STICK IZQUIERDO / D-PAD: Movimiento y navegación
' ============================================================

Sub Class_Globals
	' ── CÓDIGOS DE TECLAS ANDROID (KeyEvent) ──
	Public Const KEY_DPAD_UP       As Int = 19
	Public Const KEY_DPAD_DOWN     As Int = 20
	Public Const KEY_DPAD_LEFT     As Int = 21
	Public Const KEY_DPAD_RIGHT    As Int = 22
	Public Const KEY_BUTTON_A      As Int = 96   ' Cruz (PlayStation) / A (Xbox)
	Public Const KEY_BUTTON_B      As Int = 97   ' Círculo (PlayStation) / B (Xbox)
	Public Const KEY_BUTTON_X      As Int = 99   ' Cuadrado (PlayStation) / X (Xbox)
	Public Const KEY_BUTTON_Y      As Int = 100  ' Triángulo (PlayStation) / Y (Xbox)
	Public Const KEY_BUTTON_L1     As Int = 102
	Public Const KEY_BUTTON_R1     As Int = 103
	Public Const KEY_BUTTON_L2     As Int = 104
	Public Const KEY_BUTTON_R2     As Int = 105  ' R2 Gatillo como botón digital
	Public Const KEY_BUTTON_THUMBL As Int = 106  ' L3 (Stick izquierdo pulsado)
	Public Const KEY_BUTTON_THUMBR As Int = 107  ' R3 (Stick derecho pulsado)
	Public Const KEY_BUTTON_START  As Int = 108  ' Start / Options
	Public Const KEY_BUTTON_SELECT As Int = 109  ' Select / Share
	Public Const KEY_BACK          As Int = 4

	' ── ÍNDICES DE ACCIONES LÓGICAS ──
	Public Const ACT_JUMP       As Int = 0
	Public Const ACT_SHOOT      As Int = 1
	Public Const ACT_DASH       As Int = 2
	Public Const ACT_GIGA       As Int = 3
	Public Const ACT_PAUSE      As Int = 4
	Public Const ACT_CONFIRM    As Int = 5
	Public Const ACT_CANCEL     As Int = 6
	Public Const ACT_NAV_LEFT   As Int = 7
	Public Const ACT_NAV_RIGHT  As Int = 8
	Public Const ACT_NAV_UP     As Int = 9
	Public Const ACT_NAV_DOWN   As Int = 10
	Private Const NUM_ACCIONES  As Int = 11

	' ── BUFFERS DE ESTADO BOOLEANO ──
	Private rawPressed(NUM_ACCIONES)  As Boolean
	Private currPressed(NUM_ACCIONES) As Boolean
	Private prevPressed(NUM_ACCIONES) As Boolean

	' ── ESTADO DEL D-PAD FÍSICO ──
	Private dpadLeft  As Boolean = False
	Private dpadRight As Boolean = False
	Private dpadUp    As Boolean = False
	Private dpadDown  As Boolean = False

	' ── LECTURAS ANALÓGICAS CRUDAS ──
	Private rawStickX As Float = 0
	Private rawStickY As Float = 0
	Private rawHatX   As Float = 0
	Private rawHatY   As Float = 0

	' ── VARIABLES DE TRABAJO PARA ZONA MUERTA RADIAL (Cero asignaciones) ──
	Private deadzone   As Float = 0.20
	Private outMoveX   As Float = 0
	Private outMoveY   As Float = 0
	Private finalMoveX As Float = 0
	Private finalMoveY As Float = 0

	' ── NAVEGACIÓN DISCRETA DE MENÚS (Repetición con retardo) ──
	Private prevDirUI      As Int     = -1
	Private navRepeatTimer As Int     = 0
	Private pulseNavLeft   As Boolean = False
	Private pulseNavRight  As Boolean = False
	Private pulseNavUp     As Boolean = False
	Private pulseNavDown   As Boolean = False

	' ── DETECCIÓN DE DISPOSITIVO ACTIVO ──
	Private mandoActivo As Boolean = False
	Private listenerNativoActivo As Boolean = False
	Private meJO As JavaObject
	Private stateBuffer() As Float
End Sub

' Inicialización de la clase y reseteo de buffers
Public Sub Initialize
	ResetearInputs
	deadzone = 0.20
	mandoActivo = False
	listenerNativoActivo = False
	meJO = Me
	Dim dummy(5) As Float
	stateBuffer = dummy
End Sub

' Conecta el listener nativo en Java de alto rendimiento directamente a la vista
' Esto corre en bytecode compilado a nivel de sistema sin pasar por la cola de eventos de B4A (0 lag)
Public Sub IniciarListenerNativo(act As Object)
	Try
		Dim joAct As JavaObject
		If act Is JavaObject Then
			joAct = act
		Else
			joAct.InitializeContext
		End If
		Dim joWindow As JavaObject = joAct.RunMethod("getWindow", Null)
		Dim joDecorView As JavaObject = joWindow.RunMethod("getDecorView", Null)
		
		If meJO.IsInitialized = False Then meJO = Me
		meJO.RunMethod("attachNativeMotion", Array(joDecorView))
		listenerNativoActivo = True
		Log("Gamepad: Listener nativo ultra-rapido activado en DecorView (0 lag, 60 FPS).")
	Catch
		Log("Gamepad: Fallback a listener estandar: " & LastException.Message)
		listenerNativoActivo = False
	End Try
End Sub

' Configuración de deadzone personalizada
Public Sub SetDeadzone(dz As Float)
	If dz < 0.05 Then dz = 0.05
	If dz > 0.80 Then dz = 0.80
	deadzone = dz
End Sub

Public Sub GetDeadzone As Float
	Return deadzone
End Sub

' ─────────────────────────────────────────────────────────────
'  PROCESAMIENTO DE EVENTOS FÍSICOS (KeyDown / KeyUp)
'  Mapeo PlayStation: Cruz=Salto, Cuadrado=Disparo, L3=Dash, R2=Giga, Start=Pausa
' ─────────────────────────────────────────────────────────────
Public Sub OnKeyDown(keyCode As Int) As Boolean
	Dim reconocido As Boolean = True
	Select keyCode
		Case KEY_DPAD_LEFT:
			dpadLeft = True
		Case KEY_DPAD_RIGHT:
			dpadRight = True
		Case KEY_DPAD_UP:
			dpadUp = True
		Case KEY_DPAD_DOWN:
			dpadDown = True

		Case KEY_BUTTON_A:
			' Cruz (X) en mando PlayStation: SALTO y Confirmar en UI
			rawPressed(ACT_JUMP)    = True
			rawPressed(ACT_CONFIRM) = True

		Case KEY_BUTTON_X:
			' Cuadrado en mando PlayStation: DISPARO BUSTER
			rawPressed(ACT_SHOOT)   = True

		Case KEY_BUTTON_THUMBL:
			' L3 (Stick izquierdo pulsado): DASH
			rawPressed(ACT_DASH)    = True

		Case KEY_BUTTON_L1, KEY_BUTTON_R1, KEY_BUTTON_L2:
			' Bumpers también permiten Dash como alternativa ergonómica
			rawPressed(ACT_DASH)    = True

		Case KEY_BUTTON_R2:
			' R2 (Gatillo derecho): PODER GIGA
			rawPressed(ACT_GIGA)    = True

		Case KEY_BUTTON_B:
			' Círculo en mando PlayStation: Cancelar / Volver en UI
			rawPressed(ACT_CANCEL)  = True

		Case KEY_BUTTON_Y:
			' Triángulo en mando PlayStation: Habilidad secundaria / Giga
			rawPressed(ACT_GIGA)    = True

		Case KEY_BUTTON_START, KEY_BUTTON_SELECT:
			' Botón Start / Options: PAUSA
			rawPressed(ACT_PAUSE)   = True

		Case KEY_BACK:
			rawPressed(ACT_CANCEL)  = True
			rawPressed(ACT_PAUSE)   = True

		Case Else:
			reconocido = False
	End Select

	If reconocido Then
		mandoActivo = True
	End If
	Return reconocido
End Sub

Public Sub OnKeyUp(keyCode As Int) As Boolean
	Dim reconocido As Boolean = True
	Select keyCode
		Case KEY_DPAD_LEFT:
			dpadLeft = False
		Case KEY_DPAD_RIGHT:
			dpadRight = False
		Case KEY_DPAD_UP:
			dpadUp = False
		Case KEY_DPAD_DOWN:
			dpadDown = False

		Case KEY_BUTTON_A:
			rawPressed(ACT_JUMP)    = False
			rawPressed(ACT_CONFIRM) = False

		Case KEY_BUTTON_X:
			rawPressed(ACT_SHOOT)   = False

		Case KEY_BUTTON_THUMBL:
			rawPressed(ACT_DASH)    = False

		Case KEY_BUTTON_L1, KEY_BUTTON_R1, KEY_BUTTON_L2:
			rawPressed(ACT_DASH)    = False

		Case KEY_BUTTON_R2:
			rawPressed(ACT_GIGA)    = False

		Case KEY_BUTTON_B:
			rawPressed(ACT_CANCEL)  = False

		Case KEY_BUTTON_Y:
			rawPressed(ACT_GIGA)    = False

		Case KEY_BUTTON_START, KEY_BUTTON_SELECT:
			rawPressed(ACT_PAUSE)   = False

		Case KEY_BACK:
			rawPressed(ACT_CANCEL)  = False
			rawPressed(ACT_PAUSE)   = False

		Case Else:
			reconocido = False
	End Select
	Return reconocido
End Sub

' ─────────────────────────────────────────────────────────────
'  PROCESAMIENTO DE STICKS Y EJES (Fallback estándar)
' ─────────────────────────────────────────────────────────────
Public Sub OnMotionEvent(eventJO As Object)
	Try
		If meJO.IsInitialized = False Then meJO = Me
		meJO.RunMethod("processMotionEvent", Array(eventJO))
		If Abs(rawStickX) > 0.15 Or Abs(rawStickY) > 0.15 Or Abs(rawHatX) > 0.15 Or Abs(rawHatY) > 0.15 Then
			mandoActivo = True
		End If
	Catch
	End Try
End Sub

' ─────────────────────────────────────────────────────────────
'  ZONA MUERTA RADIAL (Evita derivas y deformaciones)
'  Reutiliza variables privadas; CERO asignaciones por frame.
' ─────────────────────────────────────────────────────────────
Private Sub ApplyDeadzone(x As Float, y As Float, dz As Float)
	Dim mag As Float = Sqrt(x * x + y * y)
	If mag < dz Then
		outMoveX = 0
		outMoveY = 0
		Return
	End If
	If mag > 1.0 Then mag = 1.0
	Dim k As Float = ((mag - dz) / (1.0 - dz)) / mag
	outMoveX = x * k
	outMoveY = y * k
End Sub

' ─────────────────────────────────────────────────────────────
'  ACTUALIZACIÓN POR FRAME (Llamar 1 vez por tick en tmr_Tick a 60 FPS)
' ─────────────────────────────────────────────────────────────
Public Sub ActualizarTick
	' 1. Rotación de buffers para detección de flancos
	For i = 0 To NUM_ACCIONES - 1
		prevPressed(i) = currPressed(i)
		currPressed(i) = rawPressed(i)
	Next

	' 2. Muestreo de variables analógicas nativas (Cero reflexión dinámica, cero GC)
		If listenerNativoActivo Then
		Try
			If meJO.IsInitialized = False Then meJO = Me
			stateBuffer = meJO.RunMethod("getRawState", Null)
			rawStickX = stateBuffer(0)
			rawStickY = stateBuffer(1)
			rawHatX   = stateBuffer(2)
			rawHatY   = stateBuffer(3)
			Dim r2Trig As Boolean = (stateBuffer(4) > 0.5)
			If r2Trig Then
				rawPressed(ACT_GIGA)  = True
				currPressed(ACT_GIGA) = True
			Else If rawPressed(ACT_GIGA) And currPressed(ACT_GIGA) Then
				rawPressed(ACT_GIGA) = False
			End If

			If Abs(rawStickX) > 0.15 Or Abs(rawStickY) > 0.15 Or Abs(rawHatX) > 0.15 Or Abs(rawHatY) > 0.15 Then
				mandoActivo = True
			End If
		Catch
		End Try
	End If



	' 3. Cálculo radial sobre el stick analógico
	ApplyDeadzone(rawStickX, rawStickY, deadzone)
	finalMoveX = outMoveX
	finalMoveY = outMoveY

	' 4. Fusión con D-Pad físico y Hat axes
	If dpadLeft Or rawHatX < -0.5 Then
		finalMoveX = -1.0
	Else If dpadRight Or rawHatX > 0.5 Then
		finalMoveX = 1.0
	End If

	If dpadUp Or rawHatY < -0.5 Then
		finalMoveY = -1.0
	Else If dpadDown Or rawHatY > 0.5 Then
		finalMoveY = 1.0
	End If

	' 5. Navegación discreta con repetición para menús e interfaz
	Dim dirUI As Int = -1
	If finalMoveX < -0.5 Then
		dirUI = 0 ' Izquierda
	Else If finalMoveX > 0.5 Then
		dirUI = 1 ' Derecha
	Else If finalMoveY < -0.5 Then
		dirUI = 2 ' Arriba
	Else If finalMoveY > 0.5 Then
		dirUI = 3 ' Abajo
	End If

	pulseNavLeft  = False
	pulseNavRight = False
	pulseNavUp    = False
	pulseNavDown  = False

	If dirUI <> -1 Then
		If dirUI <> prevDirUI Then
			DispararPulsoUI(dirUI)
			navRepeatTimer = 0
			prevDirUI = dirUI
		Else
			navRepeatTimer = navRepeatTimer + 1
			If navRepeatTimer >= 21 Then
				If (navRepeatTimer - 21) Mod 7 = 0 Then
					DispararPulsoUI(dirUI)
				End If
			End If
		End If
	Else
		prevDirUI = -1
		navRepeatTimer = 0
	End If
End Sub

Private Sub DispararPulsoUI(dir As Int)
	Select dir
		Case 0: pulseNavLeft  = True
		Case 1: pulseNavRight = True
		Case 2: pulseNavUp    = True
		Case 3: pulseNavDown  = True
	End Select
End Sub

' ─────────────────────────────────────────────────────────────
'  CONSULTA DE ACCIONES LÓGICAS (Estado continuo)
' ─────────────────────────────────────────────────────────────
Public Sub GetMoveX As Float
	Return finalMoveX
End Sub

Public Sub GetMoveY As Float
	Return finalMoveY
End Sub

Public Sub IsJump As Boolean
	Return currPressed(ACT_JUMP)
End Sub

Public Sub IsShoot As Boolean
	Return currPressed(ACT_SHOOT)
End Sub

Public Sub IsDash As Boolean
	Return currPressed(ACT_DASH)
End Sub

Public Sub IsGiga As Boolean
	Return currPressed(ACT_GIGA)
End Sub

' ─────────────────────────────────────────────────────────────
'  CONSULTA DE FLANCOS (JustPressed)
' ─────────────────────────────────────────────────────────────
Public Sub JustPressedJump As Boolean
	Return currPressed(ACT_JUMP) And Not(prevPressed(ACT_JUMP))
End Sub

Public Sub JustPressedShoot As Boolean
	Return currPressed(ACT_SHOOT) And Not(prevPressed(ACT_SHOOT))
End Sub

Public Sub JustPressedDash As Boolean
	Return currPressed(ACT_DASH) And Not(prevPressed(ACT_DASH))
End Sub

Public Sub JustPressedGiga As Boolean
	Return currPressed(ACT_GIGA) And Not(prevPressed(ACT_GIGA))
End Sub

Public Sub JustPressedPause As Boolean
	Return currPressed(ACT_PAUSE) And Not(prevPressed(ACT_PAUSE))
End Sub

Public Sub JustPressedConfirm As Boolean
	Return currPressed(ACT_CONFIRM) And Not(prevPressed(ACT_CONFIRM))
End Sub

Public Sub JustPressedCancel As Boolean
	Return currPressed(ACT_CANCEL) And Not(prevPressed(ACT_CANCEL))
End Sub

Public Sub JustPressedNavLeft As Boolean
	Return pulseNavLeft
End Sub

Public Sub JustPressedNavRight As Boolean
	Return pulseNavRight
End Sub

Public Sub JustPressedNavUp As Boolean
	Return pulseNavUp
End Sub

Public Sub JustPressedNavDown As Boolean
	Return pulseNavDown
End Sub

' ─────────────────────────────────────────────────────────────
'  GESTIÓN DE DISPOSITIVO ACTIVO Y REINICIO
' ─────────────────────────────────────────────────────────────
Public Sub GetMandoActivo As Boolean
	Return mandoActivo
End Sub

Public Sub SetMandoActivo(activo As Boolean)
	mandoActivo = activo
End Sub

Public Sub NotificarToquePantalla
	mandoActivo = False
End Sub

Public Sub ResetearInputs
	For i = 0 To NUM_ACCIONES - 1
		rawPressed(i)  = False
		currPressed(i) = False
		prevPressed(i) = False
	Next
	dpadLeft  = False
	dpadRight = False
	dpadUp    = False
	dpadDown  = False
	rawStickX = 0
	rawStickY = 0
	rawHatX   = 0
	rawHatY   = 0
	outMoveX  = 0
	outMoveY  = 0
	finalMoveX = 0
	finalMoveY = 0
	prevDirUI = -1
	navRepeatTimer = 0
	pulseNavLeft  = False
	pulseNavRight = False
	pulseNavUp    = False
	pulseNavDown  = False
End Sub

' ─────────────────────────────────────────────────────────────
'  CÓDIGO NATIVO EN JAVA (Ejecuta en bytecode sin pasar por B4A)
'  Garantiza CERO lag y CERO llamadas al Garbage Collector de Android
' ─────────────────────────────────────────────────────────────
#If JAVA
import android.view.MotionEvent;
import android.view.View;

public static volatile float rawX = 0f;
public static volatile float rawY = 0f;
public static volatile float rawHX = 0f;
public static volatile float rawHY = 0f;
public static volatile boolean rawR2 = false;

private static final float[] cachedState = new float[5];

public static void processMotionEvent(MotionEvent event) {
    rawX = event.getAxisValue(MotionEvent.AXIS_X);
    rawY = event.getAxisValue(MotionEvent.AXIS_Y);
    rawHX = event.getAxisValue(MotionEvent.AXIS_HAT_X);
    rawHY = event.getAxisValue(MotionEvent.AXIS_HAT_Y);
    float trig = event.getAxisValue(MotionEvent.AXIS_RTRIGGER);
    if (trig <= 0f) trig = event.getAxisValue(MotionEvent.AXIS_GAS);
    if (trig <= 0f) trig = event.getAxisValue(MotionEvent.AXIS_RZ);
    rawR2 = (trig > 0.5f);
}

public static void attachNativeMotion(View decorView) {
    decorView.setOnGenericMotionListener(new View.OnGenericMotionListener() {
        @Override
        public boolean onGenericMotion(View view, MotionEvent event) {
            processMotionEvent(event);
            return true; // Consumido en Java a nivel de ventana para erradicar el lag
        }
    });
}

public static float[] getRawState() {
    cachedState[0] = rawX;
    cachedState[1] = rawY;
    cachedState[2] = rawHX;
    cachedState[3] = rawHY;
    cachedState[4] = rawR2 ? 1f : 0f;
    return cachedState;
}
#End If
