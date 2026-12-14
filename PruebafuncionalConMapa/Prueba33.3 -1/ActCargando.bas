B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=13.4
@EndOfDesignText@
#Region Activity Attributes
    #FullScreen: True
    #IncludeTitle: False
#End Region

' ============================================================
' ActCargando.bas
' Responsabilidad ÚNICA: barra de progreso de 2.5s y navegar al juego
' ============================================================

Sub Process_Globals
End Sub

Sub Globals
	Dim tmrCarga          As Timer
	Dim ticksTranscurridos As Int = 0
	Private pbCarga As ProgressBar
End Sub

' ─────────────────────────────────────────────────────────────
Sub Activity_Create(FirstTime As Boolean)
	Activity.LoadLayout("cargando")

	' Resetear siempre, por seguridad
	ticksTranscurridos = 0
	pbCarga.Progress   = 0

	' Crear e iniciar el timer
	tmrCarga.Initialize("tmrCarga", 50)   ' 50ms por tick
	tmrCarga.Enabled = True
End Sub

' ─────────────────────────────────────────────────────────────
' Cada tick (50ms) avanza la barra y cuenta hacia 2.5 segundos
' ─────────────────────────────────────────────────────────────
Sub tmrCarga_Tick
	ticksTranscurridos = ticksTranscurridos + 1

	' Progreso 0 → 100 en 50 ticks
	Dim pct As Int = Min(100, ticksTranscurridos * 2)
	pbCarga.Progress = pct

	' Al llegar a 50 ticks (2.5 segundos) → ir al juego
	If ticksTranscurridos >= 50 Then
		tmrCarga.Enabled = False
		IrAlJuego
	End If
End Sub

' ─────────────────────────────────────────────────────────────
Private Sub IrAlJuego
	StartActivity(ActJuego)
	Activity.Finish   ' ← CRÍTICO: destruir esta Activity del historial
	'   sin esto la segunda sesión queda congelada
End Sub

' ─────────────────────────────────────────────────────────────
' Safety net: si por algún motivo esta Activity es reanudada
' en lugar de creada de nuevo, reiniciar todo desde cero
' ─────────────────────────────────────────────────────────────
Sub Activity_Resume
	ticksTranscurridos = 0
	pbCarga.Progress   = 0
	If  tmrCarga.IsInitialized = False Then
		tmrCarga.Initialize("tmrCarga", 50)
	End If
	tmrCarga.Enabled = True
End Sub

Sub Activity_Pause(UserClosed As Boolean)
	' Apagar el timer al perder el foco para no malgastar recursos
	tmrCarga.Enabled = False
End Sub
