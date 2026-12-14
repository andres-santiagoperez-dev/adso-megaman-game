B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	' Nivel actual del run — determina qué enemigos aparecen y su dificultad
	Private nivelRun As Int = 1
	Private seccionesTotalNivel As Int = 3   ' recibido desde ActJuego
	' Nuevos tipos de enemigo
	Public TIPO_SOLDADO          As Int = 3   ' camina hacia X, dispara ocasionalmente
	Public TIPO_VOLADOR          As Int = 4   ' vuela y dispara hacia abajo
	Public TIPO_SALTARIN         As Int = 5   ' salta sobre los proyectiles del jugador
	Public TIPO_TUTORIAL_DRON    As Int = 6   ' Dron explorador aerodinámico
	Public TIPO_TUTORIAL_TORRETA As Int = 7   ' Torreta centinela de suelo
	Public TIPO_TUTORIAL_RUNNER  As Int = 8   ' Mecanoide bípedo terrestre ágil
	Public TIPO_MAGMA_MINER      As Int = 9   ' patrulla terrestre con soplete/fuego frontal
	Public TIPO_LAVA_DROPPER     As Int = 10  ' cuelga del techo y cae en picada
	Public TIPO_THERMAL_TURRET   As Int = 11  ' fija, dispara lava parabolica
	Public Const TIPO_WHEEL_HOG  As Int = 101 ' Scrap Hog (Wheel Hog terrestre blindado)
	Public Const TIPO_METEOR     As Int = 102 ' Volcano Meteor (caída diagonal y choque con suelo)
	Public Const TIPO_LAVA_GEYSER As Int = 103 ' Lava Geyser (bomba de magma periódica que brota de pozas)
	Public Const TIPO_EARTH_COMMANDER As Int = 104 ' Earth Commander (Mega Man X3 - flotación senoidal y blindaje reflectante)
	Public Const TIPO_HEAD_GUNNER_RED As Int = 105 ' Head Gunner Custom Red (Mega Man X3 - misil térmico y eyección de cabeza)
	Private timerSpawnMeteor     As Int = 180 ' Cooldown periódico para caída de meteoros en Nivel 1
	' ── LISTAS PÚBLICAS (Render las lee para dibujar) ──
	Public enemigos            As List
	Public proyectilesEnemigos As List
	Public explosiones         As List
	'PUNTAJE
	Public puntosPendientes As Int = 0   ' ActJuego los consume cada tick

	' ── CONTROL DE SECCIONES ──
	Private anchoSeccion As Float = 0
	Private seccionesVisitadas     As Map
	Private seccionActualProcesada As Int = -1

	' ── CONSTANTES DE TIPO ──
	Public TIPO_GOLIATH As Int = 1
	Public TIPO_BUITRE  As Int = 2

	' ── STATS BASE DE ENEMIGOS ──
	Private HP_GOLIATH As Int = 18
	Private HP_BUITRE  As Int = 2

	' ── CONTROL DE ACTIVACIÓN CONTINUA Y PUERTAS ──
	Public enTransicionPuerta As Boolean = False
	Private camXUltima As Float = 0
	Private anchoPantallaUltima As Float = 1000dip
	Private nivelInicializadoContinuo As Boolean = False
	Private enEsperaAparicion As Boolean = True
End Sub

' ─────────────────────────────────────────────────────────────
'  INICIALIZACIÓN
' ─────────────────────────────────────────────────────────────
Public Sub Initialize
	enemigos.Initialize
	proyectilesEnemigos.Initialize
	explosiones.Initialize
	seccionesVisitadas.Initialize
	seccionActualProcesada = -1
	enEsperaAparicion = True
	timerSpawnMeteor = 180
End Sub

' ─────────────────────────────────────────────────────────────
'  QUERY  (Main la usa para el bloqueo de cámara)
' ─────────────────────────────────────────────────────────────
Public Sub SetPausaTransicion(enPausa As Boolean)
	enTransicionPuerta = enPausa
End Sub

Public Sub SetEsperaAparicion(espera As Boolean)
	enEsperaAparicion = espera
	If espera Then
		If proyectilesEnemigos.IsInitialized Then
			proyectilesEnemigos.Clear
		End If
	End If
End Sub

Public Sub ActivarEnemigosMundo(anchoPantalla As Float, sueloY As Float)
	InicializarEnemigosMundo(anchoPantalla, sueloY)
	enEsperaAparicion = False
End Sub

Public Sub HayEnemigos As Boolean
	If enEsperaAparicion Then Return False
	If enemigos.IsInitialized = False Then Return False
	For i = 0 To enemigos.Size - 1
		Dim en As Map = enemigos.Get(i)
		If en.ContainsKey("muerto") Then
			If en.Get("muerto") = True Then Continue
		End If
		Dim ex As Float = en.Get("x")
		If ex >= camXUltima - 100dip And ex <= camXUltima + anchoPantallaUltima + 150dip Then
			Return True
		End If
	Next
	Return False
End Sub

Public Sub HayEnemigosEnRango(cX As Float, wP As Float) As Boolean
	If enEsperaAparicion Then Return False
	If enemigos.IsInitialized = False Then Return False
	For i = 0 To enemigos.Size - 1
		Dim en As Map = enemigos.Get(i)
		If en.ContainsKey("muerto") Then
			If en.Get("muerto") = True Then Continue
		End If
		Dim ex As Float = en.Get("x")
		If ex >= cX - 100dip And ex <= cX + wP + 150dip Then
			Return True
		End If
	Next
	Return False
End Sub

' ─────────────────────────────────────────────────────────────
'  CONTROL DE SECCIÓN DE CÁMARA
' ─────────────────────────────────────────────────────────────
Public Sub InicializarEnemigosMundo(anchoPantalla As Float, sueloY As Float)
	If nivelInicializadoContinuo Then Return
	anchoSeccion = anchoPantalla
	enemigos.Clear
	proyectilesEnemigos.Clear
	explosiones.Clear
	seccionesVisitadas.Clear

	Dim s As Int
	For s = 0 To seccionesTotalNivel - 2
		GenerarEnemigosDeSeccion(s, anchoPantalla, sueloY)
		seccionesVisitadas.Put(s, True)
	Next
	nivelInicializadoContinuo = True
	Log("Spawner continuo: " & enemigos.Size & " enemigos generados en el mundo.")
End Sub

Public Sub VerificarSeccion(seccion As Int, anchoPantalla As Float, sueloY As Float)
	If enEsperaAparicion Then Return
	If nivelInicializadoContinuo = False Then
		InicializarEnemigosMundo(anchoPantalla, sueloY)
	End If
	seccionActualProcesada = seccion
End Sub

' ─────────────────────────────────────────────────────────────
'  GENERACIÓN DE ENEMIGOS POR SECCIÓN
' ─────────────────────────────────────────────────────────────
Private Sub GenerarEnemigosAleatorios(numSeccion As Int, anchoPantalla As Float, sueloY As Float)
	GenerarEnemigosDeSeccion(numSeccion, anchoPantalla, sueloY)
End Sub

Private Sub GenerarEnemigosDeSeccion(numSeccion As Int, anchoPantalla As Float, sueloY As Float)
	anchoSeccion = anchoPantalla
	If numSeccion < 0 Then Return

	Dim esArena As Boolean = (numSeccion = seccionesTotalNivel - 1)
	If esArena Then
		proyectilesEnemigos.Clear
		Return
	End If

	' ── MODO TUTORIAL (NIVEL 0) ──
	If nivelRun = 0 Then
		Select Case numSeccion
			Case 0
				' Subnivel 1: Drones de reconocimiento aéreo
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.40, sueloY - 140dip, TIPO_TUTORIAL_DRON, sueloY, 1.0)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.75, sueloY - 150dip, TIPO_TUTORIAL_DRON, sueloY, 1.0)
			Case 1
				' Subnivel 2: Drones aéreos + Torretas centinela en tierra
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.35, sueloY - 140dip, TIPO_TUTORIAL_DRON, sueloY, 1.0)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.70, sueloY, TIPO_TUTORIAL_TORRETA, sueloY, 1.0)
			Case 2
				' Subnivel 3: Torretas defensivas + Runners terrestres veloces
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.35, sueloY, TIPO_TUTORIAL_TORRETA, sueloY, 1.0)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.75, sueloY, TIPO_TUTORIAL_RUNNER, sueloY, 1.0)
			Case 3
				' Subnivel 4: Escuadrón combinado de asalto
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.28, sueloY - 140dip, TIPO_TUTORIAL_DRON, sueloY, 1.0)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.55, sueloY, TIPO_TUTORIAL_TORRETA, sueloY, 1.0)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.82, sueloY, TIPO_TUTORIAL_RUNNER, sueloY, 1.0)
			Case 4
				' Subnivel 5: Arena del Jefe Coloso (no genera enemigos menores)
		End Select
		Return
	End If

	Dim escala As Float = 1.0 + (nivelRun - 1) * 0.18

	' == BIOMA DE FUEGO / NIVEL 1: ENEMIGOS TEMÁTICOS DE FUEGO ==
	If nivelRun = 1 Then
		Select Case numSeccion
			Case 0
				' Sección 0: Zona segura de aterrizaje de Mega Man (100% limpia de enemigos)

			Case 1
				' Sector 1: Primer sector de avance
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.35, sueloY - 56dip, TIPO_HEAD_GUNNER_RED, sueloY, escala)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.65, sueloY - 45dip, TIPO_WHEEL_HOG, sueloY, escala)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.85, sueloY - 125dip, TIPO_EARTH_COMMANDER, sueloY, escala)

			Case 2
				' Sector 2: Sector intermedio de plataformas y lava
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.30, sueloY + 20dip, TIPO_LAVA_GEYSER, sueloY, escala)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.50, sueloY - 45dip, TIPO_WHEEL_HOG, sueloY, escala)
				' Sector intermedio con enemigos igneos oficiales (Lava Geyser, Wheel Hog, Earth Commander)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.80, sueloY - 130dip, TIPO_EARTH_COMMANDER, sueloY, escala)

			Case Else
				' Sector 3 / Previo a la esclusa del jefe: Escuadrón defensivo
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.25, sueloY - 56dip, TIPO_HEAD_GUNNER_RED, sueloY, escala)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.40, sueloY + 20dip, TIPO_LAVA_GEYSER, sueloY, escala)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.55, sueloY - 45dip, TIPO_WHEEL_HOG, sueloY, escala)
				CrearEnemigoEscalado((numSeccion * anchoPantalla) + anchoPantalla * 0.75, sueloY - 125dip, TIPO_EARTH_COMMANDER, sueloY, escala)
		End Select
		Return
	End If

	' Zona segura de inicio en todos los niveles (Sección 0 limpia de enemigos)
	If numSeccion = 0 Then Return

	' Goliath — siempre al 75% de la sección
	Dim posG As Float = (numSeccion * anchoPantalla) + anchoPantalla * 0.75
	CrearEnemigoEscalado(posG, sueloY, TIPO_GOLIATH, sueloY, escala)

	' Buitres — Rnd ajustado para que el enemigo (w=160) quepa completo
	Dim numBuitres As Int = IIf(nivelRun >= 2, 2, 1)
	Dim margenBuitre As Int = 160 + 80   ' w + margen mínimo de cada lado
	Dim i As Int
	For i = 1 To numBuitres
		Dim posB As Float = (numSeccion * anchoPantalla) + _
                             Rnd(80, Max(81, anchoPantalla - margenBuitre))
		CrearEnemigoEscalado(posB, 80, TIPO_BUITRE, sueloY, escala)
	Next

	' Soldado (nivel 2+) — altura a nivel de Mega Man (~255-260px) y más ancho
	If nivelRun >= 2 Then
		Dim posS As Float = (numSeccion * anchoPantalla) + anchoPantalla * 0.45
		CrearEnemigoEscalado(posS, sueloY, TIPO_SOLDADO, sueloY, escala)
	End If

	' Volador (nivel 2+) — dron aéreo grande y visible
	If nivelRun >= 2 Then
		Dim margenVolador As Int = 260 + 80
		Dim posV As Float = (numSeccion * anchoPantalla) + _
                             Rnd(80, Max(81, anchoPantalla - margenVolador))
		CrearEnemigoEscalado(posV, sueloY - 185dip, TIPO_VOLADOR, sueloY, escala)
	End If

	' Saltarín (nivel 2+) — mecha saltador dinámico tipo rana
	If nivelRun >= 2 Then
		Dim margenSaltarin As Int = 210 + 80
		Dim posSa As Float = (numSeccion * anchoPantalla) + _
                              Rnd(80, Max(81, anchoPantalla - margenSaltarin))
		CrearEnemigoEscalado(posSa, sueloY, TIPO_SALTARIN, sueloY, escala)
	End If
End Sub

Private Sub CrearEnemigoEscalado(x As Float, y As Float, tipo As Int, sueloY As Float, escala As Float)
	Dim en As Map : en.Initialize
	en.Put("x",    x)
	en.Put("y",    y)
	en.Put("yBase", y)
	en.Put("tipo", tipo)
	en.Put("atacando", False)
	
	' Límites absolutos de la sección — fijos para este enemigo
	' Se calculan desde la X de spawn, no desde camX (que cambia)
	Dim seccion As Int   = Floor(x / anchoSeccion)
	Dim limIzq  As Float = seccion * anchoSeccion + 30
	Dim limDer  As Float = (seccion + 1) * anchoSeccion - 30
	en.Put("limIzq", limIzq)
	en.Put("limDer", limDer)

	' Estados alterados elementales
	en.Put("id",         Rnd(1000, 999999))
	en.Put("muerto",     False)
	en.Put("hieloTimer", 0)   ' Ralentización
	en.Put("fuegoTimer", 0)   ' Quemadura DoT
	en.Put("fuegoTick",  0)
	en.Put("rayoTimer",  0)   ' Aturdimiento / Parálisis

	Select Case tipo
		Case TIPO_GOLIATH
			Dim hpGol As Int = Round(HP_GOLIATH * escala)
			en.Put("hp",             hpGol)
			en.Put("hpMax",          hpGol)
			en.Put("w",              210)
			en.Put("h",              280)
			en.Put("danoContacto",   Round(5 * escala))
			en.Put("timerAccion",    60)
			en.Put("contadorRafaga", 0)

		Case TIPO_BUITRE
			Dim hpBui As Int = Round(HP_BUITRE * escala)
			en.Put("hp",           hpBui)
			en.Put("hpMax",        hpBui)
			en.Put("w",            160)
			en.Put("h",            170)
			en.Put("danoContacto", Round(3 * escala))
			en.Put("estado",       "acechando")
			en.Put("velX",         4.0 + nivelRun * 0.3)

		Case TIPO_SOLDADO
			Dim hpSol As Int = Round(8 * escala)
			en.Put("hp",           hpSol)
			en.Put("hpMax",        hpSol)
			en.Put("w",            255)
			en.Put("h",            260)
			en.Put("danoContacto", Round(3 * escala))
			en.Put("velX",         2.0 + nivelRun * 0.2)
			en.Put("timerDisparo", 120)
			en.Put("y",            sueloY - 260)

		Case TIPO_VOLADOR
			Dim hpVol As Int = Round(5 * escala)
			en.Put("hp",           hpVol)
			en.Put("hpMax",        hpVol)
			en.Put("w",            260)
			en.Put("h",            200)
			en.Put("danoContacto", Round(2 * escala))
			en.Put("velX",         2.5 + nivelRun * 0.2)
			en.Put("timerDisparo", 90)
			en.Put("tVuelo",       Rnd(0, 100))
			Dim yVolador As Float = sueloY - 200 - 35dip
			en.Put("y",            yVolador)
			en.Put("yBase",        yVolador)

		Case TIPO_SALTARIN
			Dim hpSal As Int = Round(12 * escala)
			en.Put("hp",           hpSal)
			en.Put("hpMax",        hpSal)
			en.Put("w",            210)
			en.Put("h",            240)
			en.Put("danoContacto", Round(4 * escala))
			en.Put("velX",         0.0)
			en.Put("velY",         0.0)
			en.Put("dirX",         -1)
			en.Put("timerSalto",   Rnd(120, 181))   ' Cooldown de 2 a 3 segundos (120-180 ticks a 60 FPS)
			en.Put("enSuelo",      True)
			en.Put("y",            sueloY - 240)

		Case TIPO_TUTORIAL_DRON
			en.Put("hp",           2)
			en.Put("hpMax",        2)
			en.Put("w",            190)
			en.Put("h",            115)
			en.Put("danoContacto", 2)
			en.Put("velX",         1.8)
			en.Put("sentido",      -1)
			en.Put("tVuelo",       Rnd(0, 100))
			en.Put("timerDisparo", 90)

		Case TIPO_TUTORIAL_TORRETA
			en.Put("hp",           4)
			en.Put("hpMax",        4)
			en.Put("w",            300)
			en.Put("h",            160)
			en.Put("danoContacto", 2)
			en.Put("timerDisparo", 80)
			en.Put("y",            sueloY - 160)

		Case TIPO_TUTORIAL_RUNNER
			en.Put("hp",           3)
			en.Put("hpMax",        3)
			en.Put("w",            175)
			en.Put("h",            200)
			en.Put("danoContacto", 3)
			en.Put("velX",         2.8)
			en.Put("sentido",      -1)
			en.Put("y",            sueloY - 200)

		Case TIPO_MAGMA_MINER
			Dim hpMiner As Int = Round(7 * escala)
			en.Put("hp",           hpMiner)
			en.Put("hpMax",        hpMiner)
			en.Put("w",            210)
			en.Put("h",            240)
			en.Put("danoContacto", Round(3 * escala))
			en.Put("velX",         1.8 + nivelRun * 0.2)
			en.Put("sopleteTimer", 0)
			en.Put("y",            sueloY - 240)

		Case TIPO_LAVA_DROPPER
			Dim hpDrop As Int = Round(3 * escala)
			en.Put("hp",           hpDrop)
			en.Put("hpMax",        hpDrop)
			en.Put("w",            140)
			en.Put("h",            130)
			en.Put("danoContacto", Round(4 * escala))
			en.Put("velY",         0.0)
			en.Put("estado",       "colgado")
			en.Put("y",            40dip)
			en.Put("yBase",        40dip)

		Case TIPO_THERMAL_TURRET
			Dim hpTurret As Int = Round(6 * escala)
			en.Put("hp",           hpTurret)
			en.Put("hpMax",        hpTurret)
			en.Put("w",            260)
			en.Put("h",            160)
			en.Put("danoContacto", Round(3 * escala))
			en.Put("timerDisparo", 120)
			en.Put("y",            sueloY - 160)

		Case TIPO_WHEEL_HOG
			en.Put("hp",           6)
			en.Put("hpMax",        6)
			en.Put("w",            46dip)
			en.Put("h",            45dip)
			en.Put("danoContacto", 3)
			en.Put("velX",         1.8dip)
			en.Put("estado",       "patrulla")
			en.Put("timerEstado",  0)
			en.Put("aturdido",     False)
			en.Put("y",            sueloY - 45dip)

		Case TIPO_METEOR
			en.Put("hp",           3)
			en.Put("hpMax",        3)
			en.Put("w",            44dip)
			en.Put("h",            42dip)
			en.Put("danoContacto", 4)
			en.Put("velX",         -1.6dip)
			en.Put("velY",         3.8dip)
			en.Put("estado",       "cayendo")
			en.Put("chocado",      False)
			en.Put("y",            y)

		Case TIPO_LAVA_GEYSER
			en.Put("hp",           3)
			en.Put("hpMax",        3)
			en.Put("w",            42dip)
			en.Put("h",            52dip)
			en.Put("danoContacto", 4)
			en.Put("velX",         0.0)
			en.Put("velY",         0.0)
			en.Put("estado",       "espera")
			en.Put("timerCiclo",   210)   ' Ciclo cada 3.5 segundos (210 ticks a 60 FPS)
			en.Put("solidificado", False)
			en.Put("y",            sueloY + 20dip)
			en.Put("yBase",        sueloY + 20dip)

		Case TIPO_EARTH_COMMANDER
			en.Put("hp",           4)
			en.Put("hpMax",        4)
			en.Put("w",            36dip)
			en.Put("h",            34dip)
			en.Put("danoContacto", 3)
			en.Put("velX",         1.0dip)
			en.Put("estado",       "patrulla")
			en.Put("timerEstado",  0)
			en.Put("tVuelo",       Rnd(0, 100))
			en.Put("escudoActivo", True)
			en.Put("y",            y)
			en.Put("yBase",        y)

		Case TIPO_HEAD_GUNNER_RED
			en.Put("hp",           6)
			en.Put("hpMax",        6)
			en.Put("w",            48dip)
			en.Put("h",            56dip)
			en.Put("danoContacto", 3)
			en.Put("velX",         1.2dip)
			en.Put("estado",       "caminar")
			en.Put("timerDisparo", 180)
			en.Put("timerEstado",  0)
			en.Put("esCabeza",     False)
			en.Put("noEyectar",    False)
			en.Put("miraDerecha",  False)
			en.Put("y",            sueloY - 56dip)
			en.Put("yBase",        sueloY - 56dip)
	End Select

	If en.ContainsKey("hpMax") = False Then
		en.Put("hpMax", en.Get("hp"))
	End If

	enemigos.Add(en)
End Sub


' ─────────────────────────────────────────────────────────────
'  DISPARAR PROYECTIL ENEMIGO
'  CORRECCIÓN: recibe "en" para marcar al ENEMIGO como atacando,
'  no al proyectil. El proyectil no necesita esta bandera.
' ─────────────────────────────────────────────────────────────
Private Sub DispararProyectilEnemigo(en As Map, ex As Float, ey As Float, esRastrero As Boolean, pX As Float)
	Dim p As Map : p.Initialize
	p.Put("x",        ex)
	p.Put("y",        ey)
	p.Put("rastrero", esRastrero)
	' La bandera "atacando" va en el ENEMIGO, no en el proyectil
	en.Put("atacando", True)

	If pX < ex Then
		p.Put("velX", -7.0)
	Else
		p.Put("velX",  7.0)
	End If
	proyectilesEnemigos.Add(p)
End Sub

Private Sub DispararLavaParabolica(en As Map, ex As Float, ey As Float, vx As Float, vy As Float, dano As Int)
	Dim p As Map : p.Initialize
	p.Put("x",          ex)
	p.Put("y",          ey)
	p.Put("velX",       vx)
	p.Put("velY",       vy)
	p.Put("rastrero",   False)
	p.Put("parabolico", True)
	p.Put("dano",       dano)
	en.Put("atacando",  True)
	proyectilesEnemigos.Add(p)
End Sub

' ─────────────────────────────────────────────────────────────
'  CREAR EFECTO DE EXPLOSIÓN
' ─────────────────────────────────────────────────────────────
Public Sub CrearExplosion(x As Float, y As Float)
	Dim expo As Map : expo.Initialize
	expo.Put("x",     x)
	expo.Put("y",     y)
	expo.Put("timer", 15)
	explosiones.Add(expo)
End Sub

Public Sub CrearExplosionLava(x As Float, y As Float)
	Dim expo As Map : expo.Initialize
	expo.Put("x",     x)
	expo.Put("y",     y)
	expo.Put("timer", 22)
	expo.Put("lava",  True)
	explosiones.Add(expo)
End Sub

' ─────────────────────────────────────────────────────────────
'  ACTUALIZACIÓN PRINCIPAL
' ─────────────────────────────────────────────────────────────
Public Sub Actualizar(jugador As ClaseJugador, camX As Float, anchoPantalla As Float, sueloY As Float, render As ClaseRenderizado)
	camXUltima = camX
	anchoPantallaUltima = anchoPantalla

	' Suspender enemigos y proyectiles mientras Mega Man realiza su animacion de aparicion
	If enEsperaAparicion Then
		If proyectilesEnemigos.IsInitialized And proyectilesEnemigos.Size > 0 Then
			proyectilesEnemigos.Clear
		End If
		Return
	End If

	' Suspender la actualización e IA de los enemigos mientras el juego esté en transición de puerta
	If enTransicionPuerta Then Return

	ActualizarProyectilesEnemigos(jugador, camX, anchoPantalla, sueloY)
	ActualizarExplosiones
	ActualizarIA(jugador, camX, anchoPantalla, sueloY, render)

	' Generación periódica de Volcano Meteors en Nivel 1 (bioma de fuego)
	' Se activa exclusivamente cuando el jugador avanza más allá de la pantalla de inicio (pX >= anchoPantalla)
	If nivelRun = 1 And enEsperaAparicion = False And enTransicionPuerta = False Then
		If jugador.pX >= anchoPantalla Then
			timerSpawnMeteor = timerSpawnMeteor - 1
			If timerSpawnMeteor <= 0 Then
				timerSpawnMeteor = Rnd(240, 361)   ' Cada 4 a 6 segundos a 60 FPS
				Dim rXFrac As Float = Rnd(40, 91) / 100.0
				Dim spawnMX As Float = camX + (anchoPantalla * rXFrac)
				CrearMeteoro(spawnMX, -40dip, sueloY)
			End If
		End If
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  PROYECTILES ENEMIGOS
' ─────────────────────────────────────────────────────────────
' ─────────────────────────────────────────────────────────────
'  PROYECTILES ENEMIGOS
' ─────────────────────────────────────────────────────────────
' ── Disparo de Misil Térmico Guiado (Head Gunner Custom Red) ──
Private Sub DispararMisilTermico(en As Map, ex As Float, ey As Float, pX As Float, pY As Float)
	Dim p As Map : p.Initialize
	p.Put("x",        ex)
	p.Put("y",        ey)
	p.Put("rastrero", False)
	p.Put("tipoProy", "MISIL_TERMICO")
	p.Put("dano",     3)
	en.Put("atacando", True)

	If pX < ex Then
		p.Put("velX", -3.8dip)
	Else
		p.Put("velX",  3.8dip)
	End If
	p.Put("velY", 0.0)
	proyectilesEnemigos.Add(p)
End Sub

Private Sub ActualizarProyectilesEnemigos(jugador As ClaseJugador, camX As Float, anchoPantalla As Float, sueloY As Float)
	For i = proyectilesEnemigos.Size - 1 To 0 Step -1
		Dim pEn  As Map   = proyectilesEnemigos.Get(i)
		Dim px_e As Float = pEn.Get("x") + pEn.Get("velX")
		Dim velYLocal As Float = 0
		If pEn.ContainsKey("velY") Then velYLocal = pEn.Get("velY")
		Dim py_e As Float = pEn.Get("y") + velYLocal
		pEn.Put("x", px_e)
		pEn.Put("y", py_e)

		If pEn.ContainsKey("parabolico") Then
			If pEn.Get("parabolico") = True Then
				velYLocal = velYLocal + 0.45dip
				pEn.Put("velY", velYLocal)
			End If
		End If

		If pEn.ContainsKey("tipoProy") Then
			If pEn.Get("tipoProy") = "MISIL_TERMICO" Then
				' Micro-corrección leve hacia la altura de Mega Man
				Dim targetY As Float = jugador.pY + 15dip
				If py_e < targetY - 4dip Then
					velYLocal = Min(1.2dip, velYLocal + 0.08dip)
				Else If py_e > targetY + 4dip Then
					velYLocal = Max(-1.2dip, velYLocal - 0.08dip)
				Else
					velYLocal = velYLocal * 0.9
				End If
				pEn.Put("velY", velYLocal)
			End If
		End If

		If pEn.Get("rastrero") = True Then
			py_e = sueloY - 5dip
			pEn.Put("y", py_e)
		End If

		If px_e > jugador.GetHurtboxL And px_e < jugador.GetHurtboxR And _
		   py_e > jugador.GetHurtboxT And py_e < jugador.GetHurtboxB Then
			Dim dano As Int = 1
			If pEn.Get("rastrero") = True Then
				dano = 4
			Else If pEn.ContainsKey("dano") Then
				dano = pEn.Get("dano")
			Else If pEn.ContainsKey("tipoProy") Then
				If pEn.Get("tipoProy") = "MISIL_TERMICO" Then dano = 3
			End If
			jugador.AplicarDano(dano)
			If pEn.ContainsKey("tipoProy") Then
				If pEn.Get("tipoProy") = "MISIL_TERMICO" Then CrearExplosion(px_e, py_e)
			End If
			proyectilesEnemigos.RemoveAt(i)
			Continue
		End If

		' Eliminar proyectiles al impactar el suelo o salir de los márgenes de cámara
		If py_e >= sueloY Or px_e < camX - 120dip Or px_e > camX + anchoPantalla + 120dip Or py_e < -60dip Then
			proyectilesEnemigos.RemoveAt(i)
		End If
	Next
End Sub

' ─────────────────────────────────────────────────────────────
'  EXPLOSIONES
' ─────────────────────────────────────────────────────────────
Private Sub ActualizarExplosiones
	For i = explosiones.Size - 1 To 0 Step -1
		Dim exp As Map = explosiones.Get(i)
		Dim t   As Int = exp.Get("timer") - 1
		exp.Put("timer", t)
		If t <= 0 Then explosiones.RemoveAt(i)
	Next
End Sub

' ─────────────────────────────────────────────────────────────
'  IA DE ENEMIGOS
' ─────────────────────────────────────────────────────────────
Private Sub ActualizarIA(jugador As ClaseJugador, camX As Float, anchoPantalla As Float, sueloY As Float, render As ClaseRenderizado)
	Dim elemBala As String = "NINGUNO"
	Dim esCritico As Boolean = False
	For i = enemigos.Size - 1 To 0 Step -1
		Dim en   As Map   = enemigos.Get(i)
		Dim ex   As Float = en.Get("x")

		' Rango de activación continuo: posición X dentro de camX - 100dip y camX + anchoPantalla + 150dip
		If ex < camX - 100dip Or ex > camX + anchoPantalla + 150dip Then
			Continue
		End If

		Dim tipo As Int   = en.Get("tipo")
		Dim ey   As Float = en.Get("y")
		Dim ew   As Int   = en.Get("w")
		Dim eh   As Int   = en.Get("h")

		' ── 1. GESTIÓN DE ESTADOS ALTERADOS ELEMENTALES ──────────
		If en.ContainsKey("muerto") Then
			If en.Get("muerto") = True Then
				Dim ptosM As Int = IIf(tipo = TIPO_GOLIATH, 100, IIf(tipo = TIPO_BUITRE, 50, 75))
				puntosPendientes = puntosPendientes + ptosM
				CrearExplosion(ex + ew / 2, ey + eh / 2)
				render.SpawnDrop(ex + ew / 2, ey + eh / 2, sueloY)
				If jugador.GetIsGigaAttacking = False Then
					Starter.energiaGiga = Min(Starter.energiaGigaMax, Starter.energiaGiga + 10.0)
				End If
				Starter.chipsRun = Starter.chipsRun + 1
				Starter.MiDB.AgregarChips(Starter.usuarioActual, 1)
				enemigos.RemoveAt(i)
				Continue
			End If
		End If

		Dim hTimer As Int = 0 : Dim fTimer As Int = 0 : Dim rTimer As Int = 0
		If en.ContainsKey("hieloTimer") Then hTimer = en.Get("hieloTimer")
		If en.ContainsKey("fuegoTimer") Then fTimer = en.Get("fuegoTimer")
		If en.ContainsKey("rayoTimer")  Then rTimer = en.Get("rayoTimer")

		' Decrementar temporizadores
		If hTimer > 0 Then en.Put("hieloTimer", hTimer - 1)
		If rTimer > 0 Then en.Put("rayoTimer",  rTimer - 1)
		
		' Efecto Fuego / Vapor: Daño sobre tiempo (DoT) cada 30 ticks (0.5s)
		If fTimer > 0 Then
			en.Put("fuegoTimer", fTimer - 1)
			Dim fTick As Int = 0
			If en.ContainsKey("fuegoTick") Then fTick = en.Get("fuegoTick")
			fTick = fTick + 1
			If fTick >= 30 Then
				fTick = 0
				Dim hpFuego As Int = en.Get("hp") - 1
				en.Put("hp", hpFuego)
				' Texto flotante rojo por quemadura
				render.AgregarTextoFlotante("-1", ex + ew / 2, ey - 6dip, Colors.RGB(255, 90, 20), False)
				If hpFuego <= 0 Then
					Dim ptosFuego As Int = IIf(tipo = TIPO_GOLIATH, 100, IIf(tipo = TIPO_BUITRE, 50, 75))
					puntosPendientes = puntosPendientes + ptosFuego
					CrearExplosion(ex + ew / 2, ey + eh / 2)
					render.SpawnDrop(ex + ew / 2, ey + eh / 2, sueloY)
					If jugador.GetIsGigaAttacking = False Then
						Starter.energiaGiga = Min(Starter.energiaGigaMax, Starter.energiaGiga + 10.0)
					End If
					Starter.chipsRun = Starter.chipsRun + 1
					Starter.MiDB.AgregarChips(Starter.usuarioActual, 1)
					enemigos.RemoveAt(i)
					Continue
				End If
			End If
			en.Put("fuegoTick", fTick)
		End If

		' Daño por contacto con el jugador (con hurtbox ajustada interiormente)
		' En el tutorial Cuphead los drones son dianas de práctica estáticas y no dañan al jugador por contacto
		If Starter.modoTutorialCuphead = False Then
			If jugador.cooldownDanoX = 0 Then
				Dim eL As Float = GetHitboxEnemigoL(ex, ew)
				Dim eR As Float = GetHitboxEnemigoR(ex, ew)
				Dim eT As Float = GetHitboxEnemigoT(ey, eh)
				Dim eB As Float = GetHitboxEnemigoB(ey, eh)

				If jugador.GetHurtboxL < eR And jugador.GetHurtboxR > eL And _
				   jugador.GetHurtboxT < eB And jugador.GetHurtboxB > eT Then
					Dim esGeyserDormido As Boolean = False
					If tipo = TIPO_LAVA_GEYSER Then
						Dim stGeyHurt As String = en.Get("estado")
						If stGeyHurt = "espera" Or stGeyHurt = "aviso" Then esGeyserDormido = True
					End If

					If esGeyserDormido = False Then
						jugador.AplicarDano(en.Get("danoContacto"))
						render.AplicarShake(4dip, 5)

						' Volcano Meteor: al impactar contra el jugador aplica daño y estalla de inmediato
						If tipo = TIPO_METEOR Then
							CrearExplosionLava(ex + ew / 2, ey + eh / 2)
							CrearExplosion(ex + ew / 2, ey + eh / 2)
							en.Put("chocado", True)
							en.Put("hp", 0)
							en.Put("muerto", True)
						End If
					End If
				End If
			End If
		End If

		' ── 2. DESPACHO DE IA (Si está aturdido por RAYO, no actúa este frame) ──
		If rTimer <= 0 Then
			If tipo = TIPO_GOLIATH Then
				IAGoliath(en, ex, ey, ew, eh, jugador.pX, sueloY)
			Else If tipo = TIPO_BUITRE Then
				IABuitre(en, ex, ey, ew, eh, jugador.pX, camX, anchoPantalla, sueloY)
			Else If tipo = TIPO_SOLDADO Then
				IASoldado(en, ex, ey, ew, eh, jugador.pX, sueloY)
			Else If tipo = TIPO_VOLADOR Then
				IAVolador(en, ex, ey, ew, eh, jugador.pX, camX, anchoPantalla, sueloY)
			Else If tipo = TIPO_SALTARIN Then
				IASaltarin(en, ex, ey, ew, eh, jugador.pX, sueloY, jugador.proyectiles)
			Else If tipo = TIPO_TUTORIAL_DRON Then
				IATutorialDron(en, ex, ey, ew, eh, jugador.pX, camX, anchoPantalla, sueloY)
			Else If tipo = TIPO_TUTORIAL_TORRETA Then
				IATutorialTorreta(en, ex, ey, ew, eh, jugador.pX, sueloY)
			Else If tipo = TIPO_TUTORIAL_RUNNER Then
				IATutorialRunner(en, ex, ey, ew, eh, jugador.pX, sueloY)
			Else If tipo = TIPO_MAGMA_MINER Then
				IAMagmaMiner(en, ex, ey, ew, eh, jugador.pX, jugador.pY, sueloY)
			Else If tipo = TIPO_LAVA_DROPPER Then
				IALavaDropper(en, ex, ey, ew, eh, jugador.pX, sueloY)
			Else If tipo = TIPO_THERMAL_TURRET Then
				IAThermalTurret(en, ex, ey, ew, eh, jugador.pX, sueloY)
			Else If tipo = TIPO_WHEEL_HOG Then
				IAWheelHog(en, ex, ey, ew, eh, jugador.pX, jugador.pY, sueloY)
			Else If tipo = TIPO_METEOR Then
				IAMeteor(en, ex, ey, ew, eh, sueloY)
			Else If tipo = TIPO_LAVA_GEYSER Then
				IALavaGeyser(en, ex, ey, ew, eh, sueloY)
			Else If tipo = TIPO_EARTH_COMMANDER Then
				IAEarthCommander(en, ex, ey, ew, eh, jugador.pX, jugador.pY, sueloY)
			Else If tipo = TIPO_HEAD_GUNNER_RED Then
				IAHeadGunnerRed(en, ex, ey, ew, eh, jugador.pX, jugador.pY, sueloY)
			End If
		End If
		ex = en.Get("x")
		ey = en.Get("y")

		' ── 3. COLISIÓN BALAS DEL JUGADOR → ESTE ENEMIGO ──────────
		Dim enId As Int = 0
		If en.ContainsKey("id") Then enId = en.Get("id")

		For j = jugador.proyectiles.Size - 1 To 0 Step -1
			If j >= jugador.proyectiles.Size Then Continue
			Dim bala   As Map   = jugador.proyectiles.Get(j)
			Dim bx     As Float = bala.Get("x")
			Dim by     As Float = bala.Get("y")
			Dim bNivel As Int   = bala.Get("nivel")

			' Evitar que una bala golpee al MISMO enemigo múltiples veces consecutivas
			If bala.ContainsKey("lastHitId") Then
				If bala.Get("lastHitId") = enId Then Continue
			End If

			Dim ehL As Float = GetHitboxEnemigoL(ex, ew)
			Dim ehR As Float = GetHitboxEnemigoR(ex, ew)
			Dim ehT As Float = GetHitboxEnemigoT(ey, eh)
			Dim ehB As Float = GetHitboxEnemigoB(ey, eh)

			Dim bRad As Float = 16dip
			If bala.ContainsKey("tamano") Then bRad = bRad * bala.Get("tamano")

			If (bx + bRad) > ehL And (bx - bRad) < ehR And (by + bRad) > ehT And (by - bRad) < ehB Then

				bala.Put("lastHitId", enId)

				' ── Calcular daño con todas las mejoras ──
				Dim danoBase  As Int = 1 + (bNivel * 2)

				' NOVA BUSTER: disparo nivel 2 hace x3 daño
				If Starter.superBuster And bNivel = 2 Then
					danoBase = danoBase * 3
				End If

				' Multiplicador global (MEGABUSTER+)
				Dim danoFinal As Int = Round(danoBase * Starter.multDano)

				' ── Determinación previa del elemento de la bala ──
				elemBala = "NINGUNO"
				If bala.ContainsKey("elemento") Then elemBala = bala.Get("elemento")

				' CRITICAL HIT: el proyectil viene marcado según probabilidad
				esCritico = False
				If bala.ContainsKey("critico") Then esCritico = bala.Get("critico")
				If esCritico Then
					danoFinal = danoFinal * 2
					render.AplicarShake(4.5dip, 6)   ' Sacudida en impacto crítico
				End If

				' == RESISTENCIA Y BLINDAJE DE SCRAP HOG (WHEEL HOG) ==
				If tipo = TIPO_WHEEL_HOG Then
					Dim velXHog As Float = en.Get("velX")
					Dim miraDerHog As Boolean = (velXHog >= 0)
					' Determinar si el disparo viene de frente o por la espalda
					Dim esFrontalHog As Boolean = False
					If miraDerHog And bx > ex + ew * 0.4 Then
						esFrontalHog = True
					Else If Not(miraDerHog) And bx < ex + ew * 0.6 Then
						esFrontalHog = True
					End If

					' Disparo de Buster frontal normal (nivel 0): blindaje absorbe impacto -> 1 daño
					If esFrontalHog And bNivel = 0 Then
						danoFinal = 1
					End If

					' Si recibe impacto de Hielo: se congela en seco durante 2.5 segundos (150 ticks)
					If elemBala = "HIELO" Or Starter.elementoActivo = "HIELO" Then
						en.Put("hieloTimer", 150)
						en.Put("estado", "patrulla")
						en.Put("timerEstado", 0)
						en.Put("atacando", False)
					End If
				End If

				' Volcano Meteor: si recibe impacto de Hielo, muere de 1 solo golpe instantáneo
				If tipo = TIPO_METEOR Then
					If elemBala = "HIELO" Or Starter.elementoActivo = "HIELO" Then
						danoFinal = en.Get("hp")
					End If
				End If

				' Lava Geyser: si recibe impacto de Hielo se solidifica y cae al fondo de la poza
				If tipo = TIPO_LAVA_GEYSER Then
					If elemBala = "HIELO" Or Starter.elementoActivo = "HIELO" Then
						en.Put("solidificado", True)
						en.Put("estado",       "solidificado")
						en.Put("velY",         2.5dip)
						en.Put("atacando",     False)
						en.Put("hieloTimer",   180)
					End If
				End If

				' == RESISTENCIA Y BLINDAJE DE EARTH COMMANDER (MEGA MAN X3) ==
				If tipo = TIPO_EARTH_COMMANDER Then
					If elemBala = "HIELO" Or Starter.elementoActivo = "HIELO" Then
						danoFinal = en.Get("hp")   ' Disparo de Hielo destruye de 1 golpe instantáneo
					Else
						Dim tieneEscudo As Boolean = True
						If en.ContainsKey("escudoActivo") Then tieneEscudo = en.Get("escudoActivo")

						' Disparo normal de Buster con escudo activo: rebote reflectante sin daño
						If tieneEscudo And bNivel = 0 And Not(Starter.superBuster) Then
							danoFinal = 0
							render.AgregarTextoFlotante("¡DEFLECTADO!", ex + ew / 2, ey - 6dip, Colors.RGB(200, 200, 220), False)
							render.AplicarShake(2.0dip, 3)
						End If
					End If
				End If

				' == RESISTENCIA Y COMBATE DE HEAD GUNNER CUSTOM RED (MEGA MAN X3) ==
				If tipo = TIPO_HEAD_GUNNER_RED Then
					Dim esCabezaHGR As Boolean = False
					If en.ContainsKey("esCabeza") Then esCabezaHGR = en.Get("esCabeza")

					' Disparo de Hielo: se congela por completo y estalla sin eyección
					If elemBala = "HIELO" Or Starter.elementoActivo = "HIELO" Then
						danoFinal = en.Get("hp")
						en.Put("noEyectar", True)
					' Buster cargado directo mientras está completo: muere instantáneo sin eyectar
					Else If esCabezaHGR = False And (bNivel > 0 Or Starter.superBuster) Then
						danoFinal = en.Get("hp")
						en.Put("noEyectar", True)
					' Disparo normal o crítico: si baja a HP <= 2, eyecta la cabeza
					Else If esCabezaHGR = False And en.Get("noEyectar") = False Then
						Dim vidaRestanteHGR As Int = en.Get("hp") - danoFinal
						If vidaRestanteHGR > 0 And (vidaRestanteHGR <= 2 Or esCritico) Then
							en.Put("esCabeza",    True)
							en.Put("w",           32dip)
							en.Put("h",           30dip)
							en.Put("y",           ey - 20dip)
							en.Put("estado",      "cabeza_voladora")
							en.Put("velX",        IIf(bx < ex, 3.0dip, -3.0dip))
							en.Put("tVuelo",      0)
							CrearExplosion(ex + ew / 2, ey + eh - 10dip)
							render.AgregarTextoFlotante("¡EYECCIÓN!", ex + ew / 2, ey - 12dip, Colors.RGB(255, 100, 50), False)
							render.AplicarShake(2.5dip, 3)
						End If
					End If
				End If



				' ── APLICAR EFECTO ELEMENTAL / FUSIÓN AL IMPACTO ──

				Dim colTextoPop As Int = Colors.White
				If esCritico Then
					colTextoPop = Colors.RGB(255, 215, 0)   ' Oro radiante
				Else
					Select Case elemBala
						Case "HIELO"           : colTextoPop = Colors.RGB(60, 220, 255)
						Case "FUEGO"           : colTextoPop = Colors.RGB(255, 90, 20)
						Case "RAYO"            : colTextoPop = Colors.RGB(255, 235, 40)
						Case "VAPOR_TERMICO"   : colTextoPop = Colors.RGB(210, 110, 255)
						Case "PLASMA_NOVA"     : colTextoPop = Colors.RGB(255, 150, 0)
						Case "SUPERCONDUCTOR"  : colTextoPop = Colors.RGB(100, 245, 255)
						Case Else              : colTextoPop = Colors.White
					End Select
				End If

				Select Case elemBala
					Case "HIELO"
						en.Put("hieloTimer", 180)   ' Ralentizado 3 segundos
					Case "FUEGO"
						en.Put("fuegoTimer", 180)   ' Quemadura 3 segundos
					Case "RAYO"
						en.Put("rayoTimer", 45)     ' Aturdido 0.75 segundos
						' Descarga eléctrica encadenada controlada a enemigos cercanos (máx 2)
						Dim zapCount As Int = 0
						Dim k As Int
						For k = 0 To enemigos.Size - 1
							If k <> i And zapCount < 2 Then
								Dim otroEn As Map = enemigos.Get(k)
								Dim otroX As Float = otroEn.Get("x")
								Dim otroY As Float = otroEn.Get("y")
								Dim distOtro As Float = Sqrt(Power(otroX - ex, 2) + Power(otroY - ey, 2))
								If distOtro < 220 Then
									zapCount = zapCount + 1
									otroEn.Put("rayoTimer", 35)
									Dim dmgZap As Int = Max(1, Round(danoFinal * 0.5))
									Dim hpOtro As Int = otroEn.Get("hp") - dmgZap
									otroEn.Put("hp", Max(0, hpOtro))
									render.AgregarTextoFlotante("-" & dmgZap, otroX + 30dip, otroY - 5dip, Colors.RGB(255, 235, 40), False)
									If hpOtro <= 0 Then otroEn.Put("muerto", True)
								End If
							End If
						Next
					Case "VAPOR_TERMICO"
						en.Put("hieloTimer", 180)
						en.Put("fuegoTimer", 200)
					Case "PLASMA_NOVA"
						en.Put("fuegoTimer", 180)
						en.Put("rayoTimer", 50)
						' Explosión voltaica ígnea de plasma en área controlada (máx 2)
						Dim novaCount As Int = 0
						For k = 0 To enemigos.Size - 1
							If k <> i And novaCount < 2 Then
								Dim otroEnP As Map = enemigos.Get(k)
								Dim otroXP As Float = otroEnP.Get("x")
								Dim otroYP As Float = otroEnP.Get("y")
								Dim distOtroP As Float = Sqrt(Power(otroXP - ex, 2) + Power(otroYP - ey, 2))
								If distOtroP < 240 Then
									novaCount = novaCount + 1
									otroEnP.Put("fuegoTimer", 120)
									otroEnP.Put("rayoTimer", 35)
									Dim dmgP As Int = Max(2, Round(danoFinal * 0.7))
									Dim hpOtroP As Int = otroEnP.Get("hp") - dmgP
									otroEnP.Put("hp", Max(0, hpOtroP))
									render.AgregarTextoFlotante("-" & dmgP, otroXP + 30dip, otroYP - 5dip, Colors.RGB(255, 140, 0), False)
									If hpOtroP <= 0 Then otroEnP.Put("muerto", True)
								End If
							End If
						Next
					Case "SUPERCONDUCTOR"
						en.Put("hieloTimer", 240)
						en.Put("rayoTimer", 60)
				End Select

				' Spawn número de daño flotante sobre el enemigo
				If danoFinal > 0 Then
					render.AgregarTextoFlotante("-" & danoFinal, ex + ew / 2, ey - 6dip, colTextoPop, esCritico)
				End If

				' Aplicar daño al enemigo
				Dim vidaRestante As Int = en.Get("hp") - danoFinal
				en.Put("hp", Max(0, vidaRestante))

				' PIERCE BUSTER: perfora hasta 2 enemigos antes de consumirse
				Dim esPerforante As Boolean = False
				If bala.ContainsKey("perforante") Then esPerforante = bala.Get("perforante")
				If esPerforante Then
					Dim pCount As Int = 2
					If bala.ContainsKey("pierceCount") Then pCount = bala.Get("pierceCount")
					pCount = pCount - 1
					bala.Put("pierceCount", pCount)
					If pCount <= 0 Then
						jugador.proyectiles.RemoveAt(j)
					End If
				Else
					jugador.proyectiles.RemoveAt(j)
				End If

				' Enemigo muerto
				If vidaRestante <= 0 Then
					Dim puntos As Int = IIf(tipo = TIPO_GOLIATH, 100, IIf(tipo = TIPO_BUITRE, 50, 75))
					puntosPendientes = puntosPendientes + puntos
					CrearExplosion(ex + ew / 2, ey + eh / 2)
					' Soltar cápsula de energía con probabilidad
					render.SpawnDrop(ex + ew / 2, ey + eh / 2, sueloY)
					' Recargar energía Giga Attack (+10%)
					If jugador.GetIsGigaAttacking = False Then
						Starter.energiaGiga = Min(Starter.energiaGigaMax, Starter.energiaGiga + 10.0)
					End If
					Starter.chipsRun = Starter.chipsRun + 1
					Starter.MiDB.AgregarChips(Starter.usuarioActual, 1)
					enemigos.RemoveAt(i)
					Exit
				End If

			End If
		Next
	Next
End Sub
' ─── IA SOLDADO: camina hacia X, dispara cada 2 segundos ───
Private Sub IASoldado(en As Map, ex As Float, ey As Float, _
                       ew As Int, eh As Int, pX As Float, sueloY As Float)
	Dim vel As Float = en.Get("velX")
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then vel = vel * 0.5   ' Ralentización por Hielo
	End If
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	' Caminar hacia el jugador
	If pX > ex + ew / 2 Then
		ex = ex + vel
	Else
		ex = ex - vel
	End If

	' Contener dentro de los límites de la sección
	If ex < limIzq       Then ex = limIzq
	If ex + ew > limDer  Then ex = limDer - ew

	Dim t As Int = en.Get("timerDisparo") - 1
	If t <= 0 Then
		DispararProyectilEnemigo(en, ex + ew/2, ey + eh * 0.40, False, pX)
		t = 120
	End If
	en.Put("timerDisparo", t)
	en.Put("atacando", t <= 20)

	en.Put("x", ex)
	en.Put("y", ey)
End Sub

' ─── IA VOLADOR: patrulla con vuelo ondulante accesible por salto y dispara proyectil dirigido ───
Private Sub IAVolador(en As Map, ex As Float, ey As Float, _
                       ew As Int, eh As Int, pX As Float, _
                       camX As Float, anchoPantalla As Float, sueloY As Float)

	Dim vel As Float = en.Get("velX")
	Dim slowMult As Float = 1.0
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then slowMult = 0.5   ' Ralentización por Hielo
	End If
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	' Mover horizontalmente
	ex = ex + (vel * slowMult)

	' Bounce en límites de sección
	If ex < limIzq Then
		ex  = limIzq
		vel = Abs(vel)
		en.Put("velX", vel)
	Else If ex + ew > limDer Then
		ex  = limDer - ew
		vel = -Abs(vel)
		en.Put("velX", vel)
	End If

	' VUELO ONDULANTE DINÁMICO (Seno) a altura alcanzable con salto estándar
	Dim yBase As Float = sueloY - 135dip
	If en.ContainsKey("yBase") Then yBase = en.Get("yBase")
	Dim tVuelo As Int = 0
	If en.ContainsKey("tVuelo") Then tVuelo = en.Get("tVuelo")
	tVuelo = tVuelo + 1
	en.Put("tVuelo", tVuelo)
	ey = yBase + Sin(tVuelo * 0.05) * 22dip   ' Ondula suavemente entre sueloY-157dip y sueloY-113dip

	' Disparo plasma dirigido hacia abajo-adelante hacia Mega Man
	Dim t As Int = en.Get("timerDisparo") - 1
	If t <= 0 Then
		Dim centroVolador As Float = ex + ew / 2
		Dim distH As Float = Abs(centroVolador - pX)

		If distH < anchoPantalla * 0.65 Then
			Dim p As Map : p.Initialize
			p.Put("x",        centroVolador)
			p.Put("y",        ey + eh)
			' Proyectil cae hacia abajo con ligero ángulo hacia el jugador
			Dim dirX As Float = (pX - centroVolador) * 0.015
			dirX = Max(-3.0, Min(3.0, dirX))
			p.Put("velX",     dirX)
			p.Put("velY",     5.5dip)
			p.Put("rastrero", False)
			proyectilesEnemigos.Add(p)
		End If
		t = 100   ' Cadencia de disparo
	End If
	en.Put("timerDisparo", t)
	en.Put("atacando", t <= 20)
	
	en.Put("x", ex)
	en.Put("y", ey)
End Sub

' ─── IA SALTARÍN: Salta con cooldown de 2 a 3 segundos (patrulla parabólica alta para dash de X) ───
Private Sub IASaltarin(en As Map, ex As Float, ey As Float, _
                        ew As Int, eh As Int, pX As Float, _
                        sueloY As Float, proyectilesJ As List)

	Dim velXLocal   As Float   = 0.0
	If en.ContainsKey("velX") Then velXLocal = en.Get("velX")
	Dim velYLocal   As Float   = 0.0
	If en.ContainsKey("velY") Then velYLocal = en.Get("velY")
	Dim enSuelo     As Boolean = True
	If en.ContainsKey("enSuelo") Then enSuelo = en.Get("enSuelo")
	Dim timerSalto  As Int     = 120
	If en.ContainsKey("timerSalto") Then timerSalto = en.Get("timerSalto")
	Dim dirX        As Int     = -1
	If en.ContainsKey("dirX") Then dirX = en.Get("dirX")
	If dirX = 0 Then dirX = -1

	Dim limIzq      As Float   = en.Get("limIzq")
	Dim limDer      As Float   = en.Get("limDer")

	Dim slowMult As Float = 1.0
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then slowMult = 0.5   ' Ralentización por Hielo
	End If

	' ── 1. ESTADO EN EL SUELO (Cooldown de 2 a 3 segundos antes del siguiente salto) ──
	If enSuelo Then
		timerSalto = timerSalto - 1

		' Al agotarse el cooldown de 2 a 3 segundos, salta hacia Mega Man
		If timerSalto <= 0 Then
			enSuelo   = False
			dirX      = IIf(pX > ex + ew / 2, 1, -1)   ' Salta hacia la dirección del jugador
			velYLocal = -24.5 * slowMult               ' Impulso vertical parabólico alto
			velXLocal = dirX * 7.5 * slowMult          ' Impulso horizontal de desplazamiento
			ey        = ey - 6dip                      ' Desprenderse del suelo en este frame
		End If

	' ── 2. ESTADO EN EL AIRE (Vuelo parabólico amplio y alto) ──
	Else
		' Avance horizontal
		ex = ex + velXLocal

		' Rebote en los extremos de la pantalla/sección: cambia de dirección para patrullar al otro lado
		If ex <= limIzq Then
			ex = limIzq
			dirX = 1
			velXLocal = Abs(velXLocal)
		Else If ex + ew >= limDer Then
			ex = limDer - ew
			dirX = -1
			velXLocal = -Abs(velXLocal)
		End If

		' Gravedad parabólica suave para mayor tiempo de sustentación aérea
		velYLocal = velYLocal + 0.76
		ey        = ey + velYLocal

		' Detección de aterrizaje en el suelo
		If ey + eh >= sueloY Then
			ey         = sueloY - eh
			velYLocal  = 0
			velXLocal  = 0
			enSuelo    = True
			timerSalto = Rnd(120, 181)   ' Cooldown estricto de 2 a 3 segundos (120 a 180 ticks a 60 FPS)
		End If
	End If

	en.Put("velX",       velXLocal)
	en.Put("velY",       velYLocal)
	en.Put("dirX",       dirX)
	en.Put("timerSalto", timerSalto)
	en.Put("enSuelo",    enSuelo)
	en.Put("atacando",   enSuelo = False)   ' False = saltarin_parado.png, True = saltarin_saltando.png
	en.Put("x",          ex)
	en.Put("y",          ey)

End Sub

' ─────────────────────────────────────────────────────────────
'  IA TUTORIAL DRON
' ─────────────────────────────────────────────────────────────
Private Sub IATutorialDron(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, _
                           pX As Float, camX As Float, anchoPantalla As Float, sueloY As Float)
	' En el tutorial Cuphead actúan como dianas de práctica estáticas (sin patrullaje hostil ni disparos)
	If Starter.modoTutorialCuphead Then
		Dim tvTut As Int = en.Get("tVuelo") + 1
		en.Put("tVuelo", tvTut)
		Dim yBaseTut As Float = en.Get("yBase")
		en.Put("y", yBaseTut + Sin(tvTut * 0.05) * 5dip)
		Return
	End If
	Dim vx As Float = en.Get("velX")
	Dim st As Int   = en.Get("sentido")
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	ex = ex + vx * st
	If ex < limIzq Then
		ex = limIzq : st = 1
	Else If ex + ew > limDer Then
		ex = limDer - ew : st = -1
	End If
	en.Put("x", ex)
	en.Put("sentido", st)

	Dim tv As Int = en.Get("tVuelo") + 1
	en.Put("tVuelo", tv)
	Dim yBase As Float = en.Get("yBase")
	en.Put("y", yBase + Sin(tv * 0.06) * 12dip)

	' Disparo ocasional de plasma suave
	Dim td As Int = en.Get("timerDisparo") - 1
	If td <= 0 Then
		td = 100
		If Abs(pX - ex) < anchoPantalla * 0.75 Then
			DispararProyectilEnemigo(en, ex + ew / 2, en.Get("y") + eh / 2, False, pX)
		End If
	End If
	en.Put("timerDisparo", td)
End Sub

' ─────────────────────────────────────────────────────────────
'  IA TUTORIAL TORRETA
' ─────────────────────────────────────────────────────────────
Private Sub IATutorialTorreta(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, _
                              pX As Float, sueloY As Float)
	If Starter.modoTutorialCuphead Then
		en.Put("y", sueloY - eh)
		Return
	End If
	Dim td As Int = en.Get("timerDisparo") - 1
	If td <= 0 Then
		td = 90
		If Abs(pX - ex) < 800dip Then
			DispararProyectilEnemigo(en, IIf(pX < ex, ex - 10dip, ex + ew + 10dip), ey + eh * 0.35, False, pX)
		End If
	End If
	en.Put("timerDisparo", td)
	en.Put("sentido", IIf(pX > ex, 1, -1))
	en.Put("y", sueloY - eh)
End Sub

' ─────────────────────────────────────────────────────────────
'  IA TUTORIAL RUNNER
' ─────────────────────────────────────────────────────────────
Private Sub IATutorialRunner(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, _
                             pX As Float, sueloY As Float)
	Dim vx As Float = en.Get("velX")
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	' Corre en dirección hacia el jugador
	If pX < ex Then
		ex = ex - vx
		en.Put("sentido", -1)
	Else
		ex = ex + vx
		en.Put("sentido", 1)
	End If

	If ex < limIzq Then ex = limIzq
	If ex + ew > limDer Then ex = limDer - ew
	en.Put("x", ex)
	en.Put("y", sueloY - eh)
End Sub

' ─────────────────────────────────────────────────────────────
'  IA GOLIATH
' ─────────────────────────────────────────────────────────────
Private Sub IAGoliath(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, sueloY As Float)
	If ey + eh < sueloY Then
		ey = ey + 2.5
		en.Put("timerAccion", 60)
	Else
		ey = sueloY - eh
	End If

	Dim t      As Int = en.Get("timerAccion") - 1
	Dim cuenta As Int = en.Get("contadorRafaga")

	If t <= 0 Then
		If cuenta < 3 Then
			' Disparo normal
			DispararProyectilEnemigo(en, ex, ey + (eh * 0.5), False, pX)
			cuenta = cuenta + 1
			t = 85
		Else
			' Último disparo de la ráfaga (rastrero)
			DispararProyectilEnemigo(en, ex, sueloY - 10dip, True, pX)
			cuenta = 0
			t = 150   ' Pausa larga
			en.Put("atacando", False)
		End If
		en.Put("contadorRafaga", cuenta)
	End If

	en.Put("timerAccion", t)
	en.Put("x", ex)
	en.Put("y", ey)
End Sub

' ─────────────────────────────────────────────────────────────
'  IA BUITRE — usa límites absolutos de sección (no camX)
' ─────────────────────────────────────────────────────────────
Private Sub IABuitre(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, _
                      pX As Float, camX As Float, anchoPantalla As Float, sueloY As Float)

	' Leer límites absolutos calculados al nacer
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")
	Dim vel    As Float = en.Get("velX")
	Dim slowMult As Float = 1.0
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then slowMult = 0.5   ' Ralentización por Hielo
	End If

	Select en.Get("estado")

		Case "acechando"
			en.Put("atacando", False)

			' Mover horizontalmente con factor de ralentización
			ex = ex + (vel * slowMult)

			' Bounce con corrección de posición + dirección forzada
			If ex < limIzq Then
				ex  = limIzq          ' corregir posición
				vel = Abs(vel)         ' forzar dirección DERECHA
				en.Put("velX", vel)
			Else If ex + ew > limDer Then
				ex  = limDer - ew     ' corregir posición
				vel = -Abs(vel)        ' forzar dirección IZQUIERDA
				en.Put("velX", vel)
			End If

			' Iniciar picada cuando está cerca del jugador (centro a centro)
			Dim centroBuitre As Float = ex + ew / 2
			If Abs(centroBuitre - pX) < 80 Then
				en.Put("estado", "picada")
			End If

		Case "picada"
			en.Put("atacando", True)
			ey = ey + 15    ' caída rápida hacia el suelo

			If ey + eh >= sueloY Then
				ey = sueloY - eh
				en.Put("estado", "recuperando")
				en.Put("timer",  30)
			End If

		Case "recuperando"
			en.Put("atacando", False)
			Dim t As Int = en.Get("timer") - 1
			en.Put("timer", t)
			If t <= 0 Then en.Put("estado", "subiendo")

		Case "subiendo"
			en.Put("atacando", False)
			ey = ey - 6

			' Al volver a la altura de patrulla, reasegurar posición dentro de límites
			If ey <= 80 Then
				ey = 80
				' Corregir X por si se desplazó durante la picada
				If ex < limIzq       Then ex = limIzq
				If ex + ew > limDer  Then ex = limDer - ew
				en.Put("estado", "acechando")
			End If

	End Select

	en.Put("x", ex)
	en.Put("y", ey)
End Sub
' ============================================================
' ConsumirPuntosGanados — devuelve los puntos acumulados desde
' la última vez que se llamó, y reinicia el contador a 0.
' Llamar UNA vez por tick desde ActJuego.
' ============================================================
' ============================================================
'  IA ENEMIGOS DE FUEGO (NIVEL 1 - BIOMA VOLCÁNICO)
' ============================================================
Private Sub IAMagmaMiner(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, pY As Float, sueloY As Float)
	Dim velX As Float = en.Get("velX")
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")
	Dim sopleteTimer As Int = 0
	If en.ContainsKey("sopleteTimer") Then sopleteTimer = en.Get("sopleteTimer")

	If sopleteTimer <= 0 Then
		ex = ex + velX
		If ex <= limIzq Then
			ex = limIzq
			velX = Abs(velX)
		Else If ex + ew >= limDer Then
			ex = limDer - ew
			velX = -Abs(velX)
		End If

		' Proximidad a Mega Man: si está a menos de 150dip en rango frontal
		If Abs(pX - (ex + ew / 2)) < 150dip And pY >= sueloY - 260dip Then
			sopleteTimer = 60
			velX = IIf(pX < ex, -Abs(velX), Abs(velX))
			en.Put("atacando", True)
		Else
			en.Put("atacando", False)
		End If
	Else
		sopleteTimer = sopleteTimer - 1
		en.Put("atacando", True)
		' Disparos de fuego frontal telegrafiado
		If sopleteTimer = 45 Or sopleteTimer = 30 Or sopleteTimer = 15 Then
			Dim dirF As Float = IIf(velX > 0, 1.0, -1.0)
			Dim spawnFX As Float = IIf(dirF > 0, ex + ew * 0.9, ex + ew * 0.1)
			DispararLavaParabolica(en, spawnFX, ey + eh * 0.65, dirF * 6.5dip, -1.5dip, 2)
		End If
		If sopleteTimer <= 0 Then
			en.Put("atacando", False)
		End If
	End If

	en.Put("x", ex)
	en.Put("velX", velX)
	en.Put("sopleteTimer", sopleteTimer)
End Sub

Private Sub IALavaDropper(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, sueloY As Float)
	Dim estado As String = en.Get("estado")
	Dim velY As Float = 0
	If en.ContainsKey("velY") Then velY = en.Get("velY")

	If estado = "colgado" Then
		en.Put("atacando", False)
		' Si Mega Man cruza por debajo (margen estrecho)
		If Abs(pX - (ex + ew / 2)) < 85dip Then
			estado = "cayendo"
			velY = 1.0
			en.Put("atacando", True)
		End If
	Else If estado = "cayendo" Then
		velY = velY + 0.9
		ey = ey + velY
		en.Put("atacando", True)

		' Impacto contra el suelo de la seccion
		If ey + eh >= sueloY Then
			ey = sueloY - eh
			CrearExplosion(ex + ew / 2, sueloY - 20dip)
			' Expulsa 2 esquirlas de lava a los lados
			DispararLavaParabolica(en, ex + ew / 2, sueloY - 14dip,  6.0dip, -3.0dip, 2)
			DispararLavaParabolica(en, ex + ew / 2, sueloY - 14dip, -6.0dip, -3.0dip, 2)
			en.Put("hp", 0)
			en.Put("muerto", True)
		End If
	End If

	en.Put("y", ey)
	en.Put("velY", velY)
	en.Put("estado", estado)
End Sub

Private Sub IAThermalTurret(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, sueloY As Float)
	Dim timerDisparo As Int = 120
	If en.ContainsKey("timerDisparo") Then timerDisparo = en.Get("timerDisparo")

	timerDisparo = timerDisparo - 1
	If timerDisparo <= 0 Then
		timerDisparo = 120   ' Dispara cada 2 segundos a 60 FPS
		Dim dirX As Float = IIf(pX > ex + ew / 2, 1.0, -1.0)
		Dim vx As Float = dirX * 6.0dip
		Dim vy As Float = -9.0dip
		DispararLavaParabolica(en, ex + ew / 2, ey + eh * 0.2, vx, vy, 3)
		en.Put("atacando", True)
	Else If timerDisparo < 100 Then
		en.Put("atacando", False)
	End If

	en.Put("timerDisparo", timerDisparo)
End Sub

' ============================================================
'  IA SCRAP HOG (WHEEL HOG - MEGA MAN X2)
' ============================================================
Private Sub IAWheelHog(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, pY As Float, sueloY As Float)
	Dim velX As Float = en.Get("velX")
	Dim estado As String = en.Get("estado")
	Dim timerEstado As Int = 0
	If en.ContainsKey("timerEstado") Then timerEstado = en.Get("timerEstado")
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	' Si está congelado por hielo, no ejecuta IA este frame
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then Return
	End If

	Select Case estado
		Case "patrulla"
			en.Put("aturdido", False)
			en.Put("atacando", False)
			ex = ex + velX
			If ex <= limIzq Then
				ex = limIzq
				velX = Abs(velX)
			Else If ex + ew >= limDer Then
				ex = limDer - ew
				velX = -Abs(velX)
			End If

			' Estado "aggro" (Detección):
			' Distancia horizontal < 220dip y misma altura (diferencia Y < 40dip)
			Dim distX As Float = Abs((pX + 15dip) - (ex + ew / 2))
			Dim distY As Float = Abs(pY - ey)
			If distX < 220dip And distY < 40dip Then
				' Se frena 0.3s en postura de caballito (aggro_inicio)
				estado = "aggro_inicio"
				timerEstado = 18   ' 0.3 segundos a 60 FPS
				velX = IIf(pX < ex, -1.8dip, 1.8dip)
				en.Put("atacando", True)
			End If

		Case "aggro_inicio"
			' Postura de caballito levantando la rueda delantera antes de cargar
			en.Put("atacando", True)
			timerEstado = timerEstado - 1
			If timerEstado <= 0 Then
				estado = "carga"
				timerEstado = 90   ' Duración de carga
				Dim dirCarga As Float = IIf(pX < ex, -1.0, 1.0)
				velX = dirCarga * 4.5dip
			End If

		Case "carga"
			' Acelera fuertemente hacia Mega Man a velX = 4.5dip
			en.Put("atacando", True)
			ex = ex + velX
			timerEstado = timerEstado - 1

			' Estado "choque": Si embistiendo golpea una pared o límite de plataforma
			If (velX < 0 And ex <= limIzq + 3dip) Or (velX > 0 And ex + ew >= limDer - 3dip) Or timerEstado <= 0 Then
				estado = "choque"
				timerEstado = 30   ' Aturdido 0.5s (30 ticks)
				' Rebota hacia atrás 15dip
				ex = ex + IIf(velX > 0, -15dip, 15dip)
				velX = 0
				en.Put("atacando", False)
				en.Put("aturdido", True)
			End If

		Case "choque"
			' Aturdido 0.5s tras el choque antes de volver a patrullar
			en.Put("aturdido", True)
			en.Put("atacando", False)
			timerEstado = timerEstado - 1
			If timerEstado <= 0 Then
				estado = "patrulla"
				en.Put("aturdido", False)
				' Invierte dirección y reanuda patrulla
				velX = IIf(ex <= limIzq + 25dip, 1.8dip, -1.8dip)
			End If
	End Select

	en.Put("x", ex)
	en.Put("velX", velX)
	en.Put("estado", estado)
	en.Put("timerEstado", timerEstado)
End Sub

' ============================================================
'  IA VOLCANO METEOR (METEORO DE FUEGO - MEGA MAN X4)
' ============================================================
Private Sub CrearMeteoro(x As Float, y As Float, sueloY As Float)
	Dim en As Map : en.Initialize
	en.Put("x",            x)
	en.Put("y",            y)
	en.Put("yBase",        y)
	en.Put("tipo",         TIPO_METEOR)
	en.Put("atacando",     True)
	en.Put("id",           Rnd(1000, 999999))
	en.Put("muerto",       False)
	en.Put("hieloTimer",   0)
	en.Put("fuegoTimer",   0)
	en.Put("rayoTimer",    0)
	en.Put("hp",           3)
	en.Put("hpMax",        3)
	en.Put("w",            44dip)
	en.Put("h",            42dip)
	en.Put("danoContacto", 4)
	en.Put("velX",         -1.6dip)
	en.Put("velY",         3.8dip)
	en.Put("estado",       "cayendo")
	en.Put("chocado",      False)
	en.Put("limIzq",       x - 1000dip)
	en.Put("limDer",       x + 1000dip)
	enemigos.Add(en)
End Sub

Private Sub IAMeteor(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, sueloY As Float)
	Dim velX As Float = en.Get("velX")
	Dim velY As Float = en.Get("velY")

	' Descenso continuo diagonal hacia la izquierda
	ex = ex + velX
	ey = ey + velY
	en.Put("atacando", True)

	' Colisión con el suelo: explosión de magma y salpicadura de fuego
	If ey + eh >= sueloY - 4dip Then
		ey = sueloY - eh
		CrearExplosionLava(ex + ew / 2, sueloY - 14dip)
		CrearExplosion(ex + ew / 2, sueloY - 14dip)
		' Salpicadura de fuego / fragmentos rasantes
		DispararLavaParabolica(en, ex + ew / 2, sueloY - 14dip,  4.0dip, -3.5dip, 2)
		DispararLavaParabolica(en, ex + ew / 2, sueloY - 14dip, -4.0dip, -3.5dip, 2)
		en.Put("chocado", True)
		en.Put("hp", 0)
		en.Put("muerto", True)
	Else If ex + ew < camXUltima - 160dip Or ey > sueloY + 60dip Then
		' Salió de la pantalla por la izquierda o el fondo
		en.Put("chocado", True)
		en.Put("hp", 0)
		en.Put("muerto", True)
	End If

	en.Put("x", ex)
	en.Put("y", ey)
End Sub

' ============================================================
'  IA LAVA GEYSER (BOMBA DE MAGMA QUE BROTA DE POZAS)
' ============================================================
Private Sub IALavaGeyser(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, sueloY As Float)
	Dim estado As String = en.Get("estado")
	Dim timerCiclo As Int = 180
	If en.ContainsKey("timerCiclo") Then timerCiclo = en.Get("timerCiclo")
	Dim velY As Float = 0
	If en.ContainsKey("velY") Then velY = en.Get("velY")
	Dim yBase As Float = sueloY + 20dip
	If en.ContainsKey("yBase") Then yBase = en.Get("yBase")

	' Si fue solidificado por Hielo: cae como roca inerte al fondo de la poza
	If en.ContainsKey("solidificado") Then
		If en.Get("solidificado") = True Then
			velY = velY + 0.45dip
			ey = ey + velY
			en.Put("atacando", False)
			If ey >= sueloY + 50dip Then
				en.Put("hp", 0)
				en.Put("muerto", True)
			End If
			en.Put("y", ey)
			en.Put("velY", velY)
			Return
		End If
	End If

	Select Case estado
		Case "espera"
			' Reposo sumergido bajo el magma durante intervalo rítmico (3.0 segundos)
			en.Put("atacando", False)
			timerCiclo = timerCiclo - 1
			ey = yBase
			velY = 0
			' 0.8s (48 ticks) antes de brotar pasa a estado aviso de efervescencia
			If timerCiclo <= 48 Then
				estado = "aviso"
			End If

		Case "aviso"
			' Genera burbujas y salpicaduras en la superficie de la lava antes de brotar
			timerCiclo = timerCiclo - 1
			ey = yBase
			velY = 0
			If timerCiclo Mod 12 = 0 Then
				CrearExplosionLava(ex + ew / 2, sueloY - 4dip)
			End If

			If timerCiclo <= 0 Then
				' Erupción vertical: impulso inicial potente
				estado = "erupcion"
				velY = -8.2dip
				en.Put("atacando", True)
				CrearExplosionLava(ex + ew / 2, sueloY - 4dip)
			End If

		Case "erupcion"
			' Física parabólica suave: asciende, frena suavemente por gravedad y vuelve a caer
			en.Put("atacando", True)
			ey = ey + velY
			velY = velY + 0.28dip

			' Al caer y reingresar a la superficie de la lava (Y >= sueloY - 6dip con velY > 0)
			If ey >= sueloY - 6dip And velY > 0 Then
				ey = yBase
				velY = 0
				estado = "espera"
				timerCiclo = 180   ' Intervalo de reposo de 3 segundos
				en.Put("atacando", False)
				CrearExplosionLava(ex + ew / 2, sueloY - 4dip)
			End If
	End Select

	en.Put("y", ey)
	en.Put("velY", velY)
	en.Put("estado", estado)
	en.Put("timerCiclo", timerCiclo)
End Sub

' ============================================================
'  IA EARTH COMMANDER (MEGA MAN X3 - CENTINELA FLOTANTE BLINDADO)
' ============================================================
Private Sub IAEarthCommander(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, pY As Float, sueloY As Float)
	Dim estado As String = en.Get("estado")
	Dim velX As Float = en.Get("velX")
	Dim timerEstado As Int = 0
	If en.ContainsKey("timerEstado") Then timerEstado = en.Get("timerEstado")
	Dim tVuelo As Int = 0
	If en.ContainsKey("tVuelo") Then tVuelo = en.Get("tVuelo")
	Dim yBase As Float = en.Get("yBase")
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	' Si está congelado por hielo, no ejecuta IA este frame
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then Return
	End If

	Select Case estado
		Case "patrulla"
			en.Put("escudoActivo", True)
			en.Put("atacando", False)

			' Desplazamiento horizontal a velX = 1.0dip
			ex = ex + velX
			If ex <= limIzq Then
				ex = limIzq
				velX = Abs(velX)
			Else If ex + ew >= limDer Then
				ex = limDer - ew
				velX = -Abs(velX)
			End If

			' Oscilación senoidal vertical: Y = baseY + Sin(tick * 0.08) * 14dip
			tVuelo = tVuelo + 1
			ey = yBase + Sin(tVuelo * 0.08) * 14dip

			' Estado "ataque": Mega Man a menos de 190dip y altura similar (dif Y < 35dip)
			Dim distX As Float = Abs((pX + 15dip) - (ex + ew / 2))
			Dim distY As Float = Abs(pY - ey)
			If distX < 190dip And distY < 35dip Then
				estado = "ataque"
				timerEstado = 72   ' Se detiene durante 1.2 segundos (72 ticks a 60 FPS)
				velX = IIf(pX < ex, -1.0dip, 1.0dip)
				en.Put("escudoActivo", False)
				en.Put("atacando", True)
			End If

		Case "ataque"
			' Se detiene, desactiva escudo y proyecta fuego horizontal a ambos lados
			en.Put("escudoActivo", False)
			en.Put("atacando", True)
			timerEstado = timerEstado - 1

			' Proyección de fuego horizontal a ambos lados durante el ataque
			If timerEstado = 50 Or timerEstado = 25 Then
				DispararLavaParabolica(en, ex + ew, ey + eh * 0.35,  6.0dip, 0, 2)
				DispararLavaParabolica(en, ex,      ey + eh * 0.35, -6.0dip, 0, 2)
			End If

			' Tras el ataque reanuda la patrulla y reactiva el escudo
			If timerEstado <= 0 Then
				estado = "patrulla"
				velX = IIf(velX > 0, 1.0dip, -1.0dip)
				en.Put("escudoActivo", True)
				en.Put("atacando", False)
			End If
	End Select

	en.Put("x", ex)
	en.Put("y", ey)
	en.Put("velX", velX)
	en.Put("estado", estado)
	en.Put("timerEstado", timerEstado)
	en.Put("tVuelo", tVuelo)
End Sub

Public Sub ConsumirPuntosGanados As Int
	Dim p As Int = puntosPendientes
	puntosPendientes = 0
	Return p
End Sub
' Recibe también el total de secciones para saber cuál es la sección del boss
Public Sub SetNivel(nivel As Int, totalSecciones As Int)
	nivelRun = nivel
	seccionesTotalNivel = totalSecciones
	nivelInicializadoContinuo = False
	enTransicionPuerta = False
End Sub

' ─────────────────────────────────────────────────────────────
'  IA HEAD GUNNER CUSTOM RED (MEGA MAN X3)
'  Bípedo acorazado con misil térmico guiado y eyección de cabeza voladora
' ─────────────────────────────────────────────────────────────
Private Sub IAHeadGunnerRed(en As Map, ex As Float, ey As Float, ew As Int, eh As Int, pX As Float, pY As Float, sueloY As Float)
	Dim estado As String = en.Get("estado")
	Dim velX As Float = en.Get("velX")
	Dim timerDisparo As Int = 180
	If en.ContainsKey("timerDisparo") Then timerDisparo = en.Get("timerDisparo")
	Dim timerEstado As Int = 0
	If en.ContainsKey("timerEstado") Then timerEstado = en.Get("timerEstado")
	Dim esCabeza As Boolean = False
	If en.ContainsKey("esCabeza") Then esCabeza = en.Get("esCabeza")
	Dim limIzq As Float = en.Get("limIzq")
	Dim limDer As Float = en.Get("limDer")

	' Orientación dinámica siempre mirando hacia Mega Man
	Dim miraDer As Boolean = (pX > ex)
	en.Put("miraDerecha", miraDer)

	' Si está congelado por hielo, no ejecuta IA este frame
	If en.ContainsKey("hieloTimer") Then
		If en.Get("hieloTimer") > 0 Then Return
	End If

	' ── FASE 2: CABEZA VOLADORA AUTÓNOMA (32x30dip) ──
	If esCabeza Then
		en.Put("atacando", True)
		Dim tVuelo As Int = 0
		If en.ContainsKey("tVuelo") Then tVuelo = en.Get("tVuelo")
		tVuelo = tVuelo + 1
		en.Put("tVuelo", tVuelo)

		' Vuela agresivamente hacia Mega Man a velX = 3.0dip
		If pX < ex - 8dip Then
			velX = -3.0dip
		Else If pX > ex + 8dip Then
			velX = 3.0dip
		End If

		' Seguimiento vertical suave a media altura con leve oscilación
		Dim targetHeadY As Float = pY - 10dip + Sin(tVuelo * 0.12) * 8dip
		If ey < targetHeadY - 4dip Then
			ey = ey + 1.5dip
		Else If ey > targetHeadY + 4dip Then
			ey = ey - 1.5dip
		End If

		ex = ex + velX
		If ex <= limIzq Then
			ex = limIzq
			velX = Abs(velX)
		Else If ex + ew >= limDer Then
			ex = limDer - ew
			velX = -Abs(velX)
		End If

		en.Put("x", ex)
		en.Put("y", ey)
		en.Put("velX", velX)
		Return
	End If

	' ── FASE 1: CUERPO COMPLETO EN TIERRA (48x56dip) ──
	' Asegurar apoyo sólido en el suelo
	ey = sueloY - eh

	' Chequeo de eyección de emergencia si HP baja a <= 2
	Dim hpActual As Int = en.Get("hp")
	If hpActual <= 2 And en.Get("noEyectar") = False Then
		en.Put("esCabeza", True)
		en.Put("w",        32dip)
		en.Put("h",        30dip)
		en.Put("y",        ey - 20dip)
		en.Put("estado",   "cabeza_voladora")
		en.Put("velX",     IIf(pX < ex, -3.0dip, 3.0dip))
		en.Put("tVuelo",   0)
		CrearExplosion(ex + ew / 2, ey + eh - 10dip)
		Return
	End If

	Dim distX As Float = Abs(pX - ex)

	Select Case estado
		Case "caminar"
			en.Put("atacando", False)

			' Se mueve a velX = 1.2dip hacia la dirección de Mega Man
			If pX < ex Then
				velX = -1.2dip
			Else
				velX = 1.2dip
			End If

			ex = ex + velX
			If ex <= limIzq Then
				ex = limIzq
				velX = Abs(velX)
			Else If ex + ew >= limDer Then
				ex = limDer - ew
				velX = -Abs(velX)
			End If

			' Si Mega Man está a menos de 240dip, decrementa el timer para disparar
			If distX < 240dip Then
				timerDisparo = timerDisparo - 1
				If timerDisparo <= 0 Then
					estado = "disparo"
					timerEstado = 30   ' 0.5s a 60 FPS
					en.Put("atacando", True)
				End If
			End If

		Case "disparo"
			en.Put("atacando", True)
			timerEstado = timerEstado - 1

			' Dispara el misil térmico a mitad de la animación (0.25s) a la altura del cañón
			If timerEstado = 15 Then
				Dim misilSpawnX As Float = IIf(miraDer, ex + ew + 4dip, ex - 4dip)
				DispararMisilTermico(en, misilSpawnX, ey + 16dip, pX, pY)
			End If

			If timerEstado <= 0 Then
				estado = "caminar"
				timerDisparo = 180   ' Cooldown de 3 segundos
				en.Put("atacando", False)
			End If

		Case Else
			estado = "caminar"
	End Select

	en.Put("x", ex)
	en.Put("y", ey)
	en.Put("velX", velX)
	en.Put("estado", estado)
	en.Put("timerDisparo", timerDisparo)
	en.Put("timerEstado", timerEstado)
End Sub

Public Sub LimpiarProyectiles
	proyectilesEnemigos.Clear
End Sub

Public Sub DanoMasivoGiga(dano As Int, render As ClaseRenderizado)
	Dim i As Int
	For i = enemigos.Size - 1 To 0 Step -1
		Dim en As Map = enemigos.Get(i)
		Dim hp As Int = en.Get("hp")
		Dim ex As Float = en.Get("x")
		Dim ey As Float = en.Get("y")
		Dim ew As Int = en.Get("w")
		Dim eh As Int = en.Get("h")
		Dim tipo As Int = en.Get("tipo")

		hp = hp - dano
		render.AgregarTextoFlotante("-" & dano, ex + ew / 2, ey + eh / 3, Colors.RGB(255, 215, 0), True)
		CrearExplosion(ex + ew / 2, ey + eh / 2)

		If hp <= 0 Then
			Dim puntos As Int = IIf(tipo = TIPO_GOLIATH, 100, IIf(tipo = TIPO_BUITRE, 50, 75))
			puntosPendientes = puntosPendientes + puntos
			CrearExplosion(ex + ew / 2, ey + eh / 2)
			render.SpawnDrop(ex + ew / 2, ey + eh / 2, ey + eh)
			enemigos.RemoveAt(i)
		Else
			en.Put("hp", hp)
		End If
	Next
End Sub

' ── Hitboxes interiores de enemigos ──
Private Sub GetHitboxEnemigoL(ex As Float, ew As Int) As Float
	Return ex + ew * 0.05
End Sub

Private Sub GetHitboxEnemigoR(ex As Float, ew As Int) As Float
	Return ex + ew * 0.95
End Sub

Private Sub GetHitboxEnemigoT(ey As Float, eh As Int) As Float
	Return ey
End Sub

Private Sub GetHitboxEnemigoB(ey As Float, eh As Int) As Float
	Return ey + eh
End Sub

' Configura enemigos didácticos exclusivos para la sala de entrenamiento Cuphead
Public Sub ConfigurarTutorialCuphead(sueloY As Float)
	nivelInicializadoContinuo = True
	enTransicionPuerta = False
	enemigos.Clear
	proyectilesEnemigos.Clear
	explosiones.Clear
	puntosPendientes = 0

	' Diana de Buster: Barricada destructible con 15 HP en X = 2250dip
	CrearEnemigoEscalado(2250dip, sueloY - 140dip, TIPO_TUTORIAL_TORRETA, sueloY, 0.6)
	If enemigos.Size > 0 Then
		Dim dM As Map = enemigos.Get(0)
		dM.Put("hp", 15)
		dM.Put("hpMax", 15)
	End If

	' 3 Drones de entrenamiento para la cámara de Giga Attack en X = 2950dip, 3050dip, 3150dip
	CrearEnemigoEscalado(2950dip, sueloY - 70dip, TIPO_TUTORIAL_DRON, sueloY, 0.4)
	CrearEnemigoEscalado(3050dip, sueloY - 120dip, TIPO_TUTORIAL_DRON, sueloY, 0.4)
	CrearEnemigoEscalado(3150dip, sueloY - 70dip, TIPO_TUTORIAL_DRON, sueloY, 0.4)
End Sub
