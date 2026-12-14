B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=9.9
@EndOfDesignText@
' ============================================================
' Starter.bas (Service Module)
' Responsabilidad ÚNICA: mantener vivo el estado global
' que todas las Activities necesitan compartir:
'   - el usuario que inició sesión
'   - la única instancia de la base de datos
' ============================================================

Sub Process_Globals
	' Process_Globals vive mientras la app esté abierta,
	' sin importar qué Activity esté activa en este momento
	Public usuarioActual As String = ""
	
	' ── ESTADO DE JEFES MAVERICK (STAGE SELECT) ──
	Public jefesDerrotados As List  ' Lista de enteros (1 a 8) de jefes derrotados
	
	' ── META-PROGRESIÓN PERMANENTE (CHIPS Y PERKS) ──
	Public chipsRun      As Int   = 0
	Public chipsTotales  As Int   = 0
	Public permBonusHP   As Int   = 0
	Public permBonusCrit As Float = 0.0
	Public permBonusDash As Float = 0.0
	
	' Nuevas variables para las mejoras adicionales
	Public velMovBonus        As Float   = 0.0   ' SPEED BOOST
	Public cooldownReduccion  As Float   = 0.0   ' RAPID FIRE (distinto de cargaReduccion)
	Public proyTamanoBonus    As Float   = 0.0   ' MEGA SIZE
	Public doubleDash         As Boolean = False  ' DOUBLE DASH
	Public autoShoot          As Boolean = False  ' AUTO SHOOT
	Public critico            As Boolean = False  ' CRITICAL HIT
	Public regenActiva        As Boolean = False  ' REGEN PASIVA
	Public vidaFullGrande     As Boolean = False  ' FULL TANK pendiente
	Private regenTimer        As Int     = 0      ' contador interno de regeneración
	
	Public MiDB          As ClaseDb
	
	Public modoControl         As String  = "MANDO"   ' "MANDO" (default para gamepad) o "TACTIL"
	Public modoTutorialCuphead As Boolean = False
	Public nivelActual       As Int     = 0      ' nivel en curso (0: Tutorial Ciudad, 1-8: Jefes Maverick)
	Public mejorasIniciadas  As Boolean = False  ' bandera de init de la lista
	Public mejorasActivas    As List            ' IDs de mejoras elegidas

	' Efectos acumulados por mejoras
	Public multDano          As Float   = 1.0
	Public vidaMaxBonus      As Int     = 0
	Public cargaReduccion    As Float   = 0.0
	Public velProyBonus      As Float   = 0.0
	Public dashBonus         As Float   = 0.0

	' Poderes especiales
	Public tieneDoble        As Boolean = False
	Public tieneAbanico      As Boolean = False
	Public tienePerforante   As Boolean = False
	Public invulnDash        As Boolean = False
	Public tieneEscudo       As Boolean = False
	Public superBuster       As Boolean = False
	Public vidaFullPendiente As Boolean = False   ' se aplica al iniciar siguiente nivel

	' ── MEJORAS: RÁFAGA Y DISPAROS ELEMENTALES ──
	Public burstFire             As Int     = 0           ' 0=normal, 1=+1 disparo seguido (ráfaga x2), 2=ráfaga x3
	Public elementoActivo        As String  = "NINGUNO"   ' "NINGUNO", "HIELO", "FUEGO", "RAYO"
	Public fusionActiva          As String  = "NINGUNO"   ' "NINGUNO", "VAPOR_TERMICO", "PLASMA_NOVA", "SUPERCONDUCTOR"
	Public criticoChance         As Float   = 0.0         ' 0.25 (25%), 0.50 (50%), 0.75 (75%)
	Public elementosDesbloqueados As List                  ' Historial de elementos obtenidos en este run

	' ── SUB-ARMA / GIGA ATTACK DEFINITIVO ──
	Public energiaGiga    As Float = 0.0
	Public energiaGigaMax As Float = 100.0
End Sub

Sub Service_Create
	MiDB.Initialize
	' Inicializar listas globales al arrancar la app
	mejorasActivas.Initialize
	elementosDesbloqueados.Initialize
	jefesDerrotados.Initialize
	jefesDerrotados.Clear
	mejorasIniciadas = True
End Sub

Sub Service_Start (StartingIntent As Intent)
End Sub

Sub Service_Destroy
End Sub

Public Sub ResetearRun
	Dim preserveTutorial As Boolean = modoTutorialCuphead
	velMovBonus       = 0.0
	cooldownReduccion = 0.0
	proyTamanoBonus   = 0.0
	doubleDash        = False
	autoShoot         = False
	critico           = False
	criticoChance     = 0.0
	regenActiva       = False
	vidaFullGrande    = False
	regenTimer        = 0
	modoTutorialCuphead = preserveTutorial
	nivelActual       = 0
	multDano          = 1.0
	vidaMaxBonus      = 0
	cargaReduccion    = 0.0
	velProyBonus      = 0.0
	dashBonus         = 0.0
	tieneDoble        = False
	tieneAbanico      = False
	tienePerforante   = False
	invulnDash        = False
	tieneEscudo       = False
	superBuster       = False
	vidaFullPendiente = False
	burstFire         = 0
	elementoActivo    = "NINGUNO"
	fusionActiva      = "NINGUNO"
	energiaGiga       = 0.0
	energiaGigaMax    = 100.0

	If mejorasActivas.IsInitialized = False Then
		mejorasActivas.Initialize
	Else
		mejorasActivas.Clear
	End If

	If elementosDesbloqueados.IsInitialized = False Then
		elementosDesbloqueados.Initialize
	Else
		elementosDesbloqueados.Clear
	End If

	If jefesDerrotados.IsInitialized = False Then
		jefesDerrotados.Initialize
	Else
		jefesDerrotados.Clear
	End If

	mejorasIniciadas  = True
	chipsRun          = 0
	CargarPerksUsuario(usuarioActual)
	Log("Run reseteado — datos globales inicializados con perks y progreso sincronizados")
End Sub

' ============================================================
' CargarPerksUsuario — lee datos de SQLite (perks y progreso)
' ============================================================
Public Sub CargarPerksUsuario(usuario As String)
	If usuario = "" Then Return
	If MiDB.IsInitialized = False Then Return
	Dim m As Map = MiDB.ObtenerPerks(usuario)
	chipsTotales  = m.Get("chips")
	permBonusHP   = m.Get("upgrade_hp") * 2          ' +2 HP por nivel de perk
	permBonusCrit = m.Get("upgrade_crit") * 0.05     ' +5% probabilidad crítica por nivel
	permBonusDash = m.Get("upgrade_dash") * 0.15     ' +15% velocidad de Dash por nivel
	Log("Perks cazador: HP+" & permBonusHP & " Crit+" & permBonusCrit & " Dash+" & permBonusDash & " Chips=" & chipsTotales)
	CargarProgresoUsuario(usuario)
End Sub

' ============================================================
' CargarProgresoUsuario — sincroniza progreso y jefes desde SQLite
' ============================================================
Public Sub CargarProgresoUsuario(usuario As String)
	If usuario = "" Or MiDB.IsInitialized = False Then Return
	Dim mProg As Map = MiDB.ObtenerProgreso(usuario)
	If mProg.ContainsKey("jefes_derrotados") Then
		Dim lst As List = mProg.Get("jefes_derrotados")
		If lst.IsInitialized Then
			jefesDerrotados = lst
		End If
	End If
	Log("Progreso cargado para " & usuario & " — Jefes derrotados: " & ContarJefesDerrotados)
End Sub

' ============================================================
' GESTIÓN DE JEFES MAVERICK DERROTADOS (STAGE SELECT)
' ============================================================
Public Sub MarcarJefeDerrotado(idJefe As Int)
	If idJefe < 1 Or idJefe > 8 Then Return
	If jefesDerrotados.IsInitialized = False Then jefesDerrotados.Initialize
	If jefesDerrotados.IndexOf(idJefe) = -1 Then
		jefesDerrotados.Add(idJefe)
	End If
	' Persistir de inmediato en SQLite (para estadísticas/armas sin restringir reingreso a niveles)
	If usuarioActual <> "" And MiDB.IsInitialized Then
		MiDB.GuardarJefesDerrotados(usuarioActual, jefesDerrotados)
	End If
	Log("Jefe " & idJefe & " marcado como DERROTADO (modo pruebas: acceso libre garantizado). Total vencidos: " & jefesDerrotados.Size)
End Sub

Public Sub EstaJefeDerrotado(idJefe As Int) As Boolean
	Return False   ' Modo pruebas activo: ningún nivel queda bloqueado
End Sub

Public Sub TodosJefesDerrotados As Boolean
	If jefesDerrotados.IsInitialized = False Then Return False
	For i = 1 To 8
		If jefesDerrotados.IndexOf(i) = -1 Then Return False
	Next
	Return True
End Sub

Public Sub ContarJefesDerrotados As Int
	If jefesDerrotados.IsInitialized = False Then Return 0
	Return jefesDerrotados.Size
End Sub

Public Sub DesbloquearElemento(elem As String)
	elementoActivo = elem
	If elementosDesbloqueados.IsInitialized = False Then elementosDesbloqueados.Initialize
	If elementosDesbloqueados.IndexOf(elem) = -1 Then
		elementosDesbloqueados.Add(elem)
	End If
	Log("Elemento " & elem & " activado y desbloqueado en Starter. Total: " & elementosDesbloqueados.Size)
End Sub

' ============================================================
' Vibrar — respuesta háptica segura ante impactos y habilidades
' ============================================================
Public Sub Vibrar(milisegundos As Long)
	Try
		Dim pv As PhoneVibrate
		pv.Vibrate(milisegundos)
	Catch
		' Dispositivo sin soporte de vibración
	End Try
End Sub
