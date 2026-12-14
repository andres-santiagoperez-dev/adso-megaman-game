B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ============================================================
' ClaseMejoras.bas — 20 mejoras, algunas apilables hasta 3x
' ============================================================

Sub Class_Globals
	' Rareza
	Public COMUN As Int = 0
	Public RARA  As Int = 1
	Public EPICA As Int = 2

	' IDs originales (1-12)
	Public ID_DANO_UP      As Int = 1
	Public ID_VIDA_UP      As Int = 2
	Public ID_CARGA_RAPIDA As Int = 3
	Public ID_VEL_PROY     As Int = 4
	Public ID_DASH_PLUS    As Int = 5
	Public ID_VIDA_FULL    As Int = 6
	Public ID_DOBLE        As Int = 7
	Public ID_ABANICO      As Int = 8
	Public ID_PERFORANTE   As Int = 9
	Public ID_INVULN_DASH  As Int = 10
	Public ID_ESCUDO       As Int = 11
	Public ID_SUPER_BUSTER As Int = 12

	' IDs nuevos (13-20)
	Public ID_RAPID_FIRE   As Int = 13   ' disparo más rápido entre balas (común, stack 2x)
	Public ID_SPEED_BOOST  As Int = 14   ' velocidad de movimiento (común, stack 2x)
	Public ID_MEGA_SIZE    As Int = 15   ' proyectiles más grandes (común, no stack)
	Public ID_DOUBLE_DASH  As Int = 16   ' doble dash seguido (rara, no stack)
	Public ID_AUTO_SHOOT   As Int = 17   ' dispara al alcanzar nivel de carga (rara, no stack)
	Public ID_CRITICAL     As Int = 18   ' +25% de probabilidad de daño crítico (rara, stack 3x -> 25%, 50%, 75%)
	Public ID_FULL_TANK    As Int = 19   ' +8 HP máximo (épica, no stack)
	Public ID_REGEN        As Int = 20   ' regenera 1 HP cada 5 segundos (épica, no stack)

	' IDs Ráfaga y Elementales (21-24)
	Public ID_BURST_FIRE     As Int = 21   ' +1 disparo de seguido (ráfaga continua x2, stack 3x)
	Public ID_ICE_BUSTER     As Int = 22   ' Disparo de Hielo: ralentiza y congela
	Public ID_FIRE_BUSTER    As Int = 23   ' Disparo de Fuego: quemadura y daño continuo DoT
	Public ID_THUNDER_BUSTER As Int = 24   ' Disparo de Rayo: aturde con descarga eléctrica

	' IDs Fusiones Elementales Especiales (25-27)
	Public ID_FUSION_VAPOR     As Int = 25   ' Hielo + Fuego: Vapor Térmico
	Public ID_FUSION_PLASMA    As Int = 26   ' Fuego + Rayo: Plasma Nova
	Public ID_FUSION_SUPERCOND As Int = 27   ' Hielo + Rayo: Superconductor

	' Límites de slots y módulos soportables por el personaje
	Public SLOTS_TOTALES_MAX   As Int = 8
	Public MAX_SLOTS_COMUN     As Int = 4
	Public MAX_SLOTS_RARA      As Int = 3
	Public MAX_SLOTS_EPICA     As Int = 2

	Private pool As List
End Sub

' ============================================================
Public Sub Initialize
	pool.Initialize

	' id, nombre, descripcion, rareza, maxStack
	'   maxStack=1 → no repetible
	'   maxStack=3 → se puede elegir hasta 3 veces
	Ag(ID_DANO_UP,          "MEGABUSTER +",   "+50% dano en todos los disparos",       COMUN, 3)
	Ag(ID_VIDA_UP,          "ENERGY TANK",    "+4 puntos de vida maximos",             COMUN, 3)
	Ag(ID_CARGA_RAPIDA,     "QUICK CHARGE",   "Carga el disparo 30% mas rapido",       COMUN, 2)
	Ag(ID_VEL_PROY,         "SONIC BUSTER",   "+40% velocidad de proyectiles",         COMUN, 2)
	Ag(ID_DASH_PLUS,        "HYPER DASH",     "Dash mas veloz y mayor alcance",        COMUN, 2)
	Ag(ID_VIDA_FULL,        "RESTORE ENERGY", "Recupera toda la vida al inicio",       COMUN, 1)
	Ag(ID_RAPID_FIRE,       "RAPID FIRE",     "Cooldown de disparo -25%",              COMUN, 2)
	Ag(ID_SPEED_BOOST,      "SPEED BOOST",    "+15% velocidad de movimiento",          COMUN, 2)
	Ag(ID_MEGA_SIZE,        "MEGA SIZE",      "Proyectiles 40% mas grandes",           COMUN, 1)
	Ag(ID_BURST_FIRE,       "BURST FIRE",     "+1 disparo continuo por pulsacion",     RARA,  3)
	Ag(ID_DOBLE,            "DOUBLE SHOT",    "Dispara 2 proyectiles simultaneos",     RARA,  1)
	Ag(ID_ABANICO,          "SPREAD SHOT",    "Disparo en abanico de 3 direcciones",   RARA,  1)
	Ag(ID_PERFORANTE,       "PIERCE BUSTER",  "Proyectiles atraviesan enemigos",       RARA,  1)
	Ag(ID_ICE_BUSTER,       "ICE BUSTER",     "[ELEM: HIELO] Ralentiza y congela",     RARA,  1)
	Ag(ID_FIRE_BUSTER,      "FIRE BUSTER",    "[ELEM: FUEGO] Quema con dano continuo", RARA,  1)
	Ag(ID_THUNDER_BUSTER,   "THUNDER BUSTER", "[ELEM: RAYO] Aturde y electrocuta",     RARA,  1)
	Ag(ID_INVULN_DASH,      "PHANTOM DASH",   "Invulnerable durante el dash",          RARA,  1)
	Ag(ID_DOUBLE_DASH,      "DOUBLE DASH",    "Puede hacer dash dos veces seguidas",   RARA,  1)
	Ag(ID_AUTO_SHOOT,       "AUTO CHARGE",    "Dispara solo al alcanzar carga maxima", RARA,  1)
	Ag(ID_CRITICAL,         "CRITICAL HIT",   "+25% prob. de dano critico dorado",     RARA,  3)
	Ag(ID_ESCUDO,           "BARRIER FIELD",  "Absorbe 1 golpe sin recibir dano",      EPICA, 1)
	Ag(ID_SUPER_BUSTER,     "NOVA BUSTER",    "Disparo cargado hace x3 de dano",       EPICA, 1)
	Ag(ID_FULL_TANK,        "FULL TANK",      "+8 HP maximos al instante",             EPICA, 1)
	Ag(ID_REGEN,            "NANO REGEN",     "Regenera 1 HP cada 5 segundos",         EPICA, 1)
	Ag(ID_FUSION_VAPOR,     "THERMAL STEAM",  "[FUSION] Vapor gélido e ígneo letal",   EPICA, 1)
	Ag(ID_FUSION_PLASMA,    "PLASMA NOVA",    "[FUSION] Arcos ígneos en cadena",       EPICA, 1)
	Ag(ID_FUSION_SUPERCOND, "SUPERCONDUCTOR", "[FUSION] Congelación y descarga x3",    EPICA, 1)
End Sub

Private Sub Ag(id As Int, nombre As String, desc As String, rareza As Int, maxStack As Int)
	Dim m As Map : m.Initialize
	m.Put("id",       id)
	m.Put("nombre",   nombre)
	m.Put("desc",     desc)
	m.Put("rareza",   rareza)
	m.Put("maxStack", maxStack)
	pool.Add(m)
End Sub

' ── Contadores de ranuras y capacidad ────────────────────────
Public Sub ContarSlotsInstalados(rarezaFiltro As Int) As Int
	If Starter.mejorasIniciadas = False Or Starter.mejorasActivas.IsInitialized = False Then Return 0
	Dim mapaVistos As Map : mapaVistos.Initialize
	Dim i As Int
	For i = 0 To Starter.mejorasActivas.Size - 1
		Dim id As Int = Starter.mejorasActivas.Get(i)
		If mapaVistos.ContainsKey(id) = False Then
			mapaVistos.Put(id, True)
		End If
	Next
	Dim count As Int = 0
	For i = 0 To pool.Size - 1
		Dim m As Map = pool.Get(i)
		Dim idPool As Int = m.Get("id")
		Dim rPool  As Int = m.Get("rareza")
		If rPool = rarezaFiltro And mapaVistos.ContainsKey(idPool) Then
			count = count + 1
		End If
	Next
	Return count
End Sub

Public Sub ContarTotalSlotsInstalados As Int
	If Starter.mejorasIniciadas = False Or Starter.mejorasActivas.IsInitialized = False Then Return 0
	Dim mapaVistos As Map : mapaVistos.Initialize
	Dim i As Int
	For i = 0 To Starter.mejorasActivas.Size - 1
		Dim id As Int = Starter.mejorasActivas.Get(i)
		mapaVistos.Put(id, True)
	Next
	Return mapaVistos.Size
End Sub

Public Sub PuedeInstalarNuevoModulo(rareza As Int) As Boolean
	If ContarTotalSlotsInstalados >= SLOTS_TOTALES_MAX Then Return False
	Select Case rareza
		Case COMUN : Return ContarSlotsInstalados(COMUN) < MAX_SLOTS_COMUN
		Case RARA  : Return ContarSlotsInstalados(RARA) < MAX_SLOTS_RARA
		Case EPICA : Return ContarSlotsInstalados(EPICA) < MAX_SLOTS_EPICA
	End Select
	Return False
End Sub

' ============================================================
' GenerarOferta — 3 mejoras aleatorias respetando límites de slots
' Si esPostBoss = True, aumenta la probabilidad de Épicas/Legendarias al 70%-80%
' ============================================================
Public Sub GenerarOferta(nivel As Int, esPostBoss As Boolean) As List
	If Starter.mejorasIniciadas = False Then
		Starter.mejorasActivas.Initialize
		Starter.elementosDesbloqueados.Initialize
		Starter.mejorasIniciadas = True
	End If
	If Starter.mejorasActivas.IsInitialized = False Then Starter.mejorasActivas.Initialize
	If Starter.elementosDesbloqueados.IsInitialized = False Then Starter.elementosDesbloqueados.Initialize

	Dim disponiblesEpicas  As List : disponiblesEpicas.Initialize
	Dim disponiblesRaras   As List : disponiblesRaras.Initialize
	Dim disponiblesComunes As List : disponiblesComunes.Initialize

	Dim i As Int
	For i = 0 To pool.Size - 1
		Dim m      As Map = pool.Get(i)
		Dim r      As Int = m.Get("rareza")
		Dim id     As Int = m.Get("id")
		Dim maxSt  As Int = m.Get("maxStack")
		
		' 1. Si ya alcanzó el nivel máximo de esta mejora, omitir
		If YaTiene(id, maxSt) Then Continue

		' 2. Comprobar si sería un nuevo módulo o una mejora de nivel existente
		Dim countActual As Int = YaTieneCount(id)
		If countActual = 0 Then
			' Sería nuevo módulo: comprobar capacidad de ranuras
			If PuedeInstalarNuevoModulo(r) = False Then Continue
		End If

		' 3. No ofrecer el mismo elemento que ya está activo
		If id = ID_ICE_BUSTER     And Starter.elementoActivo = "HIELO" Then Continue
		If id = ID_FIRE_BUSTER    And Starter.elementoActivo = "FUEGO" Then Continue
		If id = ID_THUNDER_BUSTER And Starter.elementoActivo = "RAYO"  Then Continue

		' 4. Validar desbloqueo de fusiones elementales
		Dim esFusionValida As Boolean = False
		If id = ID_FUSION_VAPOR Then
			If Starter.elementosDesbloqueados.IndexOf("HIELO") <> -1 And Starter.elementosDesbloqueados.IndexOf("FUEGO") <> -1 Then
				esFusionValida = True
			Else
				Continue
			End If
		End If
		If id = ID_FUSION_PLASMA Then
			If Starter.elementosDesbloqueados.IndexOf("FUEGO") <> -1 And Starter.elementosDesbloqueados.IndexOf("RAYO") <> -1 Then
				esFusionValida = True
			Else
				Continue
			End If
		End If
		If id = ID_FUSION_SUPERCOND Then
			If Starter.elementosDesbloqueados.IndexOf("HIELO") <> -1 And Starter.elementosDesbloqueados.IndexOf("RAYO") <> -1 Then
				esFusionValida = True
			Else
				Continue
			End If
		End If

		' 5. Filtros de disponibilidad por fase/boss
		If r = EPICA And esPostBoss = False And esFusionValida = False And nivel < 2 Then Continue

		' Clasificar según rareza
		If r = EPICA Then
			disponiblesEpicas.Add(m)
		Else If r = RARA Then
			disponiblesRaras.Add(m)
		Else
			disponiblesComunes.Add(m)
		End If
	Next

	Dim oferta As List : oferta.Initialize

	If esPostBoss Then
		' ── SISTEMA PONDERADO POST-BOSS: 70%-80% PROBABILIDAD DE MEJORAS LEGENDARIAS ──
		' Garantizar al menos 1 legendaria si hay disponibles
		If disponiblesEpicas.Size > 0 Then
			Dim idxE As Int = Rnd(0, disponiblesEpicas.Size)
			oferta.Add(disponiblesEpicas.Get(idxE))
			disponiblesEpicas.RemoveAt(idxE)
		End If

		' Para las siguientes cartas (hasta completar 3):
		' Probabilidad ponderada del 75% (en el rango 70%-80%) para mejoras legendarias
		Do While oferta.Size < 3
			Dim tiraLegendaria As Boolean = False
			If disponiblesEpicas.Size > 0 Then
				Dim dado As Int = Rnd(1, 101)
				If dado <= 75 Then tiraLegendaria = True
			End If

			If tiraLegendaria And disponiblesEpicas.Size > 0 Then
				Dim idxE2 As Int = Rnd(0, disponiblesEpicas.Size)
				oferta.Add(disponiblesEpicas.Get(idxE2))
				disponiblesEpicas.RemoveAt(idxE2)
			Else If disponiblesRaras.Size > 0 Then
				Dim idxR As Int = Rnd(0, disponiblesRaras.Size)
				oferta.Add(disponiblesRaras.Get(idxR))
				disponiblesRaras.RemoveAt(idxR)
			Else If disponiblesComunes.Size > 0 Then
				Dim idxC As Int = Rnd(0, disponiblesComunes.Size)
				oferta.Add(disponiblesComunes.Get(idxC))
				disponiblesComunes.RemoveAt(idxC)
			Else
				Exit
			End If
		Loop
	Else
		' Avance estándar (si no fue combate con boss)
		Dim todasDisponibles As List : todasDisponibles.Initialize
		Dim eI As Int
		For eI = 0 To disponiblesEpicas.Size - 1
			todasDisponibles.Add(disponiblesEpicas.Get(eI))
		Next
		For eI = 0 To disponiblesRaras.Size - 1
			todasDisponibles.Add(disponiblesRaras.Get(eI))
		Next
		For eI = 0 To disponiblesComunes.Size - 1
			todasDisponibles.Add(disponiblesComunes.Get(eI))
		Next

		Dim intentos As Int = 0
		Do While oferta.Size < 3 And todasDisponibles.Size > 0 And intentos < 80
			Dim idxStd As Int = Rnd(0, todasDisponibles.Size)
			oferta.Add(todasDisponibles.Get(idxStd))
			todasDisponibles.RemoveAt(idxStd)
			intentos = intentos + 1
		Loop
	End If

	' Fallback: si no hay suficientes mejoras disponibles por límites de ranuras, ofrecer RESTORE ENERGY
	Do While oferta.Size < 3
		Dim fb As Map : fb.Initialize
		fb.Put("id", ID_VIDA_FULL) : fb.Put("nombre", "RESTORE ENERGY")
		fb.Put("desc", "Recupera toda la salud de Mega Man")
		fb.Put("rareza", COMUN) : fb.Put("maxStack", 99)
		oferta.Add(fb)
	Loop

	Return oferta
End Sub

' ============================================================
' GenerarOfertaSector — Genera oferta de 3 cartas según el sector y nivel
' Asegura que no se ofrezcan duplicados ni mejoras al máximo de stack.
' Ajusta probabilidades: Común en sectores tempranos (Puerta 1),
' y alta probabilidad de Rara/Épica tras derrotar al Subjefe o Jefe (Puerta 2 / Arena).
' ============================================================
Public Sub GenerarOfertaSector(nivel As Int, sectorActual As Int) As Map
	Dim esPostBoss As Boolean = (sectorActual >= 2)
	Dim listaOferta As List = GenerarOferta(nivel, esPostBoss)

	Dim res As Map : res.Initialize
	res.Put("cartas", listaOferta)
	res.Put("nivel", nivel)
	res.Put("sector", sectorActual)
	If listaOferta.Size > 0 Then res.Put("carta1", listaOferta.Get(0))
	If listaOferta.Size > 1 Then res.Put("carta2", listaOferta.Get(1))
	If listaOferta.Size > 2 Then res.Put("carta3", listaOferta.Get(2))
	Return res
End Sub

' Cuenta cuántas veces se ha elegido este ID en el run actual
Private Sub YaTiene(id As Int, maxStack As Int) As Boolean
	If Starter.mejorasIniciadas = False Then Return False
	If Starter.mejorasActivas.IsInitialized = False Then Return False
	Dim count As Int = 0
	Dim i     As Int
	For i = 0 To Starter.mejorasActivas.Size - 1
		If Starter.mejorasActivas.Get(i) = id Then
			count = count + 1
			If count >= maxStack Then Return True
		End If
	Next
	Return False
End Sub

' ============================================================
' AplicarEnStarter
' ============================================================
Public Sub AplicarEnStarter(id As Int)
	Select Case id
		Case ID_DANO_UP      : Starter.multDano         = Starter.multDano + 0.5
		Case ID_VIDA_UP      : Starter.vidaMaxBonus      = Starter.vidaMaxBonus + 4
		Case ID_CARGA_RAPIDA : Starter.cargaReduccion    = Min(0.7, Starter.cargaReduccion + 0.3)
		Case ID_VEL_PROY     : Starter.velProyBonus      = Starter.velProyBonus + 5
		Case ID_DASH_PLUS    : Starter.dashBonus         = Starter.dashBonus + 0.5
		Case ID_VIDA_FULL    : Starter.vidaFullPendiente  = True
		Case ID_RAPID_FIRE   : Starter.cooldownReduccion  = Min(0.5, Starter.cooldownReduccion + 0.25)
		Case ID_SPEED_BOOST  : Starter.velMovBonus        = Starter.velMovBonus + 0.15
		Case ID_MEGA_SIZE    : Starter.proyTamanoBonus    = Starter.proyTamanoBonus + 0.4
		Case ID_BURST_FIRE   : Starter.burstFire          = Starter.burstFire + 1
		Case ID_DOBLE        : Starter.tieneDoble         = True
		Case ID_ABANICO      : Starter.tieneAbanico       = True
		Case ID_PERFORANTE   : Starter.tienePerforante    = True
		Case ID_ICE_BUSTER   : AsignarElemento("HIELO")
		Case ID_FIRE_BUSTER  : AsignarElemento("FUEGO")
		Case ID_THUNDER_BUSTER : AsignarElemento("RAYO")
		Case ID_INVULN_DASH  : Starter.invulnDash         = True
		Case ID_DOUBLE_DASH  : Starter.doubleDash         = True
		Case ID_AUTO_SHOOT   : Starter.autoShoot          = True
		Case ID_CRITICAL
			Starter.critico       = True
			Starter.criticoChance = Min(0.75, Starter.criticoChance + 0.25)
		Case ID_ESCUDO       : Starter.tieneEscudo        = True
		Case ID_SUPER_BUSTER : Starter.superBuster        = True
		Case ID_FULL_TANK
			Starter.vidaMaxBonus = Starter.vidaMaxBonus + 8
			Starter.vidaFullGrande = True
		Case ID_REGEN        : Starter.regenActiva        = True
		Case ID_FUSION_VAPOR
			Starter.fusionActiva   = "VAPOR_TERMICO"
			Starter.elementoActivo = "VAPOR_TERMICO"
		Case ID_FUSION_PLASMA
			Starter.fusionActiva   = "PLASMA_NOVA"
			Starter.elementoActivo = "PLASMA_NOVA"
		Case ID_FUSION_SUPERCOND
			Starter.fusionActiva   = "SUPERCONDUCTOR"
			Starter.elementoActivo = "SUPERCONDUCTOR"
	End Select
	
	If Starter.mejorasIniciadas = False Then
		Starter.mejorasActivas.Initialize
		Starter.mejorasIniciadas = True
	End If
	Starter.mejorasActivas.Add(id)
End Sub

' ============================================================
' AplicarMejoraSector — confirma y aplica la mejora elegida
' idMejora puede ser el ID numérico en String ("1", "14") o el nombre ("MEGABUSTER +")
' ============================================================
Public Sub AplicarMejoraSector(idMejora As String)
	Dim idNum As Int = -1
	If IsNumber(idMejora) Then
		idNum = idMejora
	Else
		' Buscar por nombre en el pool de mejoras
		Dim i As Int
		For i = 0 To pool.Size - 1
			Dim m As Map = pool.Get(i)
			Dim nom As String = m.Get("nombre")
			If nom.ToUpperCase = idMejora.ToUpperCase Then
				idNum = m.Get("id")
				Exit
			End If
		Next
	End If

	If idNum > 0 Then
		AplicarEnStarter(idNum)
	Else
		Log("WARN ClaseMejoras: No se pudo resolver mejora sector para: " & idMejora)
	End If
End Sub

' Asigna el elemento activo exclusivo y lo registra en el historial para futuras fusiones
Private Sub AsignarElemento(elem As String)
	Starter.elementoActivo = elem
	If Starter.elementosDesbloqueados.IsInitialized = False Then
		Starter.elementosDesbloqueados.Initialize
	End If
	If Starter.elementosDesbloqueados.IndexOf(elem) = -1 Then
		Starter.elementosDesbloqueados.Add(elem)
	End If
End Sub

' Base arquitectónica para futuras fusiones elementales combinadas
Public Sub CombinarElementos(elemA As String, elemB As String) As String
	Dim e1 As String = elemA.ToUpperCase
	Dim e2 As String = elemB.ToUpperCase
	If (e1 = "HIELO" And e2 = "FUEGO") Or (e1 = "FUEGO" And e2 = "HIELO") Then
		Return "VAPOR_TERMICO"   ' Vapor Térmico (Criogénico + Quemadura)
	Else If (e1 = "FUEGO" And e2 = "RAYO") Or (e1 = "RAYO" And e2 = "FUEGO") Then
		Return "PLASMA_NOVA"     ' Plasma Nova (Explosión Voltaica Ígnea)
	Else If (e1 = "HIELO" And e2 = "RAYO") Or (e1 = "RAYO" And e2 = "HIELO") Then
		Return "SUPERCONDUCTOR"  ' Superconductor (Congelación + Descarga Crítica)
	End If
	Return "NINGUNO"
End Sub

Public Sub PuedeOfrecerFusion As Boolean
	If Starter.elementosDesbloqueados.IsInitialized = False Then Return False
	Return Starter.elementosDesbloqueados.Size >= 2
End Sub

' ── Helpers para la UI ──────────────────────────────────────
' Devuelve R, G, B por separado — el llamador decide el alpha
' Así el renderizador puede crear cualquier ARGB sin Bit.ShiftRight
Public Sub GetColorRGB(rareza As Int) As Int()
	Dim rOut, gOut, bOut As Int
	
	Select Case rareza
		Case COMUN
			' Neón cian cibernético
			rOut = 30
			gOut = 200
			bOut = 245
		Case RARA
			' Oro / plasma ambarino
			rOut = 255
			gOut = 195
			bOut = 30
		Case EPICA
			' Magenta / plasma violeta
			rOut = 225
			gOut = 65
			bOut = 255
		Case Else
			rOut = 200
			gOut = 220
			bOut = 255
	End Select
	
	' Retornamos los valores empaquetados en un Array
	Return Array As Int(rOut, gOut, bOut)
End Sub

' Mantener GetColorRareza para compatibilidad con código existente
Public Sub GetColorRareza(rareza As Int) As Int
	Dim rgb() As Int = GetColorRGB(rareza)
	Return Colors.RGB(rgb(0), rgb(1), rgb(2))
End Sub

Public Sub GetNombreRareza(rareza As Int) As String
	Select Case rareza
		Case COMUN
			Return "COMUN"
		Case RARA
			Return "* RARA *"
		Case EPICA
			Return "** LEGENDARIA **"
	End Select
	Return "MODULO"
End Sub

Public Sub GetCategoria(id As Int) As String
	Select Case id
		Case ID_DANO_UP      : Return "OFENSIVA"
		Case ID_VIDA_UP      : Return "DEFENSA"
		Case ID_CARGA_RAPIDA : Return "BUSTER"
		Case ID_VEL_PROY     : Return "BUSTER"
		Case ID_DASH_PLUS    : Return "MOVILIDAD"
		Case ID_VIDA_FULL    : Return "CURACION"
		Case ID_RAPID_FIRE   : Return "CADENCIA"
		Case ID_SPEED_BOOST  : Return "MOVILIDAD"
		Case ID_MEGA_SIZE    : Return "BUSTER"
		Case ID_BURST_FIRE   : Return "RAFAGA"
		Case ID_DOBLE        : Return "DISPARO"
		Case ID_ABANICO      : Return "DISPARO"
		Case ID_PERFORANTE   : Return "BUSTER"
		Case ID_ICE_BUSTER   : Return "ELEMENTO"
		Case ID_FIRE_BUSTER  : Return "ELEMENTO"
		Case ID_THUNDER_BUSTER : Return "ELEMENTO"
		Case ID_INVULN_DASH  : Return "DEFENSA"
		Case ID_DOUBLE_DASH  : Return "MOVILIDAD"
		Case ID_AUTO_SHOOT   : Return "SISTEMA"
		Case ID_CRITICAL     : Return "COMBATE"
		Case ID_ESCUDO       : Return "ESCUDO"
		Case ID_SUPER_BUSTER : Return "ESPECIAL"
		Case ID_FULL_TANK    : Return "ENERGIA"
		Case ID_REGEN        : Return "NANOTEC"
		Case ID_FUSION_VAPOR, ID_FUSION_PLASMA, ID_FUSION_SUPERCOND : Return "FUSION"
	End Select
	Return "MEJORA"
End Sub

Public Sub GetBadgeTexto(id As Int) As String
	Select Case id
		Case ID_DANO_UP      : Return "+DMG"
		Case ID_VIDA_UP      : Return "+HP"
		Case ID_CARGA_RAPIDA : Return "CHG"
		Case ID_VEL_PROY     : Return "VEL"
		Case ID_DASH_PLUS    : Return "DASH"
		Case ID_VIDA_FULL    : Return "RECV"
		Case ID_RAPID_FIRE   : Return "FIRE"
		Case ID_SPEED_BOOST  : Return "SPD"
		Case ID_MEGA_SIZE    : Return "MEGA"
		Case ID_BURST_FIRE   : Return "BRST"
		Case ID_DOBLE        : Return "2-WAY"
		Case ID_ABANICO      : Return "SPREAD"
		Case ID_PERFORANTE   : Return "PRCE"
		Case ID_ICE_BUSTER   : Return "ICE"
		Case ID_FIRE_BUSTER  : Return "FLAM"
		Case ID_THUNDER_BUSTER : Return "VOLT"
		Case ID_FUSION_VAPOR   : Return "STM"
		Case ID_FUSION_PLASMA  : Return "NOVA"
		Case ID_FUSION_SUPERCOND : Return "SUPR"
		Case ID_INVULN_DASH  : Return "GHOST"
		Case ID_DOUBLE_DASH  : Return "2x-D"
		Case ID_AUTO_SHOOT   : Return "AUTO"
		Case ID_CRITICAL     : Return "CRIT"
		Case ID_ESCUDO       : Return "SHLD"
		Case ID_SUPER_BUSTER : Return "NOVA"
		Case ID_FULL_TANK    : Return "+8HP"
		Case ID_REGEN        : Return "REGEN"
	End Select
	Return "X"
End Sub

Public Sub GetIcono(id As Int) As String
	Return GetBadgeTexto(id)
End Sub

Public Sub YaTieneCount(id As Int) As Int
	If Starter.mejorasIniciadas = False Then Return 0
	Dim count As Int = 0
	Dim i As Int
	For i = 0 To Starter.mejorasActivas.Size - 1
		If Starter.mejorasActivas.Get(i) = id Then
			count = count + 1
		End If
	Next
	Return count
End Sub

Public Sub GetStackInfo(id As Int, maxStack As Int) As String
	Dim count As Int = YaTieneCount(id)
	If maxStack > 1 Then
		Return "NIVEL " & (count + 1) & "/" & maxStack
	Else If count > 0 Then
		Return "[ACTIVA]"
	Else
		Return "[NUEVA]"
	End If
End Sub

Public Sub GetMejoraPorId(id As Int) As Map
	Dim i As Int
	For i = 0 To pool.Size - 1
		Dim m As Map = pool.Get(i)
		If m.Get("id") = id Then Return m
	Next
	Dim vacio As Map : vacio.Initialize
	Return vacio
End Sub

Public Sub ObtenerResumenMejorasActivas As List
	Dim resumen As List : resumen.Initialize
	If Starter.mejorasIniciadas = False Or Starter.mejorasActivas.IsInitialized = False Then Return resumen
	
	Dim idsVistos As Map : idsVistos.Initialize
	Dim ordenIds As List : ordenIds.Initialize

	Dim i As Int
	For i = 0 To Starter.mejorasActivas.Size - 1
		Dim id As Int = Starter.mejorasActivas.Get(i)
		If idsVistos.ContainsKey(id) Then
			Dim actualCount As Int = idsVistos.Get(id)
			idsVistos.Put(id, actualCount + 1)
		Else
			idsVistos.Put(id, 1)
			ordenIds.Add(id)
		End If
	Next
	
	For i = 0 To ordenIds.Size - 1
		Dim idKey As Int = ordenIds.Get(i)
		Dim orig As Map = GetMejoraPorId(idKey)
		If orig.IsInitialized And orig.Size > 0 Then
			Dim item As Map : item.Initialize
			item.Put("id", idKey)
			item.Put("nombre", orig.Get("nombre"))
			item.Put("desc", orig.Get("desc"))
			item.Put("rareza", orig.Get("rareza"))
			item.Put("maxStack", orig.Get("maxStack"))
			item.Put("count", idsVistos.Get(idKey))
			resumen.Add(item)
		End If
	Next
	
	Return resumen
End Sub
