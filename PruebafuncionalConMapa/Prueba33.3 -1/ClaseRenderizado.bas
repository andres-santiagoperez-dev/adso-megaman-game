B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@

' ============================================================
' ClaseRenderizado.bas
' Responsabilidad ÚNICA: dibujar todo en pantalla cada frame.
' ============================================================

Sub Class_Globals
	' ── Modal de mejoras ──
	' Límites de las 3 tarjetas — se calculan en DibujarModalMejoras
	' y se leen desde ActJuego con los getters
	Private mC1L As Float : Private mC1R As Float
	Private mC1T As Float : Private mC1B As Float
	Private mC2L As Float : Private mC2R As Float
	Private mC2T As Float : Private mC2B As Float
	Private mC3L As Float : Private mC3R As Float
	Private mC3T As Float : Private mC3B As Float
	
	
	
	
	Private cvs As Canvas
	Private rFondo  As Rect
	Private rFondo2 As Rect
	Private rSky1   As Rect
	Private rSky2   As Rect
	Private rSky3   As Rect
	Private rTrack1 As Rect
	Private rTrack2 As Rect
	Private rTrack3 As Rect

	' — ESCLUSA PRE-BOSS SPRITES & RECTANGLES —
	Private imgEsclusaMarco       As Bitmap
	Private imgEsclusaPuerta      As Bitmap
	Private imgEsclusaLuzVerde    As Bitmap
	Private imgEsclusaLuzRoja     As Bitmap
	Private imgEsclusaLuzAmarilla As Bitmap
	Private rEsclusaFondo         As Rect
	Private rEsclusaPuertaA       As Rect
	Private rEsclusaPuertaB       As Rect
	Private rEsclusaMarcoA        As Rect
	Private rEsclusaMarcoB        As Rect
	Private rEsclusaLuzA          As Rect
	Private rEsclusaLuzB          As Rect
	Private rEsclusaAux           As Rect
	Private rEsclusaTecho         As Rect
	Private rEsclusaPared         As Rect
	Private rSrcLama0             As Rect
	Private rSrcLama1             As Rect
	Private rSrcLama2             As Rect
	Private rSrcLama3             As Rect

	' ── SPRITES ESTÁTICOS ──
	Private imgHighwaySky        As Bitmap
	Private imgHighwayTrack      As Bitmap

	' ── CAPAS MODULARES BIOMA VOLCÁNICO (NIVEL 1) ──
	Private imgVolcanSky         As Bitmap
	Private imgVolcanTrack       As Bitmap
	Private imgVolcanLava        As Bitmap
	Private imgVolcanPlat        As Bitmap
	Private rVolcanSky1          As Rect
	Private rVolcanSky2          As Rect
	Private rVolcanSky3          As Rect
	Private rVolcanTrack1        As Rect
	Private rVolcanTrack2        As Rect
	Private rVolcanTrack3        As Rect
	Private rVolcanLava1         As Rect
	Private rVolcanLava2         As Rect
	Private rVolcanLava3         As Rect

	' ── SPRITES ENEMIGOS VOLCÁNICOS (NIVEL 1) ──
	Private imgMagmaMiner        As Bitmap
	Private imgMagmaMinerIzq     As Bitmap
	Private imgLavaDropper       As Bitmap
	Private imgLavaDropperAtacando As Bitmap
	Private imgThermalTurret     As Bitmap
	Private imgThermalTurretIzq  As Bitmap
	Private imgFondo             As Bitmap
	Private imgFondoCiudad       As Bitmap
	Private imgFondoCrusher      As Bitmap
	Private imgFondoPhantom      As Bitmap
	Private imgFondoTitan        As Bitmap
	Private imgFondoSigma        As Bitmap
	Private imgGoliath           As Bitmap
	Private imgGoliathAtacando   As Bitmap
	Private imgBuitre            As Bitmap
	Private imgBuitreAtacando    As Bitmap
	Private imgSoldadoParado     As Bitmap
	Private imgSoldadoDisparando As Bitmap
	Private imgVoladorParado     As Bitmap
	Private imgVoladorDisparando As Bitmap
	Private imgSaltarinParado    As Bitmap
	Private imgSaltarinSaltando  As Bitmap

	' ── SPRITES ESTÁTICOS ENEMIGOS TUTORIAL (NIVEL 0) ──
	Private imgDronTutorial       As Bitmap
	Private imgDronTutorialIzq    As Bitmap
	Private imgTorretaTutorial    As Bitmap
	Private imgTorretaTutorialIzq As Bitmap
	Private imgRunnerTutorial     As Bitmap
	Private imgRunnerTutorialIzq  As Bitmap

	' ── SPRITES ESTÁTICOS JEFES (BOSSES) ──
	Private imgColossusParado    As Bitmap
	Private imgColossusParadoDer As Bitmap
	Private imgCrusherParado     As Bitmap
	Private imgPhantomParado As Bitmap
	Private imgTitanParado   As Bitmap
	Private imgSigmaParado   As Bitmap
	Private imgDinorexSheet      As Bitmap
	Private imgDinorexSheetFlipped As Bitmap
	Private rSrcDinorex          As Rect
	Private rDstDinorex          As Rect
	Private rVolcanCielo         As Rect
	Private rVolcanViga          As Rect
	Private rVolcanLava          As Rect
	Private rVolcanBala          As Rect
	' ── TOPOLOGÍA NIVEL 1 (FUNDICIÓN VOLCÁNICA) ──
	Private rTopologiaAux1       As Rect
	Private rTopologiaAux2       As Rect
	Private rTopologiaAux3       As Rect
	Private tickFondo            As Int = 0
	Private imgMapaMundo     As Bitmap
	Private imgTokenMegaMan  As Bitmap
	Private jugador          As ClaseJugador
	Private imgStageSelectBase As Bitmap
	Private btnMapaIniciarL  As Float = 0
	Private btnMapaIniciarR  As Float = 0
	Private btnMapaIniciarT  As Float = 0
	Private btnMapaIniciarB  As Float = 0

	' ── ANIMACIONES DEL JUGADOR ──
	Private animParado           As ClaseAnimacion
	Private animParadoDisparando As ClaseAnimacion
	Private animRun              As ClaseAnimacion
	Private animRunDisparando    As ClaseAnimacion
	Private animDash             As ClaseAnimacion
	Private animDashDisparando   As ClaseAnimacion
	Private animSalto            As ClaseAnimacion
	Private animSaltoDisparando  As ClaseAnimacion
	Private animEscalando        As ClaseAnimacion
	Private animEscalandoDisparando As ClaseAnimacion

	Private animVictoria            As ClaseAnimacion
	Private animAparicion           As ClaseAnimacion
	Private rDestJugador         As Rect
	Private rVicModal            As Rect

	' ── STAGE SELECT (3x3 MEGA MAN X) RECTs ──
	Private rStageGrid        As Rect
	Private rStageBox         As Rect
	Private rStagePortrait    As Rect
	Private rStageCleared     As Rect
	Private rStageMonitor     As Rect
	Private rStageBtn         As Rect
		' --- SCRAP HOG (ENEMIGO TERRESTRE NIVEL 1 - RUEDA MOTOCICLO) ---
	Private imgWheelHog          As Bitmap
	Private imgWheelHogFlipped   As Bitmap
	Private rWheelHogFrames(8)   As Rect
	Private rWheelHogFramesFlipped(8) As Rect
	Private rDstWheelHog         As Rect
	Public TIPO_WHEEL_HOG        As Int = 101
	' --- VOLCANO METEOR (ENEMIGO AEREO NIVEL 1 - MEGA MAN X4) ---
	Private imgMeteorSheet          As Bitmap
	Private imgMeteorSheetFlipped   As Bitmap
	Private rMeteorFrames(13)       As Rect
	Private rMeteorFramesFlipped(13) As Rect
	Private rDstMeteor              As Rect
	Public TIPO_METEOR              As Int = 13
	' --- LAVA GEYSER / VERTICAL METEOR (ENEMIGO VERTICAL NIVEL 1 - MEGA MAN X4) ---
	Private imgMeteorVertical    As Bitmap
	Private rGeyserCaida(9)      As Rect
	Private rGeyserSubida(9)     As Rect
	Private rDstGeyser           As Rect
	Public TIPO_LAVA_GEYSER      As Int = 14
	' --- EARTH COMMANDER (CENTINELA AEREO GIROSCOPICO NIVEL 1 - MEGA MAN X3) ---
	Private imgEarthCommander       As Bitmap
	Private rCommanderPatrulla(4)   As Rect
	Private rCommanderAtaque(3)     As Rect
	Private rCommanderFrags(4)      As Rect
	Private rDstCommander           As Rect
	Private rDstCommanderFrag       As Rect
	Public TIPO_EARTH_COMMANDER     As Int = 15
	' --- HEAD GUNNER CUSTOM RED (MECANOIDE ARTILLERIA NIVEL 1 - MEGA MAN X3) ---
	Private imgHeadGunnerRed          As Bitmap
	Private imgHeadGunnerRedFlipped   As Bitmap
	Private rHGCaminata(4)            As Rect
	Private rHGCaminataFlipped(4)     As Rect
	Private rHGDisparo(4)             As Rect
	Private rHGDisparoFlipped(4)      As Rect
	Private rHGCabeza(4)              As Rect
	Private rHGCabezaFlipped(4)       As Rect
	Private rSrcMisil                 As Rect
	Private rSrcMisilFlipped          As Rect
	Private rDstHeadGunner            As Rect
	Private rDstMisilEnemigo          As Rect
	Public TIPO_HEAD_GUNNER_RED       As Int = 16

	Private rStagePlate       As Rect
	Private rStageCorner      As Rect
	Public rCasillasStage(9)  As Rect

	Private estadoAnterior As String = ""

	' ── PARTÍCULAS ──
	Private particulas As ClaseParticulas
	Private explosionMuerteDisparada As Boolean = False

	' ── GIGA ATTACK FX ──
	Private flashGigaAlpha As Int   = 0
	Private flashGigaTimer As Int   = 0
	Private gigaCentroX    As Float = 0
	Private gigaCentroY    As Float = 0
	Private shieldTick     As Int   = 0

	' Constantes de tipo de enemigo
	Private TIPO_GOLIATH As Int = 1
	Private TIPO_BUITRE  As Int = 2
	Public TIPO_SOLDADO  As Int = 3   ' camina hacia X, dispara ocasionalmente
	Public TIPO_VOLADOR  As Int = 4   ' vuela y dispara hacia abajo
	Public TIPO_SALTARIN As Int = 5   ' salta sobre los proyectiles del jugador
	Public TIPO_TUTORIAL_DRON    As Int = 6   ' Dron centinela flotante básico
	Public TIPO_TUTORIAL_TORRETA As Int = 7   ' Torreta de defensa perimetral
	Public TIPO_TUTORIAL_RUNNER  As Int = 8   ' Patrullero mecanoide ágil
	Public TIPO_MAGMA_MINER      As Int = 9   ' Patrullero terrestre de fundición con soplete
	Public TIPO_LAVA_DROPPER     As Int = 10  ' Dropper de techo con bombas de magma
	Public TIPO_THERMAL_TURRET   As Int = 11  ' Torreta térmica de lava parabólica
	'--------------------'
	' Coordenadas de los botones del Game Over
	' (calculadas en DibujarGameOver, leídas desde ActJuego con getters)
	Private goReinL  As Float = 0
	Private goReinR  As Float = 0
	Private goReinT  As Float = 0
	Private goReinB  As Float = 0
	Private goSalirL As Float = 0
	Private goSalirR As Float = 0
	Private goSalirT As Float = 0
	Private goSalirB As Float = 0

	' Coordenadas del botón de Pausa (HUD)
	Private btnPausaL As Float = 0
	Private btnPausaR As Float = 0
	Private btnPausaT As Float = 0
	Private btnPausaB As Float = 0

	' Coordenadas de los botones del Modal de Pausa
	Private btnPausaReanudarL  As Float = 0
	Private btnPausaReanudarR  As Float = 0
	Private btnPausaReanudarT  As Float = 0
	Private btnPausaReanudarB  As Float = 0
	Private btnPausaReiniciarL As Float = 0
	Private btnPausaReiniciarR As Float = 0
	Private btnPausaReiniciarT As Float = 0
	Private btnPausaReiniciarB As Float = 0
	Private btnPausaSalirL     As Float = 0
	Private btnPausaSalirR     As Float = 0
	Private btnPausaSalirT     As Float = 0
	Private btnPausaSalirB     As Float = 0

	' Coordenadas del botón de Victoria
	Private btnVicContinuarL   As Float = 0
	Private btnVicContinuarR   As Float = 0
	Private btnVicContinuarT   As Float = 0
	Private btnVicContinuarB   As Float = 0

	' ── TEXTOS FLOTANTES DE COMBATE (DAMAGE POPUPS) ──
	Public textosFlotantes As List

	' ── SACUDIDA DE PANTALLA (SCREEN SHAKE) ──
	Private shakeTimer      As Int   = 0
	Private shakeIntensidad As Float = 0.0

	' ── DROPS DE ENERGÍA Y SALUD ──
	Public drops As List

	' ── BANNER EMERGENTE DE LOGROS ──
	Private bannerLogroTexto As String = ""
	Private bannerLogroTimer As Int    = 0

	' ── SPRITES PROYECTILES Y EFECTOS BASE (MEGA MAN X) ──
	' Nivel 0 (Lemon)
	Private imgProyLemon As Bitmap
	Private imgProyLemonIzq As Bitmap
	Private imgFxImpactoLemon(3) As Bitmap

	' Nivel 1 (Semi-carga verde)
	Private imgProyCarga1(5) As Bitmap
	Private imgProyCarga1Izq(5) As Bitmap
	Private imgFxImpactoCarga1(5) As Bitmap
	Private imgFxMuzzleCarga1(2) As Bitmap
	Private imgFxMuzzleCarga1Izq(2) As Bitmap

	' Nivel 2 (Carga completa azul)
	Private imgProyCarga2(3) As Bitmap
	Private imgProyCarga2Izq(3) As Bitmap
	Private imgFxImpactoCarga2(5) As Bitmap
	Private imgFxMuzzleCarga2(2) As Bitmap
	Private imgFxMuzzleCarga2Izq(2) As Bitmap

	' Nivel 3 (Nova Buster rosa)
	Private imgProyCarga3(6) As Bitmap
	Private imgProyCarga3Izq(6) As Bitmap
	Private imgFxImpactoCarga3(3) As Bitmap
	Private imgFxMuzzleCarga3(4) As Bitmap
	Private imgFxMuzzleCarga3Izq(4) As Bitmap

	' Suite completa Nova Buster (Rosa)
	Private imgProyNova0(2)    As Bitmap
	Private imgProyNova0Izq(2) As Bitmap
	Private imgProyNova1(2)    As Bitmap
	Private imgProyNova1Izq(2) As Bitmap

	' Gestor de impactos de proyectiles
	Public impactosProyectiles As List
	Private rectProyDest As Rect
	Private rectImpactoDest As Rect
	Private proyTickGlobal As Int = 0
End Sub

' ============================================================
Public Sub Initialize(panelJuego As Panel)
	cvs.Initialize(panelJuego)

	particulas.Initialize
	textosFlotantes.Initialize
	drops.Initialize
	impactosProyectiles.Initialize
	rectProyDest.Initialize(0, 0, 0, 0)
	rectImpactoDest.Initialize(0, 0, 0, 0)
	rEsclusaFondo.Initialize(0, 0, 0, 0)
	rEsclusaPuertaA.Initialize(0, 0, 0, 0)
	rEsclusaPuertaB.Initialize(0, 0, 0, 0)
	rEsclusaMarcoA.Initialize(0, 0, 0, 0)
	rEsclusaMarcoB.Initialize(0, 0, 0, 0)
	rEsclusaLuzA.Initialize(0, 0, 0, 0)
	rEsclusaLuzB.Initialize(0, 0, 0, 0)
	rEsclusaAux.Initialize(0, 0, 0, 0)
	rEsclusaTecho.Initialize(0, 0, 0, 0)
	rEsclusaPared.Initialize(0, 0, 0, 0)
	rTopologiaAux1.Initialize(0, 0, 0, 0)
	rTopologiaAux2.Initialize(0, 0, 0, 0)
	rTopologiaAux3.Initialize(0, 0, 0, 0)
	rDestJugador.Initialize(0, 0, 0, 0)
	rVicModal.Initialize(0, 0, 0, 0)
	rStageGrid.Initialize(0, 0, 0, 0)
	rStageBox.Initialize(0, 0, 0, 0)
	rStagePortrait.Initialize(0, 0, 0, 0)
	rStageCleared.Initialize(0, 0, 0, 0)
	rStageMonitor.Initialize(0, 0, 0, 0)
	rStageBtn.Initialize(0, 0, 0, 0)
	Dim iWh As Int
	For iWh = 0 To 7
		rWheelHogFrames(iWh).Initialize(iWh * 46, 0, (iWh + 1) * 46, 45)
		rWheelHogFramesFlipped(iWh).Initialize((7 - iWh) * 46, 0, (8 - iWh) * 46, 45)
	Next
	rDstWheelHog.Initialize(0, 0, 0, 0)
	Dim meteorData() As Int = Array As Int( _
		34,  40, 104, 105, _
		150, 44, 234, 110, _
		267, 36, 342, 110, _
		387, 44, 457, 109, _
		476, 28, 556, 107, _
		55,  141, 130, 215, _
		138, 137, 241, 213, _
		245, 150, 329, 215, _
		358, 135, 438, 214, _
		441, 133, 521, 212, _
		129, 252, 231, 328, _
		229, 269, 313, 334, _
		343, 270, 413, 334)
	Dim iMet As Int
	For iMet = 0 To 12
		Dim mL As Int = meteorData(iMet * 4)
		Dim mT As Int = meteorData(iMet * 4 + 1)
		Dim mR As Int = meteorData(iMet * 4 + 2)
		Dim mB As Int = meteorData(iMet * 4 + 3)
		rMeteorFrames(iMet).Initialize(mL, mT, mR, mB)
		rMeteorFramesFlipped(iMet).Initialize(563 - mR, mT, 563 - mL, mB)
	Next
	rDstMeteor.Initialize(0, 0, 0, 0)
	Dim gCaidaData() As Int = Array As Int( _
		6, 46, 84, 118, _
		87, 31, 165, 118, _
		168, 23, 244, 118, _
		246, 23, 318, 118, _
		320, 31, 392, 118, _
		396, 9, 464, 118, _
		466, 46, 540, 118, _
		544, 23, 616, 118, _
		619, 31, 695, 118)
	Dim gSubidaData() As Int = Array As Int( _
		6, 119, 84, 191, _
		87, 119, 165, 206, _
		168, 119, 244, 214, _
		246, 119, 318, 214, _
		320, 119, 392, 206, _
		396, 119, 464, 228, _
		466, 119, 540, 191, _
		544, 119, 616, 214, _
		619, 119, 695, 206)
	Dim iGey As Int
	For iGey = 0 To 8
		rGeyserCaida(iGey).Initialize(gCaidaData(iGey * 4), gCaidaData(iGey * 4 + 1), gCaidaData(iGey * 4 + 2), gCaidaData(iGey * 4 + 3))
		rGeyserSubida(iGey).Initialize(gSubidaData(iGey * 4), gSubidaData(iGey * 4 + 1), gSubidaData(iGey * 4 + 2), gSubidaData(iGey * 4 + 3))
	Next
	rDstGeyser.Initialize(0, 0, 0, 0)
	' Earth Commander Patrulla (4 frames Fila 1)
	rCommanderPatrulla(0).Initialize(169, 27, 191, 50)
	rCommanderPatrulla(1).Initialize(196, 27, 221, 50)
	rCommanderPatrulla(2).Initialize(224, 27, 246, 50)
	rCommanderPatrulla(3).Initialize(251, 27, 277, 50)

	' Earth Commander Ataque con llamaradas laterales (3 frames)
	rCommanderAtaque(0).Initialize(46, 27, 72, 50)
	rCommanderAtaque(1).Initialize(75, 27, 117, 50)
	rCommanderAtaque(2).Initialize(123, 27, 165, 50)

	' Earth Commander Restos metalicos parabolicos de destruccion (4 fragmentos Fila 6)
	rCommanderFrags(0).Initialize(122, 207, 135, 230)
	rCommanderFrags(1).Initialize(147, 207, 159, 230)
	rCommanderFrags(2).Initialize(167, 207, 178, 230)
	rCommanderFrags(3).Initialize(194, 207, 203, 230)

	rDstCommander.Initialize(0, 0, 0, 0)
	rDstCommanderFrag.Initialize(0, 0, 0, 0)
	' Head Gunner Custom Red (Caminata 4 frames 38x45)
	rHGCaminata(0).Initialize(17, 54, 55, 99)
	rHGCaminata(1).Initialize(57, 54, 95, 99)
	rHGCaminata(2).Initialize(97, 54, 135, 99)
	rHGCaminata(3).Initialize(137, 54, 175, 99)

	rHGCaminataFlipped(0).Initialize(155, 54, 193, 99)
	rHGCaminataFlipped(1).Initialize(115, 54, 153, 99)
	rHGCaminataFlipped(2).Initialize(75, 54, 113, 99)
	rHGCaminataFlipped(3).Initialize(35, 54, 73, 99)

	' Head Gunner Custom Red (Disparo 4 frames 38x45)
	rHGDisparo(0).Initialize(15, 107, 53, 152)
	rHGDisparo(1).Initialize(55, 107, 93, 152)
	rHGDisparo(2).Initialize(95, 107, 133, 152)
	rHGDisparo(3).Initialize(135, 107, 173, 152)

	rHGDisparoFlipped(0).Initialize(157, 107, 195, 152)
	rHGDisparoFlipped(1).Initialize(117, 107, 155, 152)
	rHGDisparoFlipped(2).Initialize(77, 107, 115, 152)
	rHGDisparoFlipped(3).Initialize(37, 107, 75, 152)

	' Head Gunner Drone Cabeza Voladora (4 frames 25x24)
	rHGCabeza(0).Initialize(30, 184, 55, 208)
	rHGCabeza(1).Initialize(70, 184, 95, 208)
	rHGCabeza(2).Initialize(110, 184, 135, 208)
	rHGCabeza(3).Initialize(150, 184, 175, 208)

	rHGCabezaFlipped(0).Initialize(155, 184, 180, 208)
	rHGCabezaFlipped(1).Initialize(115, 184, 140, 208)
	rHGCabezaFlipped(2).Initialize(75, 184, 100, 208)
	rHGCabezaFlipped(3).Initialize(35, 184, 60, 208)

	' Misil termico (21x5)
	rSrcMisil.Initialize(54, 168, 75, 173)
	rSrcMisilFlipped.Initialize(135, 168, 156, 173)

	rDstHeadGunner.Initialize(0, 0, 0, 0)
	rDstMisilEnemigo.Initialize(0, 0, 0, 0)
	rStagePlate.Initialize(0, 0, 0, 0)
	rStageCorner.Initialize(0, 0, 0, 0)
	rSrcDinorex.Initialize(0, 0, 0, 0)
	rDstDinorex.Initialize(0, 0, 0, 0)
	rVolcanCielo.Initialize(0, 0, 0, 0)
	rVolcanViga.Initialize(0, 0, 0, 0)
	rVolcanLava.Initialize(0, 0, 0, 0)
	rVolcanBala.Initialize(0, 0, 0, 0)
	Dim iStgInit As Int
	For iStgInit = 0 To 8
		rCasillasStage(iStgInit).Initialize(0, 0, 0, 0)
	Next
	rSrcLama0.Initialize(0, 0, 254, 256)
	rSrcLama1.Initialize(0, 256, 254, 512)
	rSrcLama2.Initialize(0, 512, 254, 768)
	rSrcLama3.Initialize(0, 768, 254, 1024)
	CargarSpritesBaseProyectiles

	CargarSpritesEstaticos
	InicializarAnimacionesJugador

	Log("ClaseRenderizado: inicializado con damage popups y drops")
End Sub

Public Sub SetJugador(j As ClaseJugador)
	jugador = j
End Sub

' ============================================================
Private Sub CargarSpritesEstaticos

	Try
		imgEsclusaMarco = LoadBitmap(File.DirAssets, "esclusa_marco.png")
	Catch
		Log("AVISO: esclusa_marco.png no encontrado")
	End Try

	Try
		imgEsclusaPuerta = LoadBitmap(File.DirAssets, "esclusa_puerta.png")
	Catch
		Try
			imgEsclusaPuerta = LoadBitmap(File.DirAssets, "puerta_hoja.png")
		Catch
			Log("AVISO: esclusa_puerta.png no encontrado")
		End Try
	End Try

	Try
		imgEsclusaLuzVerde = LoadBitmap(File.DirAssets, "esclusa_luz_verde.png")
	Catch
		Log("AVISO: esclusa_luz_verde.png no encontrado")
	End Try

	Try
		imgEsclusaLuzRoja = LoadBitmap(File.DirAssets, "esclusa_luz_roja.png")
	Catch
		Log("AVISO: esclusa_luz_roja.png no encontrado")
	End Try

	Try
		imgEsclusaLuzAmarilla = LoadBitmap(File.DirAssets, "esclusa_luz_amarilla.png")
	Catch
		Log("AVISO: esclusa_luz_amarilla.png no encontrado")
	End Try

	Try
		imgHighwaySky = LoadBitmap(File.DirAssets, "highway_sky.png")
	Catch
		Log("AVISO: highway_sky.png no encontrado")
	End Try

	Try
		imgHighwayTrack = LoadBitmap(File.DirAssets, "highway_track.png")
	Catch
		Log("AVISO: highway_track.png no encontrado")
	End Try

	' ── INICIALIZAR RECTS BIOMA VOLCÁNICO ──
	rVolcanSky1.Initialize(0, 0, 0, 0)
	rVolcanSky2.Initialize(0, 0, 0, 0)
	rVolcanSky3.Initialize(0, 0, 0, 0)
	rVolcanTrack1.Initialize(0, 0, 0, 0)
	rVolcanTrack2.Initialize(0, 0, 0, 0)
	rVolcanTrack3.Initialize(0, 0, 0, 0)
	rVolcanLava1.Initialize(0, 0, 0, 0)
	rVolcanLava2.Initialize(0, 0, 0, 0)
	rVolcanLava3.Initialize(0, 0, 0, 0)

	' ── CAPAS MODULARES NIVEL 1 (FUNDICIÓN VOLCÁNICA - SOPORTE PNG, JFIF, JPG) ──
	Try
		imgVolcanSky = LoadBitmap(File.DirAssets, "volcan_sky.png")
	Catch
		Try
			imgVolcanSky = LoadBitmap(File.DirAssets, "volcan_sky.jfif")
		Catch
			Try
				imgVolcanSky = LoadBitmap(File.DirAssets, "volcan_sky.jpg")
			Catch
			End Try
		End Try
	End Try

	Try
		imgVolcanTrack = LoadBitmap(File.DirAssets, "volcan_track.png")
	Catch
		Try
			imgVolcanTrack = LoadBitmap(File.DirAssets, "volcan_track.jfif")
		Catch
			Try
				imgVolcanTrack = LoadBitmap(File.DirAssets, "volcan_track.jpg")
			Catch
			End Try
		End Try
	End Try

	Try
		imgVolcanLava = LoadBitmap(File.DirAssets, "volcan_lava.png")
	Catch
		Try
			imgVolcanLava = LoadBitmap(File.DirAssets, "volcan_lava.jfif")
		Catch
			Try
				imgVolcanLava = LoadBitmap(File.DirAssets, "volcan_lava.jpg")
			Catch
			End Try
		End Try
	End Try

	Try
		imgVolcanPlat = LoadBitmap(File.DirAssets, "volcan_plat.png")
	Catch
		Try
			imgVolcanPlat = LoadBitmap(File.DirAssets, "volcan_plat.jfif")
		Catch
			Try
				imgVolcanPlat = LoadBitmap(File.DirAssets, "volcan_plat.jpg")
			Catch
			End Try
		End Try
	End Try

	' ── ENEMIGOS NIVEL 1 (FUNDICIÓN VOLCÁNICA) ──
	Try
		imgMagmaMiner = LoadBitmap(File.DirAssets, "magma_miner.png")
		imgMagmaMinerIzq = LoadBitmap(File.DirAssets, "magma_miner_izq.png")
	Catch
		' Fallback procedural activo
	End Try
	Try
		imgLavaDropper = LoadBitmap(File.DirAssets, "lava_dropper.png")
		imgLavaDropperAtacando = LoadBitmap(File.DirAssets, "lava_dropper_atacando.png")
	Catch
		' Fallback procedural activo
	End Try
	Try
		imgThermalTurret = LoadBitmap(File.DirAssets, "thermal_turret.png")
		imgThermalTurretIzq = LoadBitmap(File.DirAssets, "thermal_turret_izq.png")
	Catch
		' Fallback procedural activo
	End Try

	Try
		imgFondo = LoadBitmap(File.DirAssets, "fondo.png")
		imgFondoCiudad = imgFondo
	Catch
		Log("AVISO: fondo.png no encontrado")
	End Try

	Try
		imgFondoCrusher = LoadBitmap(File.DirAssets, "fondo_crusher.jfif")
	Catch
		Log("AVISO: fondo_crusher.jfif no encontrado")
	End Try

	Try
		imgFondoPhantom = LoadBitmap(File.DirAssets, "fondo_phantom.jfif")
	Catch
		Log("AVISO: fondo_phantom.jfif no encontrado")
	End Try

	Try
		imgFondoTitan = LoadBitmap(File.DirAssets, "fondo_titan.jfif")
	Catch
		Log("AVISO: fondo_titan.jfif no encontrado")
	End Try

	Try
		imgFondoSigma = LoadBitmap(File.DirAssets, "fondo_sigma.jfif")
	Catch
		Log("AVISO: fondo_sigma.jfif no encontrado")
	End Try

	Try
		imgGoliath = LoadBitmap(File.DirAssets, "goliath_idle.png")
	Catch
		Log("AVISO: goliath.png no encontrado")
	End Try

	Try
		imgGoliathAtacando = LoadBitmap(File.DirAssets, "goliath_atacando.png")
	Catch
		Log("AVISO: goliath_atacando.png no encontrado — usará sprite normal")
	End Try

	Try
		imgBuitre = LoadBitmap(File.DirAssets, "buitre_idle.png")
	Catch
		Log("AVISO: buitre.png no encontrado")
	End Try

	Try
		imgBuitreAtacando = LoadBitmap(File.DirAssets, "buitre_atacando.png")
	Catch
		Log("AVISO: buitre_atacando.png no encontrado — usará sprite normal")
	End Try

	' --- SOLDADO ---
	Try
		imgSoldadoParado = LoadBitmap(File.DirAssets, "soldado_parado.png")
	Catch
		Log("AVISO: soldado_parado.png no encontrado")
	End Try
	Try
		imgSoldadoDisparando = LoadBitmap(File.DirAssets, "soldado_disparando.png")
	Catch
		Log("AVISO: soldado_disparando.png no encontrado")
	End Try

	' --- VOLADOR ---
	Try
		imgVoladorParado = LoadBitmap(File.DirAssets, "volador_parado.png")
	Catch
		Log("AVISO: volador_parado.png no encontrado")
	End Try
	Try
		imgVoladorDisparando = LoadBitmap(File.DirAssets, "volador_disparando.png")
	Catch
		Log("AVISO: volador_disparando.png no encontrado")
	End Try

	' --- SALTARÍN ---
	Try
		imgSaltarinParado = LoadBitmap(File.DirAssets, "saltarin_parado.png")
	Catch
		Log("AVISO: saltarin_parado.png no encontrado")
	End Try
	Try
		imgSaltarinSaltando = LoadBitmap(File.DirAssets, "saltarin_saltando.png")
	Catch
		Log("AVISO: saltarin_saltando.png no encontrado")
	End Try

	' --- JEFES (BOSSES) ---
	Try
		imgColossusParado = LoadBitmap(File.DirAssets, "colossus_boss.png")
		imgColossusParadoDer = LoadBitmap(File.DirAssets, "colossus_boss_der.png")
	Catch
		Log("AVISO: colossus_boss.png no encontrado")
	End Try
	Try
		imgCrusherParado = LoadBitmap(File.DirAssets, "crusher_parado.png")
	Catch
		Log("AVISO: crusher_parado.png no encontrado")
	End Try
	' --- SCRAP HOG (WHEEL HOG) ---
	Try
		If File.Exists(File.DirAssets, "spr_wheelhog.png") Then
			imgWheelHog = LoadBitmap(File.DirAssets, "spr_wheelhog.png")
			If imgWheelHog.IsInitialized Then
				Dim matWh As JavaObject
				matWh.InitializeNewInstance("android.graphics.Matrix", Null)
				Dim sxWh As Float = -1.0 : Dim syWh As Float = 1.0
				Dim dxWh As Float = imgWheelHog.Width : Dim dyWh As Float = 0.0
				matWh.RunMethod("setScale", Array As Object(sxWh, syWh))
				matWh.RunMethod("postTranslate", Array As Object(dxWh, dyWh))
				Dim fabWh As JavaObject
				fabWh.InitializeStatic("android.graphics.Bitmap")
				Dim x0Wh As Int = 0 : Dim y0Wh As Int = 0
				Dim wWh  As Int = imgWheelHog.Width : Dim hWh As Int = imgWheelHog.Height
				Dim fltWh As Boolean = False
				imgWheelHogFlipped = fabWh.RunMethod("createBitmap", _
					Array As Object(imgWheelHog, x0Wh, y0Wh, wWh, hWh, matWh, fltWh))
			End If
		End If
	Catch
		Log("AVISO: spr_wheelhog.png no encontrado")
	End Try

	' --- VOLCANO METEOR ---
	Try
		If File.Exists(File.DirAssets, "spr_meteor.png") Then
			imgMeteorSheet = LoadBitmap(File.DirAssets, "spr_meteor.png")
			If imgMeteorSheet.IsInitialized Then
				Dim matMet As JavaObject
				matMet.InitializeNewInstance("android.graphics.Matrix", Null)
				Dim sxMet As Float = -1.0 : Dim syMet As Float = 1.0
				Dim dxMet As Float = imgMeteorSheet.Width : Dim dyMet As Float = 0.0
				matMet.RunMethod("setScale", Array As Object(sxMet, syMet))
				matMet.RunMethod("postTranslate", Array As Object(dxMet, dyMet))
				Dim fabMet As JavaObject
				fabMet.InitializeStatic("android.graphics.Bitmap")
				Dim x0Met As Int = 0 : Dim y0Met As Int = 0
				Dim wMet  As Int = imgMeteorSheet.Width : Dim hMet As Int = imgMeteorSheet.Height
				Dim fltMet As Boolean = False
				imgMeteorSheetFlipped = fabMet.RunMethod("createBitmap", _
					Array As Object(imgMeteorSheet, x0Met, y0Met, wMet, hMet, matMet, fltMet))
			End If
		End If
	Catch
		Log("AVISO: spr_meteor.png no encontrado o error en flip")
	End Try

	' --- LAVA GEYSER / VERTICAL METEOR ---
	Try
		If File.Exists(File.DirAssets, "spr_meteor_vertical.png") Then
			imgMeteorVertical = LoadBitmap(File.DirAssets, "spr_meteor_vertical.png")
		End If
	Catch
		Log("AVISO: spr_meteor_vertical.png no encontrado")
	End Try

	' --- EARTH COMMANDER ---
	Try
		If File.Exists(File.DirAssets, "spr_earthcommander.png") Then
			imgEarthCommander = LoadBitmap(File.DirAssets, "spr_earthcommander.png")
		End If
	Catch
		Log("AVISO: spr_earthcommander.png no encontrado")
	End Try

	' --- HEAD GUNNER CUSTOM RED ---
	Try
		If File.Exists(File.DirAssets, "spr_headgunner_red.png") Then
			imgHeadGunnerRed = LoadBitmap(File.DirAssets, "spr_headgunner_red.png")
			If imgHeadGunnerRed.IsInitialized Then
				Dim matHG As JavaObject
				matHG.InitializeNewInstance("android.graphics.Matrix", Null)
				Dim sxHG As Float = -1.0 : Dim syHG As Float = 1.0
				matHG.RunMethod("setScale", Array As Object(sxHG, syHG))
				Dim dxHG As Float = imgHeadGunnerRed.Width : Dim dyHG As Float = 0.0
				matHG.RunMethod("postTranslate", Array As Object(dxHG, dyHG))
				Dim fabHG As JavaObject
				fabHG.InitializeStatic("android.graphics.Bitmap")
				Dim x0HG As Int = 0 : Dim y0HG As Int = 0
				Dim wHG  As Int = imgHeadGunnerRed.Width : Dim hHG As Int = imgHeadGunnerRed.Height
				Dim fltHG As Boolean = False
				imgHeadGunnerRedFlipped = fabHG.RunMethod("createBitmap", _
					Array As Object(imgHeadGunnerRed, x0HG, y0HG, wHG, hHG, matHG, fltHG))
			End If
		End If
	Catch
		Log("AVISO: spr_headgunner_red.png no encontrado o error en flip")
	End Try

	' --- BURN DINOREX (BOSS FUEGO NIVEL 1) ---
	Try
		If File.Exists(File.DirAssets, "spr_dinorex.png") Then
			imgDinorexSheet = LoadBitmap(File.DirAssets, "spr_dinorex.png")
			PreCalcularDinorexFlip
		End If
	Catch
		Log("AVISO: spr_dinorex.png no cargado: " & LastException.Message)
	End Try
	Try
		imgPhantomParado = LoadBitmap(File.DirAssets, "phantom_parado.png")
	Catch
		Log("AVISO: phantom_parado.png no encontrado")
	End Try
	Try
		imgTitanParado = LoadBitmap(File.DirAssets, "titan_parado.png")
	Catch
		Log("AVISO: titan_parado.png no encontrado")
	End Try
	Try
		imgSigmaParado = LoadBitmap(File.DirAssets, "sigma_parado.png")
	Catch
	End Try
	' --- MAPA MUNDO ---
	Try
		imgMapaMundo = LoadBitmap(File.DirAssets, "mapa_mundo.jfif")
	Catch
		Try
			imgMapaMundo = LoadBitmap(File.DirAssets, "mapa_mundo.png")
		Catch
			Try
				imgMapaMundo = LoadBitmap(File.DirAssets, "mapa_mundo.jpg")
			Catch
				Log("AVISO: mapa_mundo no encontrado")
			End Try
		End Try
	End Try

	' --- STAGE SELECT BASE (MEGA MAN X) ---
	Try
		If File.Exists(File.DirAssets, "stage_select_base.png") Then
			imgStageSelectBase = LoadBitmap(File.DirAssets, "stage_select_base.png")
		Else If File.Exists(File.DirAssets, "stage_select_base.jpg") Then
			imgStageSelectBase = LoadBitmap(File.DirAssets, "stage_select_base.jpg")
		End If
	Catch
		Log("AVISO: stage_select_base no encontrado — usando fallback")
	End Try

	' --- ENEMIGOS TUTORIAL (NIVEL 0) ---
	Try
		imgDronTutorial = LoadBitmap(File.DirAssets, "dron_tutorial.png")
		imgDronTutorialIzq = LoadBitmap(File.DirAssets, "dron_tutorial_izq.png")
	Catch
		Log("AVISO: dron_tutorial.png no encontrado")
	End Try
	Try
		imgTorretaTutorial = LoadBitmap(File.DirAssets, "torreta_tutorial.png")
		imgTorretaTutorialIzq = LoadBitmap(File.DirAssets, "torreta_tutorial_izq.png")
	Catch
		Log("AVISO: torreta_tutorial.png no encontrado")
	End Try
	Try
		imgRunnerTutorial = LoadBitmap(File.DirAssets, "runner_tutorial.png")
		imgRunnerTutorialIzq = LoadBitmap(File.DirAssets, "runner_tutorial_izq.png")
	Catch
		Try
			imgRunnerTutorial = LoadBitmap(File.DirAssets, "runner_turorial.png")
			imgRunnerTutorialIzq = imgRunnerTutorial
		Catch
			Log("AVISO: runner_tutorial.png no encontrado")
		End Try
	End Try

	' --- TOKEN OVERWORLD MEGA MAN (INDEPENDIENTE) ---
	Try
		imgTokenMegaMan = LoadBitmap(File.DirAssets, "mapa_token_megaman.png")
	Catch
		Try
			imgTokenMegaMan = LoadBitmap(File.DirAssets, "mapa_tocken_megaman.png")
		Catch
			Try
				imgTokenMegaMan = LoadBitmap(File.DirAssets, "mapa_token_x.png")
			Catch
				Log("AVISO: mapa_token_megaman no encontrado en assets")
			End Try
		End Try
	End Try

End Sub

Private Sub PreCalcularDinorexFlip
	Try
		If imgDinorexSheet = Null Then Return
		If imgDinorexSheet.IsInitialized = False Then Return
		Dim mat As JavaObject
		mat.InitializeNewInstance("android.graphics.Matrix", Null)
		Dim sx As Float = -1.0
		Dim sy As Float = 1.0
		Dim dx As Float = imgDinorexSheet.Width
		Dim dy As Float = 0.0
		mat.RunMethod("setScale", Array As Object(sx, sy))
		mat.RunMethod("postTranslate", Array As Object(dx, dy))
		Dim fabrica As JavaObject
		fabrica.InitializeStatic("android.graphics.Bitmap")
		imgDinorexSheetFlipped = fabrica.RunMethod("createBitmap", _
            Array As Object(imgDinorexSheet, 0, 0, imgDinorexSheet.Width, imgDinorexSheet.Height, mat, False))
		Log("Flip Dinorex precalculado con EXITO")
	Catch
		Log("AVISO en PreCalcularDinorexFlip: " & LastException.Message)
		imgDinorexSheetFlipped = Null
	End Try
End Sub

Private Sub CargarSpritesBaseProyectiles
	Dim i As Int
	Try
		imgProyLemon = LoadBitmap(File.DirAssets, "spr_proy_lemon.png")
		imgProyLemonIzq = LoadBitmap(File.DirAssets, "spr_proy_lemon_izq.png")
		For i = 0 To 2
			imgFxImpactoLemon(i) = LoadBitmap(File.DirAssets, "spr_fx_impacto_lemon_" & (i + 1) & ".png")
		Next
	Catch
		Log("AVISO: Sprites lemon no cargados: " & LastException.Message)
	End Try

	Try
		For i = 0 To 1
			imgFxMuzzleCarga1(i) = LoadBitmap(File.DirAssets, "spr_fx_muzzle_carga1_" & (i + 1) & ".png")
			imgFxMuzzleCarga1Izq(i) = LoadBitmap(File.DirAssets, "spr_fx_muzzle_carga1_" & (i + 1) & "_izq.png")
		Next
		For i = 0 To 4
			imgProyCarga1(i) = LoadBitmap(File.DirAssets, "spr_proy_carga1_" & (i + 1) & ".png")
			imgProyCarga1Izq(i) = LoadBitmap(File.DirAssets, "spr_proy_carga1_" & (i + 1) & "_izq.png")
			imgFxImpactoCarga1(i) = LoadBitmap(File.DirAssets, "spr_fx_impacto_carga1_" & (i + 1) & ".png")
		Next
	Catch
		Log("AVISO: Sprites carga1 no cargados: " & LastException.Message)
	End Try

	Try
		For i = 0 To 1
			imgFxMuzzleCarga2(i) = LoadBitmap(File.DirAssets, "spr_fx_muzzle_carga2_" & (i + 1) & ".png")
			imgFxMuzzleCarga2Izq(i) = LoadBitmap(File.DirAssets, "spr_fx_muzzle_carga2_" & (i + 1) & "_izq.png")
		Next
		For i = 0 To 2
			imgProyCarga2(i) = LoadBitmap(File.DirAssets, "spr_proy_carga2_" & (i + 1) & ".png")
			imgProyCarga2Izq(i) = LoadBitmap(File.DirAssets, "spr_proy_carga2_" & (i + 1) & "_izq.png")
		Next
		For i = 0 To 4
			imgFxImpactoCarga2(i) = LoadBitmap(File.DirAssets, "spr_fx_impacto_carga2_" & (i + 1) & ".png")
		Next
	Catch
		Log("AVISO: Sprites carga2 no cargados: " & LastException.Message)
	End Try

	Try
		For i = 0 To 3
			imgFxMuzzleCarga3(i) = LoadBitmap(File.DirAssets, "spr_fx_muzzle_carga3_" & (i + 1) & ".png")
			imgFxMuzzleCarga3Izq(i) = LoadBitmap(File.DirAssets, "spr_fx_muzzle_carga3_" & (i + 1) & "_izq.png")
		Next
		For i = 0 To 5
			imgProyCarga3(i) = LoadBitmap(File.DirAssets, "spr_proy_carga3_" & (i + 1) & ".png")
			imgProyCarga3Izq(i) = LoadBitmap(File.DirAssets, "spr_proy_carga3_" & (i + 1) & "_izq.png")
		Next
		For i = 0 To 2
			imgFxImpactoCarga3(i) = LoadBitmap(File.DirAssets, "spr_fx_impacto_carga3_" & (i + 1) & ".png")
		Next
	Catch
		Log("AVISO: Sprites carga3 no cargados: " & LastException.Message)
	End Try

	Try
		For i = 0 To 1
			imgProyNova0(i) = LoadBitmap(File.DirAssets, "spr_proy_nova_0_" & (i + 1) & ".png")
			imgProyNova0Izq(i) = LoadBitmap(File.DirAssets, "spr_proy_nova_0_" & (i + 1) & "_izq.png")
			imgProyNova1(i) = LoadBitmap(File.DirAssets, "spr_proy_nova_1_" & (i + 1) & ".png")
			imgProyNova1Izq(i) = LoadBitmap(File.DirAssets, "spr_proy_nova_1_" & (i + 1) & "_izq.png")
		Next
	Catch
		Log("AVISO: Sprites nova 0 y 1 no cargados: " & LastException.Message)
	End Try
End Sub

Public Sub RegistrarImpactoProyectil(x As Float, y As Float, nivel As Int)
	If Starter.superBuster Then nivel = 3
	If impactosProyectiles.IsInitialized == False Then impactosProyectiles.Initialize
	If impactosProyectiles.Size >= 25 Then Return
	Dim imp As Map : imp.Initialize
	imp.Put("x", x)
	imp.Put("y", y)
	imp.Put("nivel", nivel)
	imp.Put("timer", 0)
	impactosProyectiles.Add(imp)
End Sub

Public Sub DibujarImpactosProyectiles(camX As Float)
	If impactosProyectiles.IsInitialized == False Then Return
	If impactosProyectiles.Size == 0 Then Return

	For i = impactosProyectiles.Size - 1 To 0 Step -1
		Dim imp As Map = impactosProyectiles.Get(i)
		Dim ix As Float = imp.Get("x") - camX
		Dim iy As Float = imp.Get("y")
		Dim nivel As Int = imp.Get("nivel")
		Dim t As Int = imp.Get("timer")
		t = t + 1
		imp.Put("timer", t)

		Dim bmpImp As Bitmap
		Dim tieneBmpImp As Boolean = False
		Dim ticksFrame As Int = 3

		Select Case nivel
			Case 0
				Dim f0 As Int = t / ticksFrame
				If f0 < 3 Then
					bmpImp = imgFxImpactoLemon(f0)
				tieneBmpImp = bmpImp.IsInitialized
				Else
					impactosProyectiles.RemoveAt(i)
					Continue
				End If
			Case 1
				Dim f1 As Int = t / ticksFrame
				If f1 < 5 Then
					bmpImp = imgFxImpactoCarga1(f1)
				tieneBmpImp = bmpImp.IsInitialized
				Else
					impactosProyectiles.RemoveAt(i)
					Continue
				End If
			Case 2
				Dim f2 As Int = t / ticksFrame
				If f2 < 5 Then
					bmpImp = imgFxImpactoCarga2(f2)
				tieneBmpImp = bmpImp.IsInitialized
				Else
					impactosProyectiles.RemoveAt(i)
					Continue
				End If
			Case 3
				Dim f3 As Int = t / ticksFrame
				If f3 < 3 Then
					bmpImp = imgFxImpactoCarga3(f3)
				tieneBmpImp = bmpImp.IsInitialized
				Else
					impactosProyectiles.RemoveAt(i)
					Continue
				End If
			Case Else
				Dim fDef As Int = t / ticksFrame
				If fDef < 3 Then
					bmpImp = imgFxImpactoLemon(fDef)
				tieneBmpImp = bmpImp.IsInitialized
				Else
					impactosProyectiles.RemoveAt(i)
					Continue
				End If
		End Select

		If tieneBmpImp Then
			Dim wImp As Float = bmpImp.Width * 5.0
			Dim hImp As Float = bmpImp.Height * 5.0
			rectImpactoDest.Left = ix - wImp / 2
			rectImpactoDest.Top = iy - hImp / 2
			rectImpactoDest.Right = ix + wImp / 2
			rectImpactoDest.Bottom = iy + hImp / 2
			cvs.DrawBitmap(bmpImp, Null, rectImpactoDest)
		End If
	Next
End Sub


' ============================================================
' Medidas conocidas (confirmadas anteriormente):
'   megaman_parado.png             →  35x38  | 1 frame
'   megaman_parado_disparando.png  →  35x38  | 1 frame
'   megaman_run.png                → 368x42  | 11 frames → 33px c/u
'   megaman_dash.png               → 166x42  |  4 frames → 41px c/u
'   megaman_salto.png              → 195x50  |  7 frames → 27px c/u
'
' Medidas a VERIFICAR (no me las has dado todavía):
'   megaman_run_disparando.png     → AJUSTA frameAncho/frameAlto/numFrames
'   megaman_salto_disparando.png   → AJUSTA frameAncho/frameAlto/numFrames
'   goliath_atacando.png / buitre_atacando.png → son 1 sola imagen, no necesitan medidas
'
' Cómo medir: abre el PNG en cualquier visor de imágenes, mira el
' tamaño total en píxeles, y divide el ancho entre la cantidad de
' frames que veas dibujados en fila. Cambia los valores marcados
' con "AJUSTAR" más abajo según lo que mida tu archivo real.
' ============================================================
Private Sub InicializarAnimacionesJugador

	' ── 1. PARADO (2 frames: ojos abiertos + parpadeo) ──
	Dim sheetParado As Bitmap
	Try
		sheetParado = LoadBitmap(File.DirAssets, "megaman_parado.png")
		animParado.Initialize(sheetParado, 34, 40, 2, 28)
	Catch
		Log("ERROR: megaman_parado.png no encontrado")
	End Try

	' ── 2. PARADO DISPARANDO (1 frame: buster extendido al frente) ──
	Dim sheetDisp As Bitmap
	Try
		sheetDisp = LoadBitmap(File.DirAssets, "megaman_parado_disparando.png")
		animParadoDisparando.Initialize(sheetDisp, 34, 40, 1, 1)
	Catch
		If sheetParado.IsInitialized Then animParadoDisparando.Initialize(sheetParado, 34, 40, 1, 1)
	End Try

	' ── 3. CORRIENDO (11 frames continuos) ──
	Dim sheetRun As Bitmap
	Try
		sheetRun = LoadBitmap(File.DirAssets, "megaman_run.png")
		animRun.Initialize(sheetRun, 38, 40, 11, 4)
	Catch
		Log("ERROR: megaman_run.png no encontrado")
	End Try

	' ── 4. CORRIENDO + DISPARANDO (11 frames continuos con buster extendido) ──
	Dim sheetRunDisp As Bitmap
	Try
		sheetRunDisp = LoadBitmap(File.DirAssets, "megaman_run_disparando.png")
		animRunDisparando.Initialize(sheetRunDisp, 44, 40, 11, 4)
	Catch
		If sheetRun.IsInitialized Then animRunDisparando.Initialize(sheetRun, 38, 40, 11, 4)
	End Try

	' ── 5. DASH NORMAL (2 frames de deslizamiento rasante) ──
	Dim sheetDash As Bitmap
	Try
		sheetDash = LoadBitmap(File.DirAssets, "megaman_dash.png")
		animDash.Initialize(sheetDash, 44, 40, 2, 6)
	Catch
		Log("ERROR: megaman_dash.png no encontrado")
	End Try

	' ── 6. DASH + DISPARANDO (1 frame con cañón disparando a ras de suelo) ──
	Dim sheetDashDisp As Bitmap
	Try
		sheetDashDisp = LoadBitmap(File.DirAssets, "megaman_dash_disparando.png")
		animDashDisparando.Initialize(sheetDashDisp, 52, 40, 1, 1)
	Catch
		If sheetDash.IsInitialized Then animDashDisparando.Initialize(sheetDash, 44, 40, 2, 6)
	End Try

	' ── 7. SALTO (6 frames: impulso, ascenso, cénit, descenso y aterrizaje) ──
	Dim sheetSalto As Bitmap
	Try
		sheetSalto = LoadBitmap(File.DirAssets, "megaman_salto.png")
		animSalto.Initialize(sheetSalto, 32, 48, 6, 6)
	Catch
		Log("ERROR: megaman_salto.png no encontrado")
	End Try

	' ── 8. SALTO + DISPARANDO (6 frames: vuelo completo con buster frontal) ──
	Dim sheetSaltoDisp As Bitmap
	Try
		sheetSaltoDisp = LoadBitmap(File.DirAssets, "megaman_saltando_disparando.png")
		animSaltoDisparando.Initialize(sheetSaltoDisp, 38, 48, 6, 6)
	Catch
		If sheetSalto.IsInitialized Then animSaltoDisparando.Initialize(sheetSalto, 32, 48, 6, 6)
	End Try

	' ── 9. ESCALANDO EN PARED (Wall Slide) ──
	Dim sheetEscalando As Bitmap
	Try
		sheetEscalando = LoadBitmap(File.DirAssets, "megaman_escalando.png")
		animEscalando.Initialize(sheetEscalando, 34, 48, 3, 6)
	Catch
		If sheetSalto.IsInitialized Then
			animEscalando.Initialize(sheetSalto, 32, 48, 6, 6)
		Else If sheetParado.IsInitialized Then
			animEscalando.Initialize(sheetParado, 34, 40, 2, 28)
		End If
	End Try

	' ── 10. ESCALANDO EN PARED + DISPARANDO (2 frames) ──
	Dim sheetEscalandoDisp As Bitmap
	Try
		sheetEscalandoDisp = LoadBitmap(File.DirAssets, "megaman_escalando_disparando.png")
		animEscalandoDisparando.Initialize(sheetEscalandoDisp, 36, 48, 2, 6)
	Catch
		If sheetEscalando.IsInitialized Then
			animEscalandoDisparando.Initialize(sheetEscalando, 34, 48, 3, 6)
		Else If sheetSaltoDisp.IsInitialized Then
			animEscalandoDisparando.Initialize(sheetSaltoDisp, 38, 48, 6, 6)
		End If
	End Try
	' ── 11. VICTORIA TRAS DERROTAR AL BOSS (5 frames de triunfo con destello de energía) ──
	Dim sheetVictoria As Bitmap
	Try
		sheetVictoria = LoadBitmap(File.DirAssets, "megaman_victoria.png")
		animVictoria.Initialize(sheetVictoria, 38, 48, 5, 8)
	Catch
		If sheetParado.IsInitialized Then
			animVictoria.Initialize(sheetParado, 34, 40, 2, 28)
		Else If sheetSalto.IsInitialized Then
			animVictoria.Initialize(sheetSalto, 32, 48, 6, 6)
		End If
	End Try

	' ── 12. APARICIÓN / TELETRANSPORTE AL NIVEL (10 frames) ──
	Dim sheetAparicion As Bitmap
	Try
		sheetAparicion = LoadBitmap(File.DirAssets, "megaman_aparicion.png")
		animAparicion.Initialize(sheetAparicion, 34, 48, 10, 12)
		animAparicion.SetLoop(False)
	Catch
		Log("AVISO: megaman_aparicion.png no encontrado o error de carga")
		If sheetParado.IsInitialized Then
			animAparicion.Initialize(sheetParado, 34, 40, 2, 28)
		Else If sheetSalto.IsInitialized Then
			animAparicion.Initialize(sheetSalto, 32, 48, 6, 6)
		Else
			Dim bmpDummyAp As Bitmap
			bmpDummyAp.InitializeMutable(34, 48)
			animAparicion.Initialize(bmpDummyAp, 34, 48, 1, 10)
		End If
	End Try
End Sub

' ============================================================
' FONDO Y SUELO
' ============================================================
Public Sub DibujarFondo(sueloY As Float, altoPantalla As Float, _
                         anchoPantalla As Float, hayEnemigos As Boolean, camX As Float)
	cvs.DrawColor(Colors.Black)
	tickFondo = tickFondo + 1

	If rFondo.IsInitialized = False Then
		rFondo.Initialize(0, 0, anchoPantalla, altoPantalla)
	Else
		rFondo.Left = 0 : rFondo.Top = 0
		rFondo.Right = anchoPantalla : rFondo.Bottom = altoPantalla
	End If

	If rFondo2.IsInitialized = False Then rFondo2.Initialize(0, 0, 0, 0)
	If rSky1.IsInitialized = False Then rSky1.Initialize(0, 0, 0, 0)
	If rSky2.IsInitialized = False Then rSky2.Initialize(0, 0, 0, 0)
	If rSky3.IsInitialized = False Then rSky3.Initialize(0, 0, 0, 0)
	If rTrack1.IsInitialized = False Then rTrack1.Initialize(0, 0, 0, 0)
	If rTrack2.IsInitialized = False Then rTrack2.Initialize(0, 0, 0, 0)
	If rTrack3.IsInitialized = False Then rTrack3.Initialize(0, 0, 0, 0)

	Dim bgDibujado As Boolean = False
	Select Case Starter.nivelActual
		Case 0
			' ─────────────────────────────────────────────────────────────
			' NIVEL 0: CENTRAL HIGHWAY DE MEGA MAN X (PARALLAX 2 CAPAS HD)
			' ─────────────────────────────────────────────────────────────
			If imgHighwaySky.IsInitialized And imgHighwayTrack.IsInitialized Then
				' ── Capa 1: Skyline nocturno púrpura HD (Parallax lejano a 0.22x) ──
				Dim skyAlto As Float = altoPantalla
				Dim skyAncho As Float = skyAlto * (1024.0 / 434.0)
				If skyAncho < anchoPantalla Then skyAncho = anchoPantalla
				Dim skyOffset As Float = (camX * 0.22) Mod skyAncho
				If skyOffset < 0 Then skyOffset = skyOffset + skyAncho

				Dim sx1 As Float = -skyOffset
				Dim sx2 As Float = sx1 + skyAncho
				Dim sx3 As Float = sx2 + skyAncho

				rSky1.Left = sx1 : rSky1.Top = 0 : rSky1.Right = sx2 : rSky1.Bottom = skyAlto
				cvs.DrawBitmap(imgHighwaySky, Null, rSky1)

				If sx2 < anchoPantalla Then
					rSky2.Left = sx2 : rSky2.Top = 0 : rSky2.Right = sx3 : rSky2.Bottom = skyAlto
					cvs.DrawBitmap(imgHighwaySky, Null, rSky2)
				End If

				If sx3 < anchoPantalla Then
					rSky3.Left = sx3 : rSky3.Top = 0 : rSky3.Right = sx3 + skyAncho : rSky3.Bottom = skyAlto
					cvs.DrawBitmap(imgHighwaySky, Null, rSky3)
				End If

				' ── Capa 2: Pista y viaducto de autopista HD (Scroll 1:1 anclado a sueloY) ──
				' La rasante del asfalto se ubica al 45% de la altura de la imagen (Y=195 / 434)
				Dim trackAlto As Float = altoPantalla * 0.78
				Dim trackTop As Float = sueloY - (trackAlto * 0.45)
				Dim trackBottom As Float = trackTop + trackAlto
				Dim chunkAncho As Float = trackAlto * (1024.0 / 434.0)
				Dim trackOffset As Float = (camX * 1.0) Mod chunkAncho
				If trackOffset < 0 Then trackOffset = trackOffset + chunkAncho

				Dim tx1 As Float = -trackOffset
				Dim tx2 As Float = tx1 + chunkAncho
				Dim tx3 As Float = tx2 + chunkAncho

				rTrack1.Left = tx1 : rTrack1.Top = trackTop : rTrack1.Right = tx2 : rTrack1.Bottom = trackBottom
				cvs.DrawBitmap(imgHighwayTrack, Null, rTrack1)

				If tx2 < anchoPantalla Then
					rTrack2.Left = tx2 : rTrack2.Top = trackTop : rTrack2.Right = tx3 : rTrack2.Bottom = trackBottom
					cvs.DrawBitmap(imgHighwayTrack, Null, rTrack2)
				End If

				If tx3 < anchoPantalla Then
					rTrack3.Left = tx3 : rTrack3.Top = trackTop : rTrack3.Right = tx3 + chunkAncho : rTrack3.Bottom = trackBottom
					cvs.DrawBitmap(imgHighwayTrack, Null, rTrack3)
				End If

				bgDibujado = True
			Else If imgFondoCiudad.IsInitialized Then
				DibujarFondoEnScroll(imgFondoCiudad, camX, anchoPantalla, altoPantalla)
				bgDibujado = True
			End If

		Case 1, 2, 3
			' Sector 1: Complejo Minero Industrial (Dominio de Crusher)
			If Starter.nivelActual = 1 Then
				If imgVolcanSky.IsInitialized Then
					' ── Capa 1: Fondo volcánico HD (Parallax lejano a 0.22x) ──
					Dim vSkyAlto As Float = altoPantalla
					Dim vSkyRatio As Float = imgVolcanSky.Width / imgVolcanSky.Height
					Dim vSkyAncho As Float = vSkyAlto * vSkyRatio
					If vSkyAncho < anchoPantalla Then vSkyAncho = anchoPantalla
					Dim vSkyOffset As Float = (camX * 0.22) Mod vSkyAncho
					If vSkyOffset < 0 Then vSkyOffset = vSkyOffset + vSkyAncho

					Dim vsx1 As Float = -vSkyOffset
					Dim vsx2 As Float = vsx1 + vSkyAncho
					Dim vsx3 As Float = vsx2 + vSkyAncho

					rVolcanSky1.Left = vsx1 : rVolcanSky1.Top = 0 : rVolcanSky1.Right = vsx2 : rVolcanSky1.Bottom = vSkyAlto
					cvs.DrawBitmap(imgVolcanSky, Null, rVolcanSky1)

					If vsx2 < anchoPantalla Then
						rVolcanSky2.Left = vsx2 : rVolcanSky2.Top = 0 : rVolcanSky2.Right = vsx3 : rVolcanSky2.Bottom = vSkyAlto
						cvs.DrawBitmap(imgVolcanSky, Null, rVolcanSky2)
					End If

					If vsx3 < anchoPantalla Then
						rVolcanSky3.Left = vsx3 : rVolcanSky3.Top = 0 : rVolcanSky3.Right = vsx3 + vSkyAncho : rVolcanSky3.Bottom = vSkyAlto
						cvs.DrawBitmap(imgVolcanSky, Null, rVolcanSky3)
					End If

					' ── Capa 2: Pista de fundición HD (Scroll 1:1 anclado a sueloY) ──
					If imgVolcanTrack.IsInitialized Then
						Dim vTrackAlto As Float = altoPantalla * 0.85
						Dim vTrackTop As Float = sueloY - (vTrackAlto * 0.52)
						Dim vTrackBottom As Float = vTrackTop + vTrackAlto
						Dim vTrackRatio As Float = imgVolcanTrack.Width / imgVolcanTrack.Height
						Dim vChunkAncho As Float = vTrackAlto * vTrackRatio
						Dim vTrackOffset As Float = (camX * 1.0) Mod vChunkAncho
						If vTrackOffset < 0 Then vTrackOffset = vTrackOffset + vChunkAncho

						Dim vtx1 As Float = -vTrackOffset
						Dim vtx2 As Float = vtx1 + vChunkAncho
						Dim vtx3 As Float = vtx2 + vChunkAncho

						rVolcanTrack1.Left = vtx1 : rVolcanTrack1.Top = vTrackTop : rVolcanTrack1.Right = vtx2 : rVolcanTrack1.Bottom = vTrackBottom
						cvs.DrawBitmap(imgVolcanTrack, Null, rVolcanTrack1)

						If vtx2 < anchoPantalla Then
							rVolcanTrack2.Left = vtx2 : rVolcanTrack2.Top = vTrackTop : rVolcanTrack2.Right = vtx3 : rVolcanTrack2.Bottom = vTrackBottom
							cvs.DrawBitmap(imgVolcanTrack, Null, rVolcanTrack2)
						End If

						If vtx3 < anchoPantalla Then
							rVolcanTrack3.Left = vtx3 : rVolcanTrack3.Top = vTrackTop : rVolcanTrack3.Right = vtx3 + vChunkAncho : rVolcanTrack3.Bottom = vTrackBottom
							cvs.DrawBitmap(imgVolcanTrack, Null, rVolcanTrack3)
						End If
					End If
					bgDibujado = True
				Else
					DibujarFondoVolcanico(camX, anchoPantalla, altoPantalla, sueloY)
					bgDibujado = True
				End If
			Else If imgFondoCrusher.IsInitialized Then
				DibujarFondoEnScroll(imgFondoCrusher, camX, anchoPantalla, altoPantalla)
				bgDibujado = True
			End If
		Case 4, 5
			' Sector 2: Santuario Sombrío y Laboratorio Cuántico (Dominio de Phantom)
			If imgFondoPhantom.IsInitialized Then
				DibujarFondoEnScroll(imgFondoPhantom, camX, anchoPantalla, altoPantalla)
				bgDibujado = True
			End If
		Case 6, 7
			' Sector 3: Bastión Acorazado y Fortaleza de Acero (Dominio de Titan)
			If imgFondoTitan.IsInitialized Then
				DibujarFondoEnScroll(imgFondoTitan, camX, anchoPantalla, altoPantalla)
				bgDibujado = True
			End If
		Case 8, 9, 10
			' Sector 4: Palacio Supremo Maverick (Santuario de Sigma)
			If imgFondoSigma.IsInitialized Then
				DibujarFondoEnScroll(imgFondoSigma, camX, anchoPantalla, altoPantalla)
				bgDibujado = True
			End If
	End Select

	' Fallback si algún fondo específico no cargó
	If bgDibujado == False And imgFondo.IsInitialized Then
		DibujarFondoEnScroll(imgFondo, camX, anchoPantalla, altoPantalla)
	End If

	' ── ATMÓSFERA Y BIOMAS CROMÁTICOS POR NIVEL ──
	Dim colTinte As Int = Colors.Transparent
	Dim colSuelo As Int = Colors.Cyan
	Select Case Starter.nivelActual
		Case 0
			' Tutorial / Central Highway HD: sin tinte para preservar los colores nativos de la ilustración
			colTinte = Colors.Transparent
			colSuelo = Colors.Transparent
		Case 1
			' Nivel 1: Volcán Dinorex (sin línea de suelo procedural si la pista HD está activa)
			If imgVolcanTrack.IsInitialized Then
				colTinte = Colors.Transparent
				colSuelo = Colors.Transparent
			Else
				colTinte = Colors.ARGB(16, 255, 60, 0)
				colSuelo = Colors.ARGB(180, 255, 110, 20)
			End If
		Case 1, 2, 3
			' Sector Crusher: Herrumbre y Fundición Naranja
			colTinte = Colors.ARGB(25, 185, 75, 5)
			colSuelo = Colors.ARGB(150, 255, 145, 20)
		Case 4, 5
			' Sector Phantom: Neón Espectral Violeta
			colTinte = Colors.ARGB(25, 120, 10, 190)
			colSuelo = Colors.ARGB(150, 210, 90, 255)
		Case 6, 7
			' Sector Titan: Rojo Alarma y Metal Pesado
			colTinte = Colors.ARGB(25, 180, 20, 20)
			colSuelo = Colors.ARGB(160, 255, 50, 50)
		Case 8, 9, 10
			' Sector Sigma: Púrpura Imperial y Oro
			colTinte = Colors.ARGB(30, 65, 5, 95)
			colSuelo = Colors.ARGB(170, 255, 215, 0)
	End Select

	If colTinte <> Colors.Transparent Then
		rFondo.Left = 0 : rFondo.Top = 0 : rFondo.Right = anchoPantalla : rFondo.Bottom = altoPantalla
		cvs.DrawRect(rFondo, colTinte, True, 0)
	End If

	' Línea de suelo del bioma (solo si no es el nivel 0 con pista HD)
	If colSuelo <> Colors.Transparent Then
		cvs.DrawLine(0, sueloY, anchoPantalla, sueloY, colSuelo, 2dip)
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  Dibuja un bitmap con scroll continuo en Parallax horizontal (0.35x)
' ─────────────────────────────────────────────────────────────
Private Sub DibujarFondoEnScroll(bmp As Bitmap, camX As Float, anchoPantalla As Float, altoPantalla As Float)
	If bmp.IsInitialized = False Then Return
	Dim offset As Float = (camX * 0.35) Mod anchoPantalla
	If offset < 0 Then offset = offset + anchoPantalla
	Dim x1 As Float = -offset
	Dim x2 As Float = x1 + anchoPantalla

	rFondo.Left = x1 : rFondo.Top = 0 : rFondo.Right = x2 : rFondo.Bottom = altoPantalla
	cvs.DrawBitmap(bmp, Null, rFondo)

	If x2 < anchoPantalla Then
		rFondo2.Left = x2 : rFondo2.Top = 0 : rFondo2.Right = x2 + anchoPantalla : rFondo2.Bottom = altoPantalla
		cvs.DrawBitmap(bmp, Null, rFondo2)
	End If
End Sub

' ============================================================
' ESCLUSA DE PUERTAS DOBLES PRE-BOSS (MEGA MAN X)
' ============================================================

' Dibuja el túnel techado previo, fondo con paneles cilíndricos de la esclusa y muros de la arena (DETRÁS de Mega Man)
Private Sub DibujarFondoVolcanico(camX As Float, anchoP As Float, altoP As Float, sueloY As Float)
	' Capa 0: Atmósfera volcánica y resplandor térmico de la caverna
	rVolcanCielo.Left = 0 : rVolcanCielo.Top = 0 : rVolcanCielo.Right = anchoP : rVolcanCielo.Bottom = altoP * 0.42
	cvs.DrawRect(rVolcanCielo, Colors.RGB(14, 8, 12), True, 0)

	rVolcanCielo.Top = altoP * 0.42 : rVolcanCielo.Bottom = altoP * 0.72
	cvs.DrawRect(rVolcanCielo, Colors.RGB(38, 14, 10), True, 0)

	rVolcanCielo.Top = altoP * 0.72 : rVolcanCielo.Bottom = altoP
	cvs.DrawRect(rVolcanCielo, Colors.RGB(70, 22, 8), True, 0)

	' Resplandor térmico central inferior pulsante
	Dim pulsoGlow As Int = 45 + Round(Sin(tickFondo * 0.12) * 15)
	cvs.DrawCircle(anchoP * 0.5, altoP * 0.96, anchoP * 0.58, Colors.ARGB(pulsoGlow, 255, 75, 0), True, 0)

	' Capa 1: Siluetas industriales de vigas y tuberías sobrecalentadas (Parallax 0.3x)
	Dim vigaStep As Float = 170dip
	Dim offParallax As Float = (camX * 0.3) Mod vigaStep
	If offParallax < 0 Then offParallax = offParallax + vigaStep

	' Riel / pasarela industrial horizontal superior
	rVolcanViga.Left = 0 : rVolcanViga.Top = altoP * 0.32 : rVolcanViga.Right = anchoP : rVolcanViga.Bottom = altoP * 0.32 + 14dip
	cvs.DrawRect(rVolcanViga, Colors.RGB(26, 12, 16), True, 0)
	cvs.DrawLine(0, altoP * 0.32 + 7dip, anchoP, altoP * 0.32 + 7dip, Colors.ARGB(120, 255, 110, 20), 1.5dip)

	' Pilares verticales y diagonales de soporte
	Dim vx As Float = -offParallax - vigaStep
	Do While vx < anchoP + vigaStep
		rVolcanViga.Left = vx : rVolcanViga.Top = 0 : rVolcanViga.Right = vx + 16dip : rVolcanViga.Bottom = altoP
		cvs.DrawRect(rVolcanViga, Colors.RGB(24, 11, 15), True, 0)
		cvs.DrawLine(vx + 8dip, 0, vx + 8dip, altoP, Colors.ARGB(70, 255, 100, 20), 1.5dip)
		cvs.DrawLine(vx, altoP * 0.32, vx + vigaStep, altoP * 0.78, Colors.RGB(20, 9, 13), 3dip)
		vx = vx + vigaStep
	Loop

	' Capa 2: Chispas ambientales y pavesas incandescentes flotando hacia arriba
	Dim iSpk As Int
	For iSpk = 0 To 8
		Dim spkX As Float = ((iSpk * 95dip - camX * 0.45) Mod anchoP + anchoP) Mod anchoP
		Dim spkY As Float = ((altoP * 0.92 - tickFondo * (1.8dip + (iSpk Mod 3) * 0.7dip) - iSpk * 37dip) Mod altoP + altoP) Mod altoP
		cvs.DrawCircle(spkX, spkY, 2.4dip, Colors.ARGB(210, 255, 185, 40), True, 0)
		cvs.DrawCircle(spkX, spkY, 1.2dip, Colors.RGB(255, 255, 220), True, 0)
	Next

	' Capa 3: Capa de lava inferior con ondulación
	If sueloY > 0 Then
		rVolcanLava.Left = 0 : rVolcanLava.Top = sueloY + 14dip : rVolcanLava.Right = anchoP : rVolcanLava.Bottom = altoP
		cvs.DrawRect(rVolcanLava, Colors.RGB(170, 35, 0), True, 0)
		rVolcanLava.Top = sueloY + 18dip
		cvs.DrawRect(rVolcanLava, Colors.RGB(220, 65, 0), True, 0)
		' Borde superior de lava con resplandor dorado
		cvs.DrawLine(0, sueloY + 14dip, anchoP, sueloY + 14dip, Colors.RGB(255, 200, 40), 2.5dip)
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  TOPOLOGÍA VISUAL DE NIVEL 1 — Fundición Volcánica
'  Pozas de lava animadas, plataformas metálicas, túnel techado y arena de jefe
' ─────────────────────────────────────────────────────────────
Public Sub DibujarTopologiaNivel1(camX As Float, anchoPantalla As Float, altoPantalla As Float, sueloY As Float, tick As Int, pozas As List, plataformas As List, xTunel As Float, xFinReg As Float, enArena As Boolean, xIniArena As Float, xFinArena As Float)
	If rTopologiaAux1.IsInitialized = False Then rTopologiaAux1.Initialize(0, 0, 0, 0)
	If rTopologiaAux2.IsInitialized = False Then rTopologiaAux2.Initialize(0, 0, 0, 0)
	If rTopologiaAux3.IsInitialized = False Then rTopologiaAux3.Initialize(0, 0, 0, 0)

	' ── 1. POZAS DE LAVA EN EL SUELO (SECTORES 1 Y 2) ──
	If pozas.IsInitialized Then
		Dim kPz As Int
		For kPz = 0 To pozas.Size - 1
			Dim pzMap As Map = pozas.Get(kPz)
			Dim pzX1 As Float = pzMap.Get("x1") - camX
			Dim pzX2 As Float = pzMap.Get("x2") - camX

			' Culling horizontal
			If pzX2 >= -50dip And pzX1 <= anchoPantalla + 50dip Then
				rTopologiaAux1.Left = pzX1 : rTopologiaAux1.Top = sueloY
				rTopologiaAux1.Right = pzX2 : rTopologiaAux1.Bottom = altoPantalla
				If imgVolcanLava.IsInitialized Then
					cvs.DrawBitmap(imgVolcanLava, Null, rTopologiaAux1)
				Else
					' Fondo / magma profundo procedural
					cvs.DrawRect(rTopologiaAux1, Colors.RGB(130, 22, 0), True, 0)
					' Capa intermedia ardiente
					rTopologiaAux2.Left = pzX1 + 2dip : rTopologiaAux2.Top = sueloY + 6dip
					rTopologiaAux2.Right = pzX2 - 2dip : rTopologiaAux2.Bottom = altoPantalla
					cvs.DrawRect(rTopologiaAux2, Colors.RGB(215, 60, 0), True, 0)
				End If

				' Superficie de lava incandescente con ondulación senoidal
				Dim stepLava As Float = 14dip
				Dim lx As Float
				For lx = pzX1 To pzX2 - stepLava Step stepLava
					Dim waveY1 As Float = sueloY + Sin((lx + camX + tick * 3) * 0.04) * 3.5dip
					Dim waveY2 As Float = sueloY + Sin((lx + stepLava + camX + tick * 3) * 0.04) * 3.5dip
					cvs.DrawLine(lx, waveY1, lx + stepLava, waveY2, Colors.RGB(255, 215, 45), 3dip)
				Next

				' Resplandor térmico de convección superior
				rTopologiaAux3.Left = pzX1 - 8dip : rTopologiaAux3.Top = sueloY - 20dip
				rTopologiaAux3.Right = pzX2 + 8dip : rTopologiaAux3.Bottom = sueloY
				cvs.DrawRect(rTopologiaAux3, Colors.ARGB(45, 255, 85, 0), True, 0)

				' Burbujas de magma ascendentes procedimentales
				Dim iBurb As Int
				For iBurb = 0 To 2
					Dim bAncho As Float = Max(30dip, pzX2 - pzX1 - 20dip)
					Dim bOff As Float = ((iBurb * 45dip + tick * 1.6dip) Mod bAncho)
					Dim bx As Float = pzX1 + 10dip + bOff
					Dim by As Float = sueloY + 4dip - Abs(Sin((tick + iBurb * 22) * 0.16)) * 9dip
					Dim br As Float = 2.4dip + Abs(Sin((tick + iBurb * 12) * 0.12)) * 1.8dip
					cvs.DrawCircle(bx, by, br, Colors.ARGB(210, 255, 230, 80), True, 0)
				Next

				' Bordes de corte de roca chamuscada y acero en las esquinas de la poza
				cvs.DrawLine(pzX1, sueloY - 4dip, pzX1, sueloY + 16dip, Colors.RGB(35, 18, 14), 4dip)
				cvs.DrawLine(pzX2, sueloY - 4dip, pzX2, sueloY + 16dip, Colors.RGB(35, 18, 14), 4dip)
			End If
		Next
	End If

	' ── 2. PLATAFORMAS METÁLICAS SUSPENDIDAS ──
	If plataformas.IsInitialized Then
		Dim kPl As Int
		For kPl = 0 To plataformas.Size - 1
			Dim plat As Map = plataformas.Get(kPl)
			Dim plX As Float = plat.Get("x") - camX
			Dim plY As Float = plat.Get("y")
			Dim plW As Float = plat.Get("w")
			Dim plH As Float = plat.Get("h")

			' Culling horizontal
			If plX + plW >= -50dip And plX <= anchoPantalla + 50dip Then
				' Vigas colgantes de sustentación hacia arriba
				cvs.DrawLine(plX + 12dip, plY, plX + 12dip, plY - 32dip, Colors.RGB(32, 35, 42), 2dip)
				cvs.DrawLine(plX + plW - 12dip, plY, plX + plW - 12dip, plY - 32dip, Colors.RGB(32, 35, 42), 2dip)

				rTopologiaAux1.Left = plX : rTopologiaAux1.Top = plY
				rTopologiaAux1.Right = plX + plW : rTopologiaAux1.Bottom = plY + plH
				If imgVolcanPlat.IsInitialized Then
					cvs.DrawBitmap(imgVolcanPlat, Null, rTopologiaAux1)
				Else
					' Cuerpo de la viga de acero procedural
					cvs.DrawRect(rTopologiaAux1, Colors.RGB(48, 53, 62), True, 0)

				' Banda antideslizante superior pulida
				cvs.DrawLine(plX, plY, plX + plW, plY, Colors.RGB(135, 148, 165), 2.5dip)
				cvs.DrawLine(plX, plY + plH, plX + plW, plY + plH, Colors.RGB(22, 25, 32), 2dip)

				' Remaches estructurales en extremos
				cvs.DrawCircle(plX + 6dip, plY + plH * 0.5, 2.2dip, Colors.RGB(175, 185, 200), True, 0)
				cvs.DrawCircle(plX + plW - 6dip, plY + plH * 0.5, 2.2dip, Colors.RGB(175, 185, 200), True, 0)

				' Rayado diagonal de rejilla industrial
				Dim rjX As Float
				For rjX = plX + 16dip To plX + plW - 16dip Step 14dip
					cvs.DrawLine(rjX, plY + 3dip, rjX + 4dip, plY + plH - 3dip, Colors.RGB(30, 34, 42), 1.5dip)
				Next
				End If
			End If
		Next
	End If

	' -- 3. TUNEL TECHADO PRE-ESCLUSA DESACTIVADO --
	' El escenario volcanico regular (cielo, plataformas y magma) se mantiene continuo y limpio hasta la Puerta A.

	' ── 4. ARENA CERRADA DE 1 PANTALLA PARA BURN DINOREX ──
	If enArena Then
	Dim arL As Float = xIniArena - camX
	Dim arR As Float = xFinArena - camX
	If arR >= -50dip And arL <= anchoPantalla + 50dip Then
		Dim yTechoArena As Float = sueloY - 260dip

		' Techo sólido blindado
		rTopologiaAux1.Left = arL : rTopologiaAux1.Top = 0
		rTopologiaAux1.Right = arR : rTopologiaAux1.Bottom = yTechoArena
		cvs.DrawRect(rTopologiaAux1, Colors.RGB(18, 20, 26), True, 0)
		cvs.DrawLine(arL, yTechoArena, arR, yTechoArena, Colors.RGB(95, 105, 120), 3dip)

		' Vigas transversales y tuberías incandescentes en el techo
		Dim tx As Float
		For tx = arL + 50dip To arR - 50dip Step 65dip
			cvs.DrawLine(tx, 0, tx, yTechoArena, Colors.RGB(35, 40, 50), 2.5dip)
			cvs.DrawCircle(tx, yTechoArena - 6dip, 3dip, Colors.RGB(255, 115, 20), True, 0)
		Next

		' Pared Izquierda (Compuerta B sellada)
		rTopologiaAux2.Left = arL : rTopologiaAux2.Top = yTechoArena
		rTopologiaAux2.Right = arL + 14dip : rTopologiaAux2.Bottom = sueloY
		cvs.DrawRect(rTopologiaAux2, Colors.RGB(32, 36, 44), True, 0)
		cvs.DrawLine(arL + 14dip, yTechoArena, arL + 14dip, sueloY, Colors.RGB(72, 80, 95), 2dip)

		' Pared Derecha de Acero Reforzado (Hermética con Hazard Stripes)
		rTopologiaAux3.Left = arR - 16dip : rTopologiaAux3.Top = yTechoArena
		rTopologiaAux3.Right = arR : rTopologiaAux3.Bottom = sueloY
		cvs.DrawRect(rTopologiaAux3, Colors.RGB(36, 40, 48), True, 0)
		cvs.DrawLine(arR - 16dip, yTechoArena, arR - 16dip, sueloY, Colors.RGB(95, 105, 120), 2.5dip)
		Dim ay As Float
		For ay = yTechoArena To sueloY - 12dip Step 18dip
			cvs.DrawLine(arR - 16dip, ay, arR, ay + 10dip, Colors.RGB(255, 195, 20), 2dip)
		Next
		End If
	End If
End Sub

Public Sub DibujarEsclusaFondo(esclusa As TipoEsclusa, camX As Float, sueloY As Float)
	If esclusa.id <= 0 Then Return
	If esclusa.progresoA <= 0.0 And esclusa.progresoB <= 0.0 And esclusa.estadoA = 0 And esclusa.estadoB = 0 Then
		If jugador.IsInitialized Then
			If jugador.pX < esclusa.xPuertaA - 8dip Then Return
		Else
			Return
		End If
	End If

	Dim x1 As Float = esclusa.xPuertaA - camX
	Dim x2 As Float = esclusa.xPuertaB - camX

	' Criterio de rechazo: esclusa y arena fuera del viewport
	Dim anchoPantalla As Float = cvs.Bitmap.Width
	Dim xArenaDer As Float = (esclusa.xPuertaB + anchoPantalla) - camX
	If xArenaDer < -50dip Or x1 > anchoPantalla + 100dip Then Return

	' Parametros de altura de la camara del callejon
	Dim yTechoBottom As Float = sueloY - 95dip
	Dim hTecho As Float = 16dip
	Dim yTechoTop As Float = yTechoBottom - hTecho

	' ==========================================================
	' 1. CAMARA INTERIOR Y SUPERESTRUCTURA DE LA ESCLUSA (Estrictamente entre Puerta A y Puerta B)
	' ==========================================================
	If x2 > 0 And x1 < anchoPantalla Then
		Dim eLeft As Float = Max(0dip, x1)
		Dim eRight As Float = Min(anchoPantalla, x2)
		If eRight > eLeft Then
			' A) Superestructura blindada superior del bunker (desde y=0 hasta el techo de la esclusa)
			' Sella hermeticamente el cielo exterior para que no se transparente sobre el callejon
			rEsclusaTecho.Left = eLeft
			rEsclusaTecho.Top = 0
			rEsclusaTecho.Right = eRight
			rEsclusaTecho.Bottom = yTechoBottom
			cvs.DrawRect(rEsclusaTecho, Colors.RGB(14, 18, 24), True, 0)

			' Costuras estructurales verticales de blindaje en el macizo superior
			Dim sX As Float
			For sX = x1 To x2 Step 42dip
				If sX >= eLeft And sX <= eRight Then
					cvs.DrawLine(sX, 0, sX, yTechoBottom, Colors.RGB(24, 30, 40), 1.5dip)
				End If
			Next

			' B) Fondo oscuro interior de la camara del callejon
			rEsclusaFondo.Left = eLeft
			rEsclusaFondo.Top = yTechoBottom
			rEsclusaFondo.Right = eRight
			rEsclusaFondo.Bottom = sueloY
			cvs.DrawRect(rEsclusaFondo, Colors.RGB(10, 14, 20), True, 0)
		End If

		' Paneles cilindricos verticales caracteristicos estilo Mega Man X
		Dim wCol As Float = 42dip
		Dim colX As Float
		For colX = x1 To x2 - 5dip Step wCol
			Dim colW As Float = Min(wCol, x2 - colX)
			If colX + colW > 0 And colX < anchoPantalla Then
				' Base del cilindro
				rEsclusaAux.Left = colX
				rEsclusaAux.Top = yTechoBottom
				rEsclusaAux.Right = colX + colW
				rEsclusaAux.Bottom = sueloY
				cvs.DrawRect(rEsclusaAux, Colors.RGB(16, 22, 30), True, 0)

				' Sombra izquierda del cilindro
				rEsclusaAux.Left = colX
				rEsclusaAux.Right = colX + 5dip
				cvs.DrawRect(rEsclusaAux, Colors.RGB(8, 10, 14), True, 0)

				' Banda de reflejo y brillo especular vertical central
				rEsclusaAux.Left = colX + 11dip
				rEsclusaAux.Right = colX + 20dip
				cvs.DrawRect(rEsclusaAux, Colors.RGB(34, 46, 62), True, 0)
				cvs.DrawLine(colX + 15dip, yTechoBottom, colX + 15dip, sueloY, Colors.RGB(54, 72, 95), 1dip)

				' Sombra derecha del cilindro
				rEsclusaAux.Left = colX + colW - 5dip
				rEsclusaAux.Right = colX + colW
				cvs.DrawRect(rEsclusaAux, Colors.RGB(9, 12, 16), True, 0)

				' Costura profunda entre modulos cilindricos
				cvs.DrawLine(colX + colW - 1dip, yTechoBottom, colX + colW - 1dip, sueloY, Colors.RGB(5, 7, 10), 1dip)

				' Anillos de ensamblaje horizontal
				Dim ringY1 As Float = yTechoBottom + 28dip
				cvs.DrawLine(colX, ringY1, colX + colW, ringY1, Colors.RGB(28, 38, 52), 2dip)
				cvs.DrawLine(colX, ringY1 + 1dip, colX + colW, ringY1 + 1dip, Colors.RGB(6, 8, 12), 1dip)

				Dim ringY2 As Float = yTechoBottom + 60dip
				cvs.DrawLine(colX, ringY2, colX + colW, ringY2, Colors.RGB(28, 38, 52), 2dip)
				cvs.DrawLine(colX, ringY2 + 1dip, colX + colW, ringY2 + 1dip, Colors.RGB(6, 8, 12), 1dip)
			End If
		Next

		' Luz / panel superior del techo en el centro de la esclusa
		Dim xMid As Float = (x1 + x2) / 2
		If xMid > -60dip And xMid < anchoPantalla + 60dip Then
			' Caja metalica del aplique
			rEsclusaAux.Left = xMid - 26dip
			rEsclusaAux.Top = yTechoBottom
			rEsclusaAux.Right = xMid + 26dip
			rEsclusaAux.Bottom = yTechoBottom + 6dip
			cvs.DrawRect(rEsclusaAux, Colors.RGB(32, 40, 52), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(60, 75, 95), False, 1dip)

			' Lente iluminado del panel
			rEsclusaAux.Left = xMid - 18dip
			rEsclusaAux.Top = yTechoBottom + 2dip
			rEsclusaAux.Right = xMid + 18dip
			rEsclusaAux.Bottom = yTechoBottom + 5dip
			cvs.DrawRect(rEsclusaAux, Colors.RGB(170, 225, 255), True, 0)

			' Difusion de luz suave hacia el interior
			rEsclusaAux.Left = xMid - 30dip
			rEsclusaAux.Top = yTechoBottom + 6dip
			rEsclusaAux.Right = xMid + 30dip
			rEsclusaAux.Bottom = yTechoBottom + 35dip
			cvs.DrawRect(rEsclusaAux, Colors.ARGB(22, 120, 200, 255), True, 0)
		End If

		' Franja de techo metalico industrial (viga I entre Puerta A y Puerta B)
		Dim cLeft As Float = Max(-20dip, Min(anchoPantalla + 20dip, x1))
		Dim cRight As Float = Max(-20dip, Min(anchoPantalla + 20dip, x2))
		If cRight > cLeft Then
			' Placa central de la viga I de acero
			rEsclusaTecho.Left = cLeft
			rEsclusaTecho.Top = yTechoTop
			rEsclusaTecho.Right = cRight
			rEsclusaTecho.Bottom = yTechoBottom
			cvs.DrawRect(rEsclusaTecho, Colors.RGB(28, 34, 44), True, 0)

			' Ala superior con bisel iluminado
			cvs.DrawLine(cLeft, yTechoTop, cRight, yTechoTop, Colors.RGB(65, 78, 98), 2dip)
			' Ala inferior con placa de sombra y arista metalica
			cvs.DrawLine(cLeft, yTechoBottom - 1dip, cRight, yTechoBottom - 1dip, Colors.RGB(16, 20, 26), 2dip)
			cvs.DrawLine(cLeft, yTechoBottom, cRight, yTechoBottom, Colors.RGB(52, 64, 82), 1dip)

			' Tuberias y canaletas electricas pasacables a lo largo del techo
			cvs.DrawLine(cLeft, yTechoTop + 5dip, cRight, yTechoTop + 5dip, Colors.RGB(72, 92, 115), 2dip)
			cvs.DrawLine(cLeft, yTechoTop + 9dip, cRight, yTechoTop + 9dip, Colors.RGB(48, 62, 78), 2dip)

			' Abrazaderas y placas de refuerzo vertical cada 36dip
			Dim stepG As Float = 36dip
			Dim startG As Float = x1 + ((Floor((cLeft - x1) / stepG)) * stepG)
			Dim gx As Float
			For gx = startG To cRight Step stepG
				If gx >= cLeft And gx <= cRight - 4dip Then
					rEsclusaAux.Left = gx
					rEsclusaAux.Top = yTechoTop
					rEsclusaAux.Right = gx + 4dip
					rEsclusaAux.Bottom = yTechoBottom
					cvs.DrawRect(rEsclusaAux, Colors.RGB(44, 54, 68), True, 0)
					cvs.DrawCircle(gx + 2dip, yTechoTop + 3dip, 1.2dip, Colors.RGB(110, 130, 155), True, 0)
					cvs.DrawCircle(gx + 2dip, yTechoBottom - 3dip, 1.2dip, Colors.RGB(110, 130, 155), True, 0)
				End If
			Next
		End If

		' Suelo reforzado interior con bordillo industrial
		cvs.DrawLine(x1, sueloY - 2dip, x2, sueloY - 2dip, Colors.RGB(48, 58, 72), 4dip)
		cvs.DrawLine(x1, sueloY - 5dip, x2, sueloY - 5dip, Colors.RGB(24, 30, 40), 2dip)
	End If

	' ==========================================================
	' 2. PILARES ESTRUCTURALES Y MUROS DE SEPARACION
	' ==========================================================
	' A) Muro Frontal de Puerta A (Separacion hermetica entre Escenario y Esclusa)
	If x1 > -50dip And x1 < anchoPantalla + 50dip Then
		' Pilar macizo sobre la puerta A hasta la parte superior de la pantalla
		rEsclusaAux.Left = x1 - 16dip
		rEsclusaAux.Top = 0
		rEsclusaAux.Right = x1 + 8dip
		rEsclusaAux.Bottom = yTechoBottom
		cvs.DrawRect(rEsclusaAux, Colors.RGB(24, 30, 40), True, 0)
		cvs.DrawLine(x1 - 16dip, 0, x1 - 16dip, yTechoBottom, Colors.RGB(60, 75, 95), 2dip)
		cvs.DrawLine(x1 + 8dip, 0, x1 + 8dip, yTechoBottom, Colors.RGB(10, 14, 20), 2dip)
	End If

	' B) Muro Izquierdo de la Arena (en xInicioArena = esclusa.xPuertaB)
	Dim xArenaIzq As Float = x2
	If xArenaIzq > -50dip And xArenaIzq < anchoPantalla + 50dip Then
		' Pilar macizo sobre la puerta B hasta la parte superior de la pantalla
		rEsclusaAux.Left = xArenaIzq - 8dip
		rEsclusaAux.Top = 0
		rEsclusaAux.Right = xArenaIzq + 16dip
		rEsclusaAux.Bottom = yTechoBottom
		cvs.DrawRect(rEsclusaAux, Colors.RGB(24, 30, 40), True, 0)
		cvs.DrawLine(xArenaIzq + 16dip, 0, xArenaIzq + 16dip, yTechoBottom, Colors.RGB(60, 75, 95), 2dip)
		cvs.DrawLine(xArenaIzq - 8dip, 0, xArenaIzq - 8dip, yTechoBottom, Colors.RGB(10, 14, 20), 2dip)
	End If

	' C) Muro Derecho de la Arena (en xFinArena = esclusa.xPuertaB + anchoPantalla)
	If xArenaDer > -100dip And xArenaDer < anchoPantalla + 100dip Then
		' Bloque solido de la fortaleza del jefe (cierra el lado derecho del mundo)
		rEsclusaAux.Left = xArenaDer
		rEsclusaAux.Top = 0
		rEsclusaAux.Right = xArenaDer + 120dip
		rEsclusaAux.Bottom = sueloY + 50dip
		cvs.DrawRect(rEsclusaAux, Colors.RGB(20, 26, 35), True, 0)

		' Columna estructural de acero frontal
		rEsclusaAux.Left = xArenaDer
		rEsclusaAux.Top = 0
		rEsclusaAux.Right = xArenaDer + 14dip
		rEsclusaAux.Bottom = sueloY
		cvs.DrawRect(rEsclusaAux, Colors.RGB(32, 40, 52), True, 0)
		cvs.DrawLine(xArenaDer, 0, xArenaDer, sueloY, Colors.RGB(65, 82, 105), 2dip)
		cvs.DrawLine(xArenaDer + 14dip, 0, xArenaDer + 14dip, sueloY, Colors.RGB(10, 14, 20), 2dip)

		' Planchas de blindaje horizontal y remaches
		Dim ay As Float
		For ay = 15dip To sueloY - 15dip Step 32dip
			cvs.DrawLine(xArenaDer + 14dip, ay, xArenaDer + 120dip, ay, Colors.RGB(12, 16, 22), 2dip)
			cvs.DrawLine(xArenaDer + 14dip, ay + 1dip, xArenaDer + 120dip, ay + 1dip, Colors.RGB(42, 54, 70), 1dip)
			cvs.DrawCircle(xArenaDer + 7dip, ay, 2dip, Colors.RGB(90, 110, 135), True, 0)
		Next

		' Franjas diagonales de advertencia en la base
		rEsclusaAux.Left = xArenaDer
		rEsclusaAux.Top = sueloY - 26dip
		rEsclusaAux.Right = xArenaDer + 45dip
		rEsclusaAux.Bottom = sueloY - 8dip
		cvs.DrawRect(rEsclusaAux, Colors.RGB(30, 26, 12), True, 0)
		Dim hx As Float
		For hx = xArenaDer To xArenaDer + 40dip Step 10dip
			cvs.DrawLine(hx, sueloY - 8dip, hx + 8dip, sueloY - 26dip, Colors.RGB(210, 170, 20), 2dip)
		Next

		' Zapata de anclaje al suelo
		rEsclusaAux.Left = xArenaDer - 4dip
		rEsclusaAux.Top = sueloY - 8dip
		rEsclusaAux.Right = xArenaDer + 32dip
		rEsclusaAux.Bottom = sueloY + 10dip
		cvs.DrawRect(rEsclusaAux, Colors.RGB(40, 50, 65), True, 0)
		cvs.DrawRect(rEsclusaAux, Colors.RGB(60, 75, 95), False, 1dip)
	End If
End Sub

' Renderiza la persiana de lamas retráctiles telescópicas (estilo Mega Man X)
Private Sub DibujarPersianaLamas(xCentro As Float, yVanoTecho As Float, sueloY As Float, wPuerta As Float, hVano As Float, progreso As Float)
	Dim prog As Float = Max(0.0, Min(1.0, progreso))
	Dim hVisible As Float = hVano * (1.0 - prog)
	If hVisible <= 1.0dip Then Return

	Dim hLama As Float = hVisible / 4.0
	Dim xLeft As Float = xCentro - (wPuerta / 2)
	Dim xRight As Float = xCentro + (wPuerta / 2)
	Dim tieneBmp As Boolean = imgEsclusaPuerta.IsInitialized

	Dim i As Int
	For i = 0 To 3
		Dim yTop As Float = yVanoTecho + (i * hLama)
		Dim yBot As Float = yTop + hLama

		rEsclusaAux.Left = xLeft
		rEsclusaAux.Top = yTop
		rEsclusaAux.Right = xRight
		rEsclusaAux.Bottom = yBot

		If tieneBmp Then
			Dim rSrc As Rect
			If i = 0 Then
				rSrc = rSrcLama0
			Else If i = 1 Then
				rSrc = rSrcLama1
			Else If i = 2 Then
				rSrc = rSrcLama2
			Else
				rSrc = rSrcLama3
			End If
			cvs.DrawBitmap(imgEsclusaPuerta, rSrc, rEsclusaAux)
		Else
			cvs.DrawRect(rEsclusaAux, Colors.RGB(48, 58, 72), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(32, 40, 50), False, 1dip)
		End If

		' Bisel superior de la lama (luz metálica)
		cvs.DrawLine(xLeft + 1dip, yTop, xRight - 1dip, yTop, Colors.RGB(110, 130, 155), 1dip)
		' Ranura inferior de unión entre lamas (sombra profunda)
		cvs.DrawLine(xLeft, yBot - 1dip, xRight, yBot - 1dip, Colors.RGB(15, 20, 26), 1dip)
		' Guías laterales de deslizamiento
		cvs.DrawLine(xLeft + 1dip, yTop, xLeft + 1dip, yBot, Colors.RGB(22, 28, 36), 1dip)
		cvs.DrawLine(xRight - 1dip, yTop, xRight - 1dip, yBot, Colors.RGB(22, 28, 36), 1dip)

		' Remaches en los extremos si la lama es suficientemente alta
		If hLama >= 6dip Then
			Dim yRemache As Float = yTop + (hLama / 2)
			cvs.DrawCircle(xLeft + 3dip, yRemache, 1.2dip, Colors.RGB(150, 175, 200), True, 0)
			cvs.DrawCircle(xRight - 3dip, yRemache, 1.2dip, Colors.RGB(150, 175, 200), True, 0)
		End If
	Next

	' Barra de cierre inferior reforzada en la lama más baja
	If prog < 0.95 And hVisible > 4dip Then
		Dim yPiso As Float = yVanoTecho + hVisible
		cvs.DrawLine(xLeft, yPiso - 2dip, xRight, yPiso - 2dip, Colors.RGB(180, 200, 225), 2dip)
		cvs.DrawLine(xLeft + (wPuerta * 0.35), yPiso - 4dip, xLeft + (wPuerta * 0.65), yPiso - 4dip, Colors.RGB(230, 180, 30), 2dip)
	End If
End Sub

' Dibuja las compuertas blindadas, marcos frontales y balizas LED de la esclusa (DELANTE de Mega Man)
Public Sub DibujarEsclusa(esclusa As TipoEsclusa, camX As Float, sueloY As Float, tick As Int, hayEnemigos As Boolean)
	If esclusa.id <= 0 Then Return

	Dim x1 As Float = esclusa.xPuertaA - camX
	Dim x2 As Float = esclusa.xPuertaB - camX
	Dim anchoPantalla As Float = cvs.Bitmap.Width

	' Descartar si ambas compuertas están fuera de pantalla
	If x2 + 100dip < 0 Or x1 - 100dip > anchoPantalla Then Return

	' ── CONTRATO DE PROPORCIONES (MEGA MAN X) ──
	' Altura útil de vano: 90dip (proporcional al sprite de Mega Man de ~55dip)
	' Altura total del marco superior: 105dip (dintel de 15dip donde se oculta la persiana)
	' Ancho del batiente/vano: 24dip
	Dim hMarco As Float = 105dip
	Dim hVano As Float = 90dip
	Dim wPuerta As Float = 24dip
	Dim wMarco As Float = 58dip
	Dim yTopMarco As Float = sueloY - hMarco
	Dim yBottomMarco As Float = sueloY
	Dim yVanoTecho As Float = sueloY - hVano

	' Dimensiones de la baliza luminosa de estado
	Dim wLuz As Float = 20dip
	Dim hLuz As Float = wLuz * (372.0 / 424.0)

	' ==========================================================
	' 1. PUERTA A (Umbral de Entrada)
	' ==========================================================
	If x1 + (wMarco / 2) >= -10dip And x1 - (wMarco / 2) <= anchoPantalla + 10dip Then
		' A) Persiana de lamas retráctiles telescópicas (detrás del marco frontal)
		DibujarPersianaLamas(x1, yVanoTecho, sueloY, wPuerta, hVano, esclusa.progresoA)

		' B) Marco exterior y dintel superior (tapa las lamas al subir y enmarca el vano)
		rEsclusaMarcoA.Left = x1 - (wMarco / 2)
		rEsclusaMarcoA.Right = x1 + (wMarco / 2)
		rEsclusaMarcoA.Top = yTopMarco
		rEsclusaMarcoA.Bottom = yBottomMarco

		If imgEsclusaMarco.IsInitialized Then
			cvs.DrawBitmap(imgEsclusaMarco, Null, rEsclusaMarcoA)
		Else
			' Dintel superior
			rEsclusaAux.Left = x1 - (wMarco / 2)
			rEsclusaAux.Top = yTopMarco
			rEsclusaAux.Right = x1 + (wMarco / 2)
			rEsclusaAux.Bottom = yVanoTecho
			cvs.DrawRect(rEsclusaAux, Colors.RGB(40, 50, 64), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(70, 85, 105), False, 1dip)

			' Columna izquierda
			rEsclusaAux.Left = x1 - (wMarco / 2)
			rEsclusaAux.Top = yVanoTecho
			rEsclusaAux.Right = x1 - (wPuerta / 2)
			rEsclusaAux.Bottom = sueloY
			cvs.DrawRect(rEsclusaAux, Colors.RGB(34, 42, 54), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(60, 75, 95), False, 1dip)

			' Columna derecha
			rEsclusaAux.Left = x1 + (wPuerta / 2)
			rEsclusaAux.Top = yVanoTecho
			rEsclusaAux.Right = x1 + (wMarco / 2)
			rEsclusaAux.Bottom = sueloY
			cvs.DrawRect(rEsclusaAux, Colors.RGB(34, 42, 54), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(60, 75, 95), False, 1dip)
		End If

		' C) Baliza LED de estado (montada sobre el dintel)
		rEsclusaLuzA.Left = x1 - (wLuz / 2)
		rEsclusaLuzA.Right = x1 + (wLuz / 2)
		rEsclusaLuzA.Top = yTopMarco - hLuz + 3dip
		rEsclusaLuzA.Bottom = yTopMarco + 3dip

		Dim luzSpriteA As Bitmap
		If hayEnemigos Or esclusa.bloqueadaFisica Then
			luzSpriteA = imgEsclusaLuzRoja
		Else If esclusa.estadoA = 3 Or (esclusa.estadoA = 0 And esclusa.progresoA <= 0 And esclusa.xParedFisica > 0) Then
			If (tick / 8) Mod 2 = 0 Then
				luzSpriteA = imgEsclusaLuzAmarilla
			Else
				luzSpriteA = imgEsclusaLuzRoja
			End If
		Else
			luzSpriteA = imgEsclusaLuzVerde
		End If

		If luzSpriteA.IsInitialized Then
			cvs.DrawBitmap(luzSpriteA, Null, rEsclusaLuzA)
		Else
			Dim colLuzA As Int = Colors.GREEN
			If hayEnemigos Or esclusa.bloqueadaFisica Then colLuzA = Colors.RED
			cvs.DrawCircle(x1, yTopMarco - (hLuz / 2), 6dip, colLuzA, True, 0)
		End If
	End If

	' ==========================================================
	' 2. PUERTA B (Umbral de Salida hacia el Jefe)
	' ==========================================================
	If x2 + (wMarco / 2) >= -10dip And x2 - (wMarco / 2) <= anchoPantalla + 10dip Then
		' A) Persiana de lamas retráctiles telescópicas (detrás del marco frontal)
		DibujarPersianaLamas(x2, yVanoTecho, sueloY, wPuerta, hVano, esclusa.progresoB)

		' B) Marco exterior y dintel superior
		rEsclusaMarcoB.Left = x2 - (wMarco / 2)
		rEsclusaMarcoB.Right = x2 + (wMarco / 2)
		rEsclusaMarcoB.Top = yTopMarco
		rEsclusaMarcoB.Bottom = yBottomMarco

		If imgEsclusaMarco.IsInitialized Then
			cvs.DrawBitmap(imgEsclusaMarco, Null, rEsclusaMarcoB)
		Else
			' Dintel superior
			rEsclusaAux.Left = x2 - (wMarco / 2)
			rEsclusaAux.Top = yTopMarco
			rEsclusaAux.Right = x2 + (wMarco / 2)
			rEsclusaAux.Bottom = yVanoTecho
			cvs.DrawRect(rEsclusaAux, Colors.RGB(40, 50, 64), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(70, 85, 105), False, 1dip)

			' Columna izquierda
			rEsclusaAux.Left = x2 - (wMarco / 2)
			rEsclusaAux.Top = yVanoTecho
			rEsclusaAux.Right = x2 - (wPuerta / 2)
			rEsclusaAux.Bottom = sueloY
			cvs.DrawRect(rEsclusaAux, Colors.RGB(34, 42, 54), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(60, 75, 95), False, 1dip)

			' Columna derecha
			rEsclusaAux.Left = x2 + (wPuerta / 2)
			rEsclusaAux.Top = yVanoTecho
			rEsclusaAux.Right = x2 + (wMarco / 2)
			rEsclusaAux.Bottom = sueloY
			cvs.DrawRect(rEsclusaAux, Colors.RGB(34, 42, 54), True, 0)
			cvs.DrawRect(rEsclusaAux, Colors.RGB(60, 75, 95), False, 1dip)
		End If

		' C) Baliza LED de estado (montada sobre el dintel)
		rEsclusaLuzB.Left = x2 - (wLuz / 2)
		rEsclusaLuzB.Right = x2 + (wLuz / 2)
		rEsclusaLuzB.Top = yTopMarco - hLuz + 3dip
		rEsclusaLuzB.Bottom = yTopMarco + 3dip

		Dim luzSpriteB As Bitmap
		If esclusa.estadoB = 1 Or esclusa.estadoB = 2 Or esclusa.progresoB > 0.05 Then
			luzSpriteB = imgEsclusaLuzVerde
		Else If esclusa.completada Or esclusa.bloqueadaFisica Then
			luzSpriteB = imgEsclusaLuzRoja
		Else
			If (tick / 8) Mod 2 = 0 Then
				luzSpriteB = imgEsclusaLuzAmarilla
			Else
				luzSpriteB = imgEsclusaLuzRoja
			End If
		End If

		If luzSpriteB.IsInitialized Then
			cvs.DrawBitmap(luzSpriteB, Null, rEsclusaLuzB)
		Else
			Dim colLuzB As Int = Colors.RED
			If esclusa.estadoB = 1 Or esclusa.estadoB = 2 Then colLuzB = Colors.GREEN
			cvs.DrawCircle(x2, yTopMarco - (hLuz / 2), 6dip, colLuzB, True, 0)
		End If
	End If
End Sub

' ============================================================
' GIGA ATTACK FX — DESTELLO Y DESCARGA CELESTIAL
' ============================================================
Public Sub ActivarFlashGiga(x As Float, y As Float)
	flashGigaAlpha = 240
	flashGigaTimer = 48
	gigaCentroX    = x
	gigaCentroY    = y
	AplicarShake(10dip, 28)
End Sub

Public Sub DibujarEfectosGiga(camX As Float, anchoP As Float, altoP As Float)
	If flashGigaTimer <= 0 Then Return
	flashGigaTimer = flashGigaTimer - 1
	flashGigaAlpha = Max(0, flashGigaAlpha - 5)

	' 1. Destello de pantalla completa
	Dim rFlash As Rect
	rFlash.Initialize(0, 0, anchoP, altoP)
	cvs.DrawRect(rFlash, Colors.ARGB(flashGigaAlpha, 255, 245, 210), True, 0)

	' 2. Rayos láser cósmicos verticales descendiendo por la pantalla
	Dim k As Int
	For k = 1 To 8
		Dim rx As Float = (k * (anchoP / 8)) + Sin(k + flashGigaTimer) * 20dip
		Dim rayW As Float = 4dip + Rnd(2, 6) * 1dip
		cvs.DrawLine(rx, 0, rx, altoP, Colors.ARGB(Min(255, flashGigaAlpha + 20), 255, 255, 150), rayW)
		cvs.DrawLine(rx, 0, rx, altoP, Colors.ARGB(255, 255, 255, 255), rayW * 0.4)
	Next

	' 3. Ondas de choque expansivas desde el centro de Mega Man
	Dim relCX As Float = gigaCentroX - camX
	Dim radioExp As Float = (48 - flashGigaTimer) * 14dip
	cvs.DrawCircle(relCX, gigaCentroY, radioExp, Colors.ARGB(flashGigaAlpha, 255, 220, 50), False, 3.5dip)
	cvs.DrawCircle(relCX, gigaCentroY, radioExp * 0.7, Colors.ARGB(flashGigaAlpha, 0, 240, 255), False, 2.5dip)
End Sub

' ============================================================
' JUGADOR — incluye estado de muerte, disparo combinado y aura de carga
' ============================================================
Public Sub ReiniciarAparicion
	Try
		Dim oAnim As Object = animAparicion
		If oAnim <> Null Then
			If animAparicion.IsInitialized Then
				animAparicion.Reiniciar
			End If
		End If
	Catch
		Log("AVISO: Error en ReiniciarAparicion: " & LastException.Message)
	End Try
	estadoAnterior = ""
End Sub

Public Sub DibujarJugador(j As ClaseJugador, camX As Float)
	jugador = j

	' ── BRECHA DE SEGURIDAD AL CARGAR NIVEL (0.5s donde Mega Man aún no aparece) ──
	If jugador.GetIsEnEsperaAparicion Then Return

	' ── ESTADO DE MUERTE ──
	' El sprite del jugador desaparece y solo se ven las partículas
	If jugador.GetMuerto Then
		If explosionMuerteDisparada==False Then
			particulas.CrearExplosionMuerte( _
                jugador.pX + jugador.PW / 2, _
                jugador.pY + jugador.PH / 2)
			explosionMuerteDisparada = True
		End If
		Return   ' no dibujar el sprite — solo las partículas (Draw aparte)
	End If

	' Parpadeo de invulnerabilidad normal (no aplica durante aparición o victoria)
	If jugador.GetIsAparicion = False And jugador.GetIsVictoria = False Then
		If jugador.cooldownDanoX Mod 2 <> 0 Then Return
	End If

	' ── DETERMINAR ESTADO ──
	Dim estadoActual As String

	If jugador.GetIsAparicion Then
		estadoActual = "aparicion"
		If jugador.GetTimerAparicion >= jugador.GetDuracionAnimAparicion - 2 Then
			Try
				If animAparicion <> Null Then
					If animAparicion.IsInitialized Then
						If estadoAnterior <> "aparicion" Then
							animAparicion.Reiniciar
						End If
					End If
				End If
			Catch
			End Try
		End If

	Else If jugador.GetIsVictoria Then
		estadoActual = "victoria"

	Else If jugador.GetIsWallSliding Then
		If jugador.GetIsDisparando Then
			estadoActual = "escalando_disparando"
		Else
			estadoActual = "escalando"
		End If
		' Chispas de fricción en las botas contra la pared
		Dim sparkX As Float = IIf(jugador.GetWallSide = -1, jugador.pX + 2dip, jugador.pX + jugador.PW - 2dip)
		particulas.CrearChispasPared(sparkX, jugador.pY + jugador.PH - 14dip, jugador.GetWallSide = -1)

	Else If jugador.GetIsDashing Then
		If jugador.GetIsDisparando Then
			estadoActual = "dash_disparando"
		Else
			estadoActual = "dash"
		End If

	Else If jugador.GetOnGround==False Then
		If jugador.GetIsDisparando Then
			estadoActual = "salto_disparando"
		Else
			estadoActual = "salto"
		End If

	Else If Abs(jugador.pX - jugador.GetPXAnterior) >= 1.0 Then
		If jugador.GetIsDisparando Then
			estadoActual = "run_disparando"
		Else
			estadoActual = "run"
		End If

	Else If jugador.GetIsDisparando Then
		estadoActual = "disparando"

	Else
		estadoActual = "parado"
	End If

	If estadoActual <> estadoAnterior Then
		ObtenerAnimacion(estadoActual).Reiniciar
		estadoAnterior = estadoActual
	End If

	Dim anim As ClaseAnimacion = ObtenerAnimacion(estadoActual)
	anim.Update

	Dim relX As Float = jugador.pX - camX
	Dim dX As Float = relX
	Dim dY As Float = jugador.pY
	Dim dW As Int   = jugador.PW
	Dim dH As Int   = jugador.PH

	If estadoActual = "dash" Or estadoActual = "dash_disparando" Then
		dH = jugador.PH * 0.70
		dY = jugador.pY + (jugador.PH * 0.30)
	Else If estadoActual = "victoria" Then
		dH = jugador.PH * 1.20
		dY = jugador.pY - (jugador.PH * 0.20)
		dW = jugador.PW * (38.0 / 34.0)
	End If

	' ── AURA DE CARGA ──
	' Se dibuja DETRÁS del sprite, antes de anim.Draw
	Dim tc As Int = jugador.GetTiempoCarga
	If tc > 15 Then
		DibujarAuraCarga(relX + dW/2, dY + dH/2, tc)
	End If

	rDestJugador.Left = dX
	rDestJugador.Top = dY
	rDestJugador.Right = dX + dW
	rDestJugador.Bottom = dY + dH
	anim.Draw(cvs, rDestJugador, jugador.miraderecha)

	' Barra de carga (encima del personaje)
	If tc > 20 Then
		Dim pct  As Float = Min(tc / 80.0, 1.0)
		Dim barW As Float = dW * pct
		Dim rCarga As Rect
		rCarga.Initialize(relX, dY - 10dip, relX + barW, dY - 4dip)
		cvs.DrawRect(rCarga, IIf(pct < 0.75, Colors.Cyan, Colors.RGB(100,150,255)), True, 0)
	End If

	' ── ESCUDO BARRIER FIELD (Aura defensiva esférica) ──
	If Starter.tieneEscudo Then
		shieldTick = shieldTick + 1
		Dim shieldPulse As Float = Sin(shieldTick * 0.12) * 2.5dip
		Dim shieldR As Float = Max(dW, dH) * 0.65 + shieldPulse
		Dim sX As Float = relX + dW / 2
		Dim sY As Float = dY + dH / 2
		cvs.DrawCircle(sX, sY, shieldR, Colors.ARGB(45, 0, 230, 255), True, 0)
		cvs.DrawCircle(sX, sY, shieldR, Colors.ARGB(190, 140, 245, 255), False, 1.8dip)
		cvs.DrawCircle(sX, sY, shieldR * 0.82, Colors.ARGB(85, 0, 190, 255), False, 1.0dip)
	End If

End Sub

' ============================================================
' Aura pulsante alrededor de Megaman mientras carga el disparo
' Cambia de color según el nivel: amarillo → verde → plasma azul/cian
' ============================================================
Private Sub DibujarAuraCarga(centroX As Float, centroY As Float, tiempoCarga As Int)
	Dim pulso As Float = Sin(tiempoCarga * 0.4) * 4dip   ' oscilación de tamaño
	Dim colorAura As Int
	Dim radioBase As Float

	If tiempoCarga < 35 Then
		' Nivel 1 carga: chispas ámbar
		colorAura = Colors.ARGB(110, 255, 220, 60)
		radioBase = 22dip
		cvs.DrawCircle(centroX, centroY, radioBase + pulso, colorAura, True, 0)
	Else If tiempoCarga < 70 Then
		' Nivel 2 carga: plasma esmeralda
		colorAura = Colors.ARGB(130, 80, 255, 120)
		radioBase = 26dip
		cvs.DrawCircle(centroX, centroY, radioBase + pulso, colorAura, True, 0)
		cvs.DrawCircle(centroX, centroY, radioBase * 0.7, Colors.ARGB(160, 200, 255, 220), True, 0)
	Else
		' Nivel 3 carga máxima: descarga azul/cian intensa con halo
		colorAura = Colors.ARGB(155, 0, 220, 255)
		radioBase = 30dip
		cvs.DrawCircle(centroX, centroY, radioBase + pulso, colorAura, True, 0)
		cvs.DrawCircle(centroX, centroY, (radioBase + pulso) * 1.25, Colors.ARGB(75, 100, 160, 255), True, 0)
		' Arcos de energía
		Dim sparkOffset As Float = Sin(tiempoCarga * 0.8) * 14dip
		cvs.DrawLine(centroX - 12dip, centroY + sparkOffset, centroX + 12dip, centroY - sparkOffset, Colors.White, 2dip)
	End If
End Sub

Private Sub ObtenerAnimacion(estado As String) As ClaseAnimacion
	Select Case estado
		Case "run"                  : Return animRun
		Case "run_disparando"       : Return animRunDisparando
		Case "dash"                 : Return animDash
		Case "dash_disparando"      : Return animDashDisparando
		Case "salto"                : Return animSalto
		Case "salto_disparando"     : Return animSaltoDisparando
		Case "escalando"            : Return animEscalando
		Case "escalando_disparando" : Return animEscalandoDisparando

		Case "aparicion"              :
			If animAparicion <> Null Then
				If animAparicion.IsInitialized Then Return animAparicion
			End If
			Return animParado
		Case "victoria"               :
			If animVictoria <> Null Then
				If animVictoria.IsInitialized Then Return animVictoria
			End If
			Return animParado
		Case "disparando"           : Return animParadoDisparando
		Case Else                   : Return animParado
	End Select
End Sub

' ============================================================
' ENEMIGOS — con sprite normal o atacando según bandera del Map
' ============================================================
Public Sub DibujarEnemigos(enemigos As List, camX As Float, anchoPantalla As Float)
	' No renderizar enemigos mientras el jugador está en su animación de entrada/aparición
	If jugador.IsInitialized Then
		If jugador.GetIsAparicion Then Return
	End If
	For i = 0 To enemigos.Size - 1
		Dim en   As Map     = enemigos.Get(i)
		Dim ex   As Float   = en.Get("x")
		Dim ey   As Float   = en.Get("y")
		Dim ew   As Int     = en.Get("w")
		Dim eh   As Int     = en.Get("h")
		Dim tipo As Int     = en.Get("tipo")
		Dim hp   As Int     = en.Get("hp")
		Dim atacando As Boolean = en.Get("atacando")

		Dim relX As Float = ex - camX
		If relX + ew < 0 Or relX > anchoPantalla Then Continue

		Dim rEn As Rect
		rEn.Initialize(relX, ey, relX + ew, ey + eh)

		If tipo = TIPO_GOLIATH Then
			If imgGoliath.IsInitialized Then
				cvs.DrawBitmap(imgGoliath, Null, rEn)
			Else
				cvs.DrawRect(rEn, Colors.Red, True, 0)
				cvs.DrawRect(rEn, Colors.Black, False, 2dip)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 18)

		Else If tipo = TIPO_BUITRE Then
			If imgBuitre.IsInitialized Then
				cvs.DrawBitmap(imgBuitre, Null, rEn)
			Else
				cvs.DrawRect(rEn, Colors.Magenta, True, 0)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 2)

		Else If tipo = TIPO_SOLDADO Then
			Dim dibujadoSoldado As Boolean = False
			If atacando Then
				If imgSoldadoDisparando.IsInitialized Then
					cvs.DrawBitmap(imgSoldadoDisparando, Null, rEn)
					dibujadoSoldado = True
				End If
			End If
			If dibujadoSoldado = False Then
				If imgSoldadoParado.IsInitialized Then
					cvs.DrawBitmap(imgSoldadoParado, Null, rEn)
					dibujadoSoldado = True
				End If
			End If
			If dibujadoSoldado = False Then
				' Fallback procedural
				cvs.DrawRect(rEn, Colors.RGB(50, 120, 50), True, 0)
				cvs.DrawRect(rEn, Colors.RGB(30, 80, 30), False, 3dip)
				Dim shd As Rect : shd.Initialize(relX + ew*0.2, ey, relX + ew*0.8, ey + eh*0.22)
				cvs.DrawRect(shd, Colors.RGB(40, 100, 40), True, 0)
				cvs.DrawCircle(relX + ew*0.35, ey + eh*0.12, 7dip, Colors.Red, True, 0)
				cvs.DrawCircle(relX + ew*0.65, ey + eh*0.12, 7dip, Colors.Red, True, 0)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 8)

		Else If tipo = TIPO_WHEEL_HOG Or tipo = 12 Or (tipo = TIPO_MAGMA_MINER And imgMagmaMiner.IsInitialized = False) Then
			' Scrap Hog (Wheel Hog): Rodillo terrestre igneo con escape de humo
			If imgWheelHog.IsInitialized Then
				Dim miraDerHog As Boolean = False
				If en.ContainsKey("miraDerecha") Then
					miraDerHog = en.Get("miraDerecha")
				Else If en.ContainsKey("sentido") Then
					miraDerHog = (en.Get("sentido") = 1)
				Else If en.ContainsKey("velX") Then
					Dim vxHog As Float = en.Get("velX")
					miraDerHog = (vxHog > 0)
				End If

				Dim estadoHog As String = "patrulla"
				If en.ContainsKey("estado") Then
					estadoHog = "" & en.Get("estado")
				Else If en.ContainsKey("atacando") Then
					If en.Get("atacando") Then estadoHog = "carga"
				End If

				Dim fIdxHog As Int = 0
				Select estadoHog
					Case "aggro_inicio"
						fIdxHog = 5
					Case "carga"
						fIdxHog = IIf((tickFondo / 2) Mod 2 = 0, 5, 4)
					Case "choque"
						fIdxHog = IIf((tickFondo / 4) Mod 2 = 0, 6, 7)
					Case Else
						fIdxHog = (tickFondo / 4) Mod 5
				End Select

				rDstWheelHog.Left = relX
				rDstWheelHog.Top = (ey + eh) - 45dip
				rDstWheelHog.Right = relX + 46dip
				rDstWheelHog.Bottom = ey + eh

				If miraDerHog Then
					If imgWheelHogFlipped.IsInitialized Then
						cvs.DrawBitmap(imgWheelHogFlipped, rWheelHogFramesFlipped(fIdxHog), rDstWheelHog)
					Else
						cvs.DrawBitmap(imgWheelHog, rWheelHogFrames(fIdxHog), rDstWheelHog)
					End If
				Else
					cvs.DrawBitmap(imgWheelHog, rWheelHogFrames(fIdxHog), rDstWheelHog)
				End If

				' Particulas traseras del tubo de escape al cargar
				If estadoHog = "carga" Then
					Dim exhaustX As Float = IIf(miraDerHog, relX + 3dip, relX + 43dip)
					Dim exhaustY As Float = ey + eh - 12dip
					cvs.DrawCircle(exhaustX, exhaustY, 5dip, Colors.ARGB(170, 50, 50, 50), True, 0)
					cvs.DrawCircle(exhaustX, exhaustY - 3dip, 2.8dip, Colors.ARGB(230, 255, 150, 20), True, 0)
				End If

				Dim maxHpHog As Int = 6
				If en.ContainsKey("hpMax") Then maxHpHog = en.Get("hpMax")
				DibujarBarraHP(relX, rDstWheelHog.Top - 6dip, 46dip, hp, maxHpHog)
			Else
				Dim maxHpHogFall As Int = 6
				If en.ContainsKey("hpMax") Then maxHpHogFall = en.Get("hpMax")
				cvs.DrawRect(rEn, Colors.RGB(210, 60, 20), True, 0)
				DibujarBarraHP(relX, ey - 6dip, ew, hp, maxHpHogFall)
			End If

		Else If tipo = TIPO_METEOR Or tipo = 13 Or tipo = 102 Then
			' Volcano Meteor (Mega Man X4): Bolido igneo rotatorio con estela de plasma y chispas
			If imgMeteorSheet.IsInitialized Then
				Dim vxMet As Float = 0
				If en.ContainsKey("velX") Then vxMet = en.Get("velX")
				Dim miraDerMet As Boolean = (vxMet > 0)
				If en.ContainsKey("miraDerecha") Then miraDerMet = en.Get("miraDerecha")

				' Rotacion continua de 13 frames cambiando cada 3 ticks
				Dim fIdxMet As Int = (tickFondo / 3) Mod 13
				Dim metW As Int = 44dip
				Dim metH As Int = 42dip
				rDstMeteor.Left = relX
				rDstMeteor.Top = ey
				rDstMeteor.Right = relX + metW
				rDstMeteor.Bottom = ey + metH

				If miraDerMet Then
					If imgMeteorSheetFlipped.IsInitialized Then
						cvs.DrawBitmap(imgMeteorSheetFlipped, rMeteorFramesFlipped(fIdxMet), rDstMeteor)
					Else
						cvs.DrawBitmap(imgMeteorSheet, rMeteorFrames(fIdxMet), rDstMeteor)
					End If
				Else
					cvs.DrawBitmap(imgMeteorSheet, rMeteorFrames(fIdxMet), rDstMeteor)
				End If

				' Micro-chispas de plasma y fuego en la estela de la cola
				Dim estelaX As Float = IIf(miraDerMet, relX + 4dip, relX + metW - 4dip)
				Dim estelaY As Float = ey + 8dip
				Dim chOffX As Float = ((tickFondo * 3) Mod 8) - 4
				Dim chOffY As Float = ((tickFondo * 5) Mod 8) - 4
				cvs.DrawCircle(estelaX + chOffX, estelaY + chOffY, 3.5dip, Colors.ARGB(190, 255, 120, 20), True, 0)
				cvs.DrawCircle(estelaX + chOffX * 0.5, estelaY + chOffY * 0.5, 2dip, Colors.ARGB(230, 255, 230, 50), True, 0)

				Dim maxHpMet As Int = 3
				If en.ContainsKey("hpMax") Then maxHpMet = en.Get("hpMax")
				DibujarBarraHP(relX, ey - 6dip, metW, hp, maxHpMet)
			Else
				cvs.DrawCircle(relX + ew * 0.5, ey + eh * 0.5, ew * 0.5, Colors.RGB(255, 100, 20), True, 0)
				DibujarBarraHP(relX, ey - 6dip, ew, hp, 3)
			End If

		Else If tipo = TIPO_LAVA_GEYSER Or tipo = 14 Or tipo = 103 Then
			' Lava Geyser / Vertical Meteor (Mega Man X4): Erupcion ignea vertical desde el magma
			Dim estadoGey As String = ""
			If en.ContainsKey("estado") Then estadoGey = "" & en.Get("estado")

			' Si esta en reposo bajo la lava, permanece invisible
			If estadoGey = "espera" Then
				' Oculto bajo el magma en reposo
			Else If estadoGey = "aviso" Or estadoGey = "burbujeo" Or en.GetDefault("enEspera", False) = True Then
				' Fase de preaviso de burbujeo antes de salir de la lava
				Dim bCentroX As Float = relX + ew * 0.5
				Dim bY As Float = ey - 20dip
				Dim bOffset1 As Float = Sin((tickFondo * 8) * 0.05) * 4dip
				Dim bOffset2 As Float = Cos((tickFondo * 7) * 0.05) * 5dip
				cvs.DrawCircle(bCentroX - 8dip, bY + bOffset1, 4dip, Colors.ARGB(200, 255, 120, 20), True, 0)
				cvs.DrawCircle(bCentroX, bY - 3dip + bOffset2, 5.5dip, Colors.ARGB(230, 255, 200, 40), True, 0)
				cvs.DrawCircle(bCentroX + 8dip, bY + bOffset2, 3.5dip, Colors.ARGB(190, 255, 60, 0), True, 0)
			Else
				If imgMeteorVertical.IsInitialized Then
					Dim vyGey As Float = 0
					If en.ContainsKey("velY") Then vyGey = en.Get("velY")
					Dim fIdxGey As Int = (tickFondo / 3) Mod 9
					Dim rGeySrc As Rect
					If vyGey < 0 Then
						rGeySrc = rGeyserSubida(fIdxGey)
					Else
						rGeySrc = rGeyserCaida(fIdxGey)
					End If

					Dim geyW As Int = 38dip
					Dim geyH As Int = 54dip
					rDstGeyser.Left = relX
					rDstGeyser.Top = ey
					rDstGeyser.Right = relX + geyW
					rDstGeyser.Bottom = ey + geyH
					cvs.DrawBitmap(imgMeteorVertical, rGeySrc, rDstGeyser)

					' Destello incandescente en el centro de combustion
					Dim nucY As Float = ey + geyH * 0.6
					cvs.DrawCircle(relX + geyW * 0.5, nucY, 7dip, Colors.ARGB(75, 255, 200, 50), True, 0)

					Dim maxHpGey As Int = 4
					If en.ContainsKey("hpMax") Then maxHpGey = en.Get("hpMax")
					DibujarBarraHP(relX, ey - 6dip, geyW, hp, maxHpGey)
				Else
					cvs.DrawRect(rEn, Colors.RGB(255, 80, 20), True, 0)
					DibujarBarraHP(relX, ey - 6dip, ew, hp, 4)
				End If
			End If

		Else If tipo = TIPO_EARTH_COMMANDER Or tipo = 15 Or tipo = 104 Then
			' Earth Commander (Mega Man X3): Dron blindado de mando terrestre con propulsores de plasma
			If imgEarthCommander.IsInitialized Then
				Dim esAtacandoCmd As Boolean = False
				If en.ContainsKey("atacando") Then esAtacandoCmd = en.Get("atacando")
				Dim estCmd As String = "patrulla"
				If en.ContainsKey("estado") Then estCmd = "" & en.Get("estado")

				Dim rCmdSrc As Rect
				Dim cmdW As Int = 50dip
				Dim cmdH As Int = 40dip
				Dim drawX As Float = relX + (ew - cmdW) * 0.5
				Dim drawY As Float = ey + (eh - cmdH) * 0.5

				If esAtacandoCmd Or estCmd = "disparo" Then
					Dim fIdxAtqCmd As Int = (tickFondo / 4) Mod 3
					rCmdSrc = rCommanderAtaque(fIdxAtqCmd)
				Else
					Dim fIdxPatCmd As Int = (tickFondo / 5) Mod 4
					rCmdSrc = rCommanderPatrulla(fIdxPatCmd)
				End If

				' Flotacion suave senoidal de propulsor gravitatorio
				Dim levitY As Float = Sin((tickFondo * 5) * 0.05) * 2.5dip
				rDstCommander.Left = drawX
				rDstCommander.Top = drawY + levitY
				rDstCommander.Right = drawX + cmdW
				rDstCommander.Bottom = drawY + cmdH + levitY

				' Destellos gemelos de toberas de propulsion inferior
				cvs.DrawCircle(drawX + 6dip, drawY + cmdH * 0.5, 4dip, Colors.ARGB(210, 255, 120, 20), True, 0)
				cvs.DrawCircle(drawX + cmdW - 6dip, drawY + cmdH * 0.5, 4dip, Colors.ARGB(210, 255, 120, 20), True, 0)
				cvs.DrawBitmap(imgEarthCommander, rCmdSrc, rDstCommander)

				Dim maxHpCmd As Int = 5
				If en.ContainsKey("hpMax") Then maxHpCmd = en.Get("hpMax")
				DibujarBarraHP(relX, rDstCommander.Top - 6dip, cmdW, hp, maxHpCmd)
			Else
				cvs.DrawCircle(relX + ew * 0.5, ey + eh * 0.5, ew * 0.5, Colors.RGB(180, 180, 50), True, 0)
				DibujarBarraHP(relX, ey - 6dip, ew, hp, 5)
			End If

		Else If tipo = TIPO_HEAD_GUNNER_RED Or tipo = 16 Or tipo = 105 Then
			' Head Gunner Custom Red (Mega Man X3): Bipedo de artilleria y cabeza dron volante
			If imgHeadGunnerRed.IsInitialized Then
				Dim esCabezaHG As Boolean = False
				If en.ContainsKey("esCabeza") Then
					esCabezaHG = en.Get("esCabeza")
				Else If en.ContainsKey("dron") Then
					esCabezaHG = en.Get("dron")
				Else If en.ContainsKey("fase") Then
					Dim faseVal As Object = en.Get("fase")
					If faseVal = "cabeza" Or faseVal = "dron" Or faseVal = 2 Then esCabezaHG = True
				End If

				Dim miraDerHG As Boolean = True
				If en.ContainsKey("miraDerecha") Then
					miraDerHG = en.Get("miraDerecha")
				Else If en.ContainsKey("sentido") Then
					miraDerHG = (en.Get("sentido") = 1)
				Else If en.ContainsKey("dirX") Then
					miraDerHG = (en.Get("dirX") > 0)
				Else If en.ContainsKey("velX") Then
					miraDerHG = (en.Get("velX") > 0)
				End If

				Dim rHGSrc As Rect
				Dim drawHGW As Float
				Dim drawHGH As Float
				Dim drawHGX As Float
				Dim drawHGY As Float

				If esCabezaHG Then
					' Fase dron volante ampliada: 32dip x 30dip flotando en el aire
					drawHGW = 32dip
					drawHGH = 30dip
					drawHGX = relX + (ew - drawHGW) * 0.5
					drawHGY = ey + Sin((tickFondo * 6) * 0.05) * 2dip
					Dim fIdxCab As Int = (tickFondo / 4) Mod 4
					If miraDerHG Then
						rHGSrc = rHGCabeza(fIdxCab)
					Else
						rHGSrc = rHGCabezaFlipped(fIdxCab)
					End If
					' Destello de propulsor inferior
					cvs.DrawCircle(drawHGX + drawHGW * 0.5, drawHGY + drawHGH - 1dip, 3dip, Colors.ARGB(190, 255, 140, 20), True, 0)
				Else
					' Fase bipedo ampliada: 48dip ancho x 56dip alto apoyado en suelo
					drawHGW = 48dip
					drawHGH = 56dip
					drawHGX = relX + (ew - drawHGW) * 0.5
					drawHGY = ey + eh - drawHGH
					Dim fIdxBip As Int = (tickFondo / 5) Mod 4
					If atacando Then
						If miraDerHG Then
							rHGSrc = rHGDisparo(fIdxBip)
						Else
							rHGSrc = rHGDisparoFlipped(fIdxBip)
						End If
					Else
						If miraDerHG Then
							rHGSrc = rHGCaminata(fIdxBip)
						Else
							rHGSrc = rHGCaminataFlipped(fIdxBip)
						End If
					End If
				End If

				rDstHeadGunner.Left = drawHGX
				rDstHeadGunner.Top = drawHGY
				rDstHeadGunner.Right = drawHGX + drawHGW
				rDstHeadGunner.Bottom = drawHGY + drawHGH

				If miraDerHG = False Then
					If imgHeadGunnerRedFlipped.IsInitialized Then
						cvs.DrawBitmap(imgHeadGunnerRedFlipped, rHGSrc, rDstHeadGunner)
					Else
						cvs.DrawBitmap(imgHeadGunnerRed, rHGSrc, rDstHeadGunner)
					End If
				Else
					cvs.DrawBitmap(imgHeadGunnerRed, rHGSrc, rDstHeadGunner)
				End If

				Dim maxHpHG As Int = 6
				If en.ContainsKey("hpMax") Then maxHpHG = en.Get("hpMax")
				DibujarBarraHP(relX, rDstHeadGunner.Top - 6dip, drawHGW, hp, maxHpHG)
			Else
				cvs.DrawRect(rEn, Colors.RGB(190, 30, 40), True, 0)
				DibujarBarraHP(relX, ey - 6dip, ew, hp, 6)
			End If

		Else If tipo = TIPO_VOLADOR Then
			Dim esAtacando As Boolean = False
			If en.ContainsKey("atacando") Then esAtacando = en.Get("atacando")

			Dim dibujadoVolador As Boolean = False
			If esAtacando Then
				If imgVoladorDisparando.IsInitialized Then
					cvs.DrawBitmap(imgVoladorDisparando, Null, rEn)
					dibujadoVolador = True
				End If
			End If
			If dibujadoVolador = False Then
				If imgVoladorParado.IsInitialized Then
					cvs.DrawBitmap(imgVoladorParado, Null, rEn)
					dibujadoVolador = True
				End If
			End If

			If dibujadoVolador Then
				If esAtacando Then
					cvs.DrawCircle(relX + ew/2, ey + eh, 6dip, Colors.ARGB(180, 255, 60, 180), True, 0)
					cvs.DrawCircle(relX + ew/2, ey + eh, 3.5dip, Colors.White, True, 0)
				End If
			Else
				' Fallback procedural
				cvs.DrawCircle(relX + ew/2, ey + eh*0.45, eh * 0.44, Colors.RGB(20, 80, 180), True, 0)
				cvs.DrawCircle(relX + ew/2, ey + eh*0.45, eh * 0.28, Colors.RGB(60, 140, 230), True, 0)
				Dim awg As Float = ew * 0.45
				cvs.DrawLine(relX + ew/2, ey + eh*0.35, relX - awg*0.4, ey + eh*0.18, Colors.RGB(40, 110, 210), 5dip)
				cvs.DrawLine(relX + ew/2, ey + eh*0.35, relX + ew + awg*0.4, ey + eh*0.18, Colors.RGB(40, 110, 210), 5dip)
				Dim colOjos As Int = IIf(esAtacando, Colors.Red, Colors.Yellow)
				cvs.DrawCircle(relX + ew*0.38, ey + eh*0.35, 5dip, colOjos, True, 0)
				cvs.DrawCircle(relX + ew*0.62, ey + eh*0.35, 5dip, colOjos, True, 0)
				If esAtacando Then
					cvs.DrawCircle(relX + ew/2, ey + eh, 6dip, Colors.ARGB(180, 255, 60, 180), True, 0)
					cvs.DrawCircle(relX + ew/2, ey + eh, 3.5dip, Colors.White, True, 0)
				End If
			End If
			DibujarBarraHP(relX, ey, ew, hp, 5)

		Else If tipo = TIPO_SALTARIN Then
			Dim dibujadoSaltarin As Boolean = False
			If atacando Then
				If imgSaltarinSaltando.IsInitialized Then
					cvs.DrawBitmap(imgSaltarinSaltando, Null, rEn)
					dibujadoSaltarin = True
				End If
			End If
			If dibujadoSaltarin = False Then
				If imgSaltarinParado.IsInitialized Then
					cvs.DrawBitmap(imgSaltarinParado, Null, rEn)
					dibujadoSaltarin = True
				End If
			End If

			If dibujadoSaltarin = False Then
				' Fallback procedural
				cvs.DrawRect(rEn, Colors.RGB(200, 100, 20), True, 0)
				cvs.DrawRect(rEn, Colors.RGB(150, 70, 10), False, 3dip)
				Dim pataY As Float = ey + eh * 0.70
				cvs.DrawLine(relX + ew*0.25, pataY, relX + ew*0.15, ey + eh, Colors.RGB(120,60,10), 5dip)
				cvs.DrawLine(relX + ew*0.75, pataY, relX + ew*0.85, ey + eh, Colors.RGB(120,60,10), 5dip)
				cvs.DrawCircle(relX + ew*0.30, ey + eh*0.22, 9dip, Colors.White, True, 0)
				cvs.DrawCircle(relX + ew*0.70, ey + eh*0.22, 9dip, Colors.White, True, 0)
				cvs.DrawCircle(relX + ew*0.30, ey + eh*0.22, 5dip, Colors.Black, True, 0)
				cvs.DrawCircle(relX + ew*0.70, ey + eh*0.22, 5dip, Colors.Black, True, 0)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 12)

		Else If tipo = TIPO_TUTORIAL_DRON Then
			Dim sentidoDron As Int = -1
			If en.ContainsKey("sentido") Then sentidoDron = en.Get("sentido")
			Dim dibujadoDron As Boolean = False
			If sentidoDron = 1 Then
				If imgDronTutorial.IsInitialized Then
					cvs.DrawBitmap(imgDronTutorial, Null, rEn)
					dibujadoDron = True
				End If
			Else
				If imgDronTutorialIzq.IsInitialized Then
					cvs.DrawBitmap(imgDronTutorialIzq, Null, rEn)
					dibujadoDron = True
				End If
			End If

			If dibujadoDron = False Then
				' Chasis esferico de dron de patrulla urbana (fallback)
				cvs.DrawCircle(relX + ew / 2, ey + eh * 0.45, eh * 0.32, Colors.RGB(35, 45, 60), True, 0)
				cvs.DrawCircle(relX + ew / 2, ey + eh * 0.45, eh * 0.32, Colors.RGB(0, 210, 255), False, 2dip)
				cvs.DrawCircle(relX + ew / 2, ey + eh * 0.45, eh * 0.15, Colors.RGB(0, 240, 255), True, 0)
				cvs.DrawCircle(relX + ew / 2, ey + eh * 0.45, eh * 0.07, Colors.White, True, 0)
				Dim rPropL As Rect : rPropL.Initialize(relX + ew * 0.08, ey + eh * 0.35, relX + ew * 0.22, ey + eh * 0.55)
				cvs.DrawRect(rPropL, Colors.RGB(20, 25, 35), True, 0)
				Dim rPropR As Rect : rPropR.Initialize(relX + ew * 0.78, ey + eh * 0.35, relX + ew * 0.92, ey + eh * 0.55)
				cvs.DrawRect(rPropR, Colors.RGB(20, 25, 35), True, 0)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 2)

		Else If tipo = TIPO_TUTORIAL_TORRETA Then
			Dim sentidoTorr As Int = -1
			If en.ContainsKey("sentido") Then sentidoTorr = en.Get("sentido")
			Dim dibujadoTorr As Boolean = False
			If sentidoTorr = 1 Then
				If imgTorretaTutorial.IsInitialized Then
					cvs.DrawBitmap(imgTorretaTutorial, Null, rEn)
					dibujadoTorr = True
				End If
			Else
				If imgTorretaTutorialIzq.IsInitialized Then
					cvs.DrawBitmap(imgTorretaTutorialIzq, Null, rEn)
					dibujadoTorr = True
				End If
			End If

			If dibujadoTorr = False Then
				' Base blindada (fallback)
				Dim rBase As Rect : rBase.Initialize(relX + ew * 0.15, ey + eh * 0.55, relX + ew * 0.85, ey + eh)
				cvs.DrawRect(rBase, Colors.RGB(50, 55, 65), True, 0)
				cvs.DrawRect(rBase, Colors.RGB(100, 110, 130), False, 2dip)
				cvs.DrawCircle(relX + ew / 2, ey + eh * 0.55, eh * 0.28, Colors.RGB(70, 80, 95), True, 0)
				cvs.DrawCircle(relX + ew / 2, ey + eh * 0.55, eh * 0.28, Colors.RGB(140, 155, 180), False, 2dip)
				Dim rCan As Rect : rCan.Initialize(relX + ew * 0.05, ey + eh * 0.48, relX + ew * 0.40, ey + eh * 0.62)
				cvs.DrawRect(rCan, Colors.RGB(30, 35, 45), True, 0)
				cvs.DrawCircle(relX + ew * 0.5, ey + eh * 0.55, 5dip, Colors.Red, True, 0)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 4)

		Else If tipo = TIPO_TUTORIAL_RUNNER Then
			Dim sentidoRun As Int = -1
			If en.ContainsKey("sentido") Then sentidoRun = en.Get("sentido")
			Dim dibujadoRun As Boolean = False
			If sentidoRun = 1 Then
				If imgRunnerTutorial.IsInitialized Then
					cvs.DrawBitmap(imgRunnerTutorial, Null, rEn)
					dibujadoRun = True
				End If
			Else
				If imgRunnerTutorialIzq.IsInitialized Then
					cvs.DrawBitmap(imgRunnerTutorialIzq, Null, rEn)
					dibujadoRun = True
				End If
			End If

			If dibujadoRun = False Then
				' Automata bipedo agil de asalto (fallback)
				Dim rChasis As Rect : rChasis.Initialize(relX + ew * 0.2, ey + eh * 0.2, relX + ew * 0.8, ey + eh * 0.65)
				cvs.DrawRect(rChasis, Colors.RGB(180, 40, 35), True, 0)
				cvs.DrawRect(rChasis, Colors.RGB(240, 80, 70), False, 2dip)
				cvs.DrawLine(relX + ew * 0.35, ey + eh * 0.65, relX + ew * 0.25, ey + eh, Colors.RGB(60, 65, 75), 4dip)
				cvs.DrawLine(relX + ew * 0.65, ey + eh * 0.65, relX + ew * 0.75, ey + eh, Colors.RGB(60, 65, 75), 4dip)
				Dim rVis As Rect : rVis.Initialize(relX + ew * 0.3, ey + eh * 0.32, relX + ew * 0.7, ey + eh * 0.42)
				cvs.DrawRect(rVis, Colors.RGB(255, 215, 0), True, 0)
			End If
			DibujarBarraHP(relX, ey, ew, hp, 3)

		Else If tipo = TIPO_MAGMA_MINER Then
			Dim sentidoMiner As Int = -1
			If en.ContainsKey("sentido") Then sentidoMiner = en.Get("sentido")
			Dim sopleteActivo As Boolean = False
			If en.ContainsKey("sopleteTimer") Then sopleteActivo = (en.Get("sopleteTimer") > 0)

			Dim dibujadoMiner As Boolean = False
			If sentidoMiner = 1 Then
				If imgMagmaMiner.IsInitialized Then
					cvs.DrawBitmap(imgMagmaMiner, Null, rEn)
					dibujadoMiner = True
				End If
			Else
				If imgMagmaMinerIzq.IsInitialized Then
					cvs.DrawBitmap(imgMagmaMinerIzq, Null, rEn)
					dibujadoMiner = True
				End If
			End If

			If dibujadoMiner = False Then
				' Mecanoide minero terrestre blindado con soplete
				cvs.DrawRect(rEn, Colors.RGB(75, 45, 30), True, 0)
				cvs.DrawRect(rEn, Colors.RGB(35, 20, 15), False, 2.5dip)
				Dim nucY As Float = ey + eh * 0.40
				cvs.DrawCircle(relX + ew * 0.5, nucY, ew * 0.22, Colors.RGB(255, 90, 0), True, 0)
				cvs.DrawCircle(relX + ew * 0.5, nucY, ew * 0.12, Colors.RGB(255, 220, 60), True, 0)
				Dim visorX As Float = IIf(sentidoMiner = 1, relX + ew * 0.70, relX + ew * 0.30)
				cvs.DrawCircle(visorX, ey + eh * 0.22, 5dip, Colors.RGB(255, 240, 50), True, 0)
				Dim sopleteX As Float = IIf(sentidoMiner = 1, relX + ew, relX)
				cvs.DrawLine(relX + ew * 0.5, nucY, sopleteX, nucY + 6dip, Colors.RGB(40, 40, 45), 4dip)
				If sopleteActivo Then
					Dim llamaExtX As Float = IIf(sentidoMiner = 1, sopleteX + 35dip, sopleteX - 35dip)
					cvs.DrawLine(sopleteX, nucY + 6dip, llamaExtX, nucY + 2dip, Colors.RGB(255, 200, 30), 5dip)
					cvs.DrawCircle(llamaExtX, nucY + 2dip, 7dip, Colors.ARGB(210, 255, 70, 0), True, 0)
				End If
			End If
			Dim maxHpMiner As Int = 7
			If en.ContainsKey("hpMax") Then maxHpMiner = en.Get("hpMax")
			DibujarBarraHP(relX, ey, ew, hp, maxHpMiner)

		Else If tipo = TIPO_LAVA_DROPPER Then
			Dim estadoDrop As String = "colgado"
			If en.ContainsKey("estado") Then estadoDrop = en.Get("estado")
			Dim esCayendo As Boolean = (estadoDrop = "cayendo")

			Dim dibujadoDrop As Boolean = False
			If esCayendo Then
				If imgLavaDropperAtacando.IsInitialized Then
					cvs.DrawBitmap(imgLavaDropperAtacando, Null, rEn)
					dibujadoDrop = True
				End If
			Else
				If imgLavaDropper.IsInitialized Then
					cvs.DrawBitmap(imgLavaDropper, Null, rEn)
					dibujadoDrop = True
				End If
			End If

			If dibujadoDrop = False Then
				' Dron de magma suspendido
				If estadoDrop = "colgado" Then
					cvs.DrawLine(relX + ew * 0.5, ey, relX + ew * 0.5, 0, Colors.RGB(45, 45, 55), 2dip)
				End If
				Dim rCap As Rect : rCap.Initialize(relX + ew * 0.15, ey, relX + ew * 0.85, ey + eh * 0.55)
				cvs.DrawRect(rCap, Colors.RGB(45, 50, 60), True, 0)
				cvs.DrawRect(rCap, Colors.RGB(25, 28, 35), False, 2dip)
				Dim bulbY As Float = ey + eh * 0.65
				cvs.DrawCircle(relX + ew * 0.5, bulbY, eh * 0.35, Colors.RGB(220, 60, 0), True, 0)
				cvs.DrawCircle(relX + ew * 0.5, bulbY, eh * 0.20, Colors.RGB(255, 210, 40), True, 0)
				If esCayendo Then
					cvs.DrawLine(relX + ew * 0.5, ey, relX + ew * 0.5, ey - 20dip, Colors.ARGB(180, 255, 120, 0), 4dip)
				End If
			End If
			Dim maxHpDrop As Int = 3
			If en.ContainsKey("hpMax") Then maxHpDrop = en.Get("hpMax")
			DibujarBarraHP(relX, ey, ew, hp, maxHpDrop)

		Else If tipo = TIPO_THERMAL_TURRET Then
			Dim sentidoTurr As Int = -1
			If en.ContainsKey("sentido") Then sentidoTurr = en.Get("sentido")
			Dim dibujadoTurr As Boolean = False
			If sentidoTurr = 1 Then
				If imgThermalTurret.IsInitialized Then
					cvs.DrawBitmap(imgThermalTurret, Null, rEn)
					dibujadoTurr = True
				End If
			Else
				If imgThermalTurretIzq.IsInitialized Then
					cvs.DrawBitmap(imgThermalTurretIzq, Null, rEn)
					dibujadoTurr = True
				End If
			End If

			If dibujadoTurr = False Then
				' Torreta termica de lava parabolica
				Dim rBaseTurr As Rect : rBaseTurr.Initialize(relX + ew * 0.1, ey + eh * 0.45, relX + ew * 0.9, ey + eh)
				cvs.DrawRect(rBaseTurr, Colors.RGB(55, 30, 25), True, 0)
				cvs.DrawRect(rBaseTurr, Colors.RGB(25, 12, 10), False, 2dip)
				cvs.DrawCircle(relX + ew * 0.5, ey + eh * 0.45, eh * 0.32, Colors.RGB(85, 40, 30), True, 0)
				cvs.DrawCircle(relX + ew * 0.5, ey + eh * 0.45, eh * 0.18, Colors.RGB(255, 130, 20), True, 0)
				Dim canY As Float = ey + eh * 0.35
				Dim canEndX As Float = IIf(sentidoTurr = 1, relX + ew * 0.95, relX + ew * 0.05)
				cvs.DrawLine(relX + ew * 0.5, ey + eh * 0.45, canEndX, canY, Colors.RGB(35, 35, 42), 6dip)
				cvs.DrawCircle(canEndX, canY, 4dip, Colors.RGB(255, 200, 30), True, 0)
			End If
			Dim maxHpTurr As Int = 6
			If en.ContainsKey("hpMax") Then maxHpTurr = en.Get("hpMax")
			DibujarBarraHP(relX, ey, ew, hp, maxHpTurr)

		End If

		' ── OVERLAY DE ESTADOS ALTERADOS ELEMENTALES (HIELO, FUEGO, RAYO) ──
		If en.ContainsKey("hieloTimer") Then
			If en.Get("hieloTimer") > 0 Then
				' Tinte azul cian helado
				cvs.DrawRect(rEn, Colors.ARGB(115, 35, 185, 255), True, 0)
				cvs.DrawRect(rEn, Colors.ARGB(195, 120, 235, 255), False, 1.8dip)
				' Cristales de hielo
				cvs.DrawCircle(relX + 6dip, ey + 6dip, 4dip, Colors.White, True, 0)
				cvs.DrawCircle(relX + ew - 6dip, ey + 6dip, 4dip, Colors.White, True, 0)
				cvs.DrawCircle(relX + ew * 0.5, ey + eh * 0.5, 5dip, Colors.ARGB(200, 220, 250, 255), True, 0)
			End If
		End If

		If en.ContainsKey("fuegoTimer") Then
			If en.Get("fuegoTimer") > 0 Then
				' Tinte rojo anaranjado de quemadura
				cvs.DrawRect(rEn, Colors.ARGB(110, 255, 60, 20), True, 0)
				cvs.DrawRect(rEn, Colors.ARGB(190, 255, 150, 40), False, 1.8dip)
				' Chispas de fuego
				cvs.DrawCircle(relX + ew * 0.5, ey + 4dip, 5dip, Colors.Yellow, True, 0)
				cvs.DrawCircle(relX + ew * 0.28, ey + 7dip, 3dip, Colors.RGB(255, 120, 0), True, 0)
				cvs.DrawCircle(relX + ew * 0.72, ey + 7dip, 3dip, Colors.RGB(255, 120, 0), True, 0)
			End If
		End If

		If en.ContainsKey("rayoTimer") Then
			If en.Get("rayoTimer") > 0 Then
				' Tinte amarillo eléctrico con arcos voltaicos
				cvs.DrawRect(rEn, Colors.ARGB(105, 255, 235, 35), True, 0)
				cvs.DrawRect(rEn, Colors.ARGB(220, 255, 245, 90), False, 2dip)
				' Arcos de chispa eléctrica
				cvs.DrawLine(relX + 5dip, ey + eh * 0.35, relX + ew * 0.5, ey + eh * 0.20, Colors.White, 2dip)
				cvs.DrawLine(relX + ew * 0.5, ey + eh * 0.20, relX + ew - 5dip, ey + eh * 0.40, Colors.Yellow, 2dip)
			End If
		End If
	Next
End Sub

Private Sub DibujarBarraHP(x As Float, y As Float, ancho As Int, hp As Int, hpMax As Int)
	Dim rBg As Rect
	rBg.Initialize(x, y - 8dip, x + ancho, y - 3dip)
	cvs.DrawRect(rBg, Colors.ARGB(180, 60, 60, 60), True, 0)
	Dim anchoHP As Float = ancho * Max(0, hp) / hpMax
	Dim rHP As Rect
	rHP.Initialize(x, y - 8dip, x + anchoHP, y - 3dip)
	cvs.DrawRect(rHP, Colors.Red, True, 0)
End Sub

' ============================================================
' PROYECTILES DEL JUGADOR — formas mejoradas por nivel y elemento
' ============================================================
Public Sub DibujarProyectilesJugador(proyectiles As List, camX As Float)
	proyTickGlobal = proyTickGlobal + 1
	Dim i As Int
	For i = 0 To proyectiles.Size - 1
		Dim pr    As Map   = proyectiles.Get(i)
		Dim pxb   As Float = pr.Get("x") - camX
		Dim pyb   As Float = pr.Get("y")
		Dim nivel As Int   = pr.Get("nivel")

		' Tamaño base × multiplicador de MEGA SIZE
		Dim tamano As Float = 1.0
		If pr.ContainsKey("tamano") Then tamano = pr.Get("tamano")
		If tamano < 0.1 Then tamano = 1.0
		Dim radio As Float = (6dip + (nivel * 5dip)) * tamano

		' Elemento activo del proyectil
		Dim elem As String = "NINGUNO"
		If pr.ContainsKey("elemento") Then elem = pr.Get("elemento")

		' Dirección de disparo
		Dim miraDer As Boolean = True
		If pr.ContainsKey("vel") Then
			Dim velBala As Float = pr.Get("vel")
			If velBala < 0 Then miraDer = False
		End If

		' CRITICAL HIT y PIERCE BUSTER
		Dim esCritico As Boolean = False
		If pr.ContainsKey("critico") Then esCritico = pr.Get("critico")
		Dim esPerforante As Boolean = False
		If pr.ContainsKey("perforante") Then esPerforante = pr.Get("perforante")

		' Selección de Sprite real según nivel y mejora NOVA BUSTER (Starter.superBuster)
		Dim bmpProy As Bitmap
		Dim tieneSpriteProy As Boolean = False
		Dim escalaVisual As Float = 5.0 * tamano
		Dim esNovaBuster As Boolean = Starter.superBuster

		If elem = "NINGUNO" Then
			If esNovaBuster Then
				' SUITE COMPLETA NOVA BUSTER (TIRA ROSA)
				Select Case nivel
					Case 0
						Dim fN0 As Int = (proyTickGlobal / 4) Mod 2
						If miraDer Then
							If imgProyNova0(fN0).IsInitialized Then bmpProy = imgProyNova0(fN0) : tieneSpriteProy = True
						Else
							If imgProyNova0Izq(fN0).IsInitialized Then bmpProy = imgProyNova0Izq(fN0) : tieneSpriteProy = True
						End If
						escalaVisual = 5.2 * tamano
					Case 1
						Dim fN1 As Int = (proyTickGlobal / 3) Mod 2
						If miraDer Then
							If imgProyNova1(fN1).IsInitialized Then bmpProy = imgProyNova1(fN1) : tieneSpriteProy = True
						Else
							If imgProyNova1Izq(fN1).IsInitialized Then bmpProy = imgProyNova1Izq(fN1) : tieneSpriteProy = True
						End If
						escalaVisual = 5.0 * tamano
					Case Else
						' Carga máxima de Nova Buster: Colosal media luna cortante animada
						Dim fN2 As Int = (proyTickGlobal / 2) Mod 6
						If miraDer Then
							If imgProyCarga3(fN2).IsInitialized Then bmpProy = imgProyCarga3(fN2) : tieneSpriteProy = True
						Else
							If imgProyCarga3Izq(fN2).IsInitialized Then bmpProy = imgProyCarga3Izq(fN2) : tieneSpriteProy = True
						End If
						escalaVisual = 4.8 * tamano
				End Select
			Else
				' SUITE ESTÁNDAR X-BUSTER (LEMON AMARILLO, RAYO VERDE, PLASMA AZUL)
				Select Case nivel
					Case 0
						If miraDer Then
							If imgProyLemon.IsInitialized Then bmpProy = imgProyLemon : tieneSpriteProy = True
						Else
							If imgProyLemonIzq.IsInitialized Then bmpProy = imgProyLemonIzq : tieneSpriteProy = True
						End If
						escalaVisual = 5.2 * tamano
					Case 1
						Dim f1 As Int = (proyTickGlobal / 3) Mod 5
						If miraDer Then
							If imgProyCarga1(f1).IsInitialized Then bmpProy = imgProyCarga1(f1) : tieneSpriteProy = True
						Else
							If imgProyCarga1Izq(f1).IsInitialized Then bmpProy = imgProyCarga1Izq(f1) : tieneSpriteProy = True
						End If
						escalaVisual = 4.8 * tamano
					Case Else
						Dim f2 As Int = (proyTickGlobal / 3) Mod 3
						If miraDer Then
							If imgProyCarga2(f2).IsInitialized Then bmpProy = imgProyCarga2(f2) : tieneSpriteProy = True
						Else
							If imgProyCarga2Izq(f2).IsInitialized Then bmpProy = imgProyCarga2Izq(f2) : tieneSpriteProy = True
						End If
						escalaVisual = 4.8 * tamano
				End Select
			End If
		End If

		If tieneSpriteProy Then
			' Halo de aura suplementaria para perks (Crítico dorado / Perforante cian)
			If esCritico Then
				cvs.DrawCircle(pxb, pyb, radio * 1.5, Colors.ARGB(170, 255, 215, 0), True, 0)
				cvs.DrawCircle(pxb, pyb, radio * 1.5, Colors.RGB(255, 190, 0), False, 2dip)
			End If
			If esPerforante Then
				cvs.DrawCircle(pxb, pyb, radio * 1.2, Colors.ARGB(120, 180, 255, 255), True, 0)
			End If

			Dim wDraw As Float = bmpProy.Width * escalaVisual
			Dim hDraw As Float = bmpProy.Height * escalaVisual
			rectProyDest.Left = pxb - wDraw / 2
			rectProyDest.Top = pyb - hDraw / 2
			rectProyDest.Right = pxb + wDraw / 2
			rectProyDest.Bottom = pyb + hDraw / 2
			cvs.DrawBitmap(bmpProy, Null, rectProyDest)

		Else
			' Fallback procedural mientras se integran los sprites de las armas elementales
			Dim col As Int
			Dim colAura As Int
			Select Case elem
				Case "HIELO"
					col     = Colors.RGB(60, 220, 255)
					colAura = Colors.ARGB(140, 20, 160, 255)
				Case "FUEGO"
					col     = Colors.RGB(255, 90, 20)
					colAura = Colors.ARGB(140, 255, 50, 0)
				Case "RAYO"
					col     = Colors.RGB(255, 235, 40)
					colAura = Colors.ARGB(150, 255, 200, 0)
				Case "VAPOR_TERMICO"
					col     = Colors.RGB(220, 120, 255)
					colAura = Colors.ARGB(160, 180, 50, 255)
				Case "PLASMA_NOVA"
					col     = Colors.RGB(255, 160, 20)
					colAura = Colors.ARGB(160, 255, 100, 0)
				Case "SUPERCONDUCTOR"
					col     = Colors.RGB(120, 255, 255)
					colAura = Colors.ARGB(160, 0, 255, 220)
				Case Else
					col     = Colors.Yellow
					colAura = Colors.ARGB(90, 255, 255, 0)
			End Select

			cvs.DrawCircle(pxb, pyb, radio * 1.35, colAura, True, 0)
			If esCritico Then
				cvs.DrawCircle(pxb, pyb, radio * 1.65, Colors.ARGB(190, 255, 215, 0), True, 0)
				cvs.DrawCircle(pxb, pyb, radio * 1.65, Colors.RGB(255, 190, 0), False, 2dip)
			End If
			If esPerforante Then
				cvs.DrawCircle(pxb, pyb, radio * 1.25, Colors.ARGB(130, 180, 255, 255), True, 0)
			End If

			cvs.DrawCircle(pxb, pyb, radio,        col,           True, 0)
			cvs.DrawCircle(pxb, pyb, radio * 0.45, Colors.White,  True, 0)

			If elem = "HIELO" Then
				cvs.DrawLine(pxb - radio * 0.7, pyb, pxb + radio * 0.7, pyb, Colors.White, 1.5dip)
				cvs.DrawLine(pxb, pyb - radio * 0.7, pxb, pyb + radio * 0.7, Colors.White, 1.5dip)
			Else If elem = "FUEGO" Or elem = "PLASMA_NOVA" Then
				cvs.DrawCircle(pxb, pyb, radio * 0.25, Colors.Yellow, True, 0)
			Else If elem = "RAYO" Or elem = "SUPERCONDUCTOR" Then
				cvs.DrawLine(pxb - radio * 0.6, pyb - radio * 0.6, pxb + radio * 0.6, pyb + radio * 0.6, Colors.White, 1.5dip)
			Else If elem = "VAPOR_TERMICO" Then
				cvs.DrawCircle(pxb, pyb, radio * 0.8, Colors.ARGB(120, 255, 255, 255), True, 0)
			End If
		End If
	Next

	' Dibujar impactos activos de proyectiles
	DibujarImpactosProyectiles(camX)
End Sub

' ============================================================
' PROYECTILES ENEMIGOS — diferenciados por tipo de origen
' ============================================================
Public Sub DibujarProyectilesEnemigos(proyectilesEnemigos As List, camX As Float)
	' No renderizar proyectiles enemigos durante la entrada/aparicion del jugador
	If jugador.IsInitialized Then
		If jugador.GetIsAparicion Then Return
	End If
	For Each pEn As Map In proyectilesEnemigos
		Dim pxe As Float = pEn.Get("x") - camX
		Dim pye As Float = pEn.Get("y")

		Dim esMisil As Boolean = False
		If pEn.ContainsKey("esMisil") Then
			esMisil = pEn.Get("esMisil")
		Else If pEn.ContainsKey("tipo") Then
			Dim tObj As Object = pEn.Get("tipo")
			If tObj = "misil" Or tObj = 2 Or tObj = 16 Then esMisil = True
		End If

		If esMisil And imgHeadGunnerRed.IsInitialized Then
			Dim vxMisil As Float = 1.0
			If pEn.ContainsKey("velX") Then
				vxMisil = pEn.Get("velX")
			Else If pEn.ContainsKey("vx") Then
				vxMisil = pEn.Get("vx")
			End If

			Dim rSrcM As Rect = rSrcMisil
			Dim bmpM As Bitmap = imgHeadGunnerRed
			If vxMisil < 0 Then
				If imgHeadGunnerRedFlipped <> Null Then
					If imgHeadGunnerRedFlipped.IsInitialized Then
						bmpM = imgHeadGunnerRedFlipped
						rSrcM = rSrcMisilFlipped
					End If
				End If
			End If

			rDstMisilEnemigo.Left = pxe - 10.5dip
			rDstMisilEnemigo.Top = pye - 2.5dip
			rDstMisilEnemigo.Right = pxe + 10.5dip
			rDstMisilEnemigo.Bottom = pye + 2.5dip
			cvs.DrawBitmap(bmpM, rSrcM, rDstMisilEnemigo)

			' Estela de humo gris detras del misil
			Dim smokeX As Float = IIf(vxMisil < 0, pxe + 12dip, pxe - 12dip)
			cvs.DrawCircle(smokeX, pye, 3dip, Colors.ARGB(160, 90, 90, 90), True, 0)
			cvs.DrawCircle(smokeX, pye, 1.8dip, Colors.ARGB(200, 160, 160, 160), True, 0)
		Else If pEn.Get("rastrero") = True Then
			' Bala rastrera de Goliath: rectangulo naranja a ras del suelo
			rDstMisilEnemigo.Left = pxe - 10dip
			rDstMisilEnemigo.Top = pye - 5dip
			rDstMisilEnemigo.Right = pxe + 10dip
			rDstMisilEnemigo.Bottom = pye + 5dip
			cvs.DrawRect(rDstMisilEnemigo, Colors.RGB(255, 128, 0), True, 0)
		Else
			' Disparo de Buitre: circulo morado con nucleo blanco
			cvs.DrawCircle(pxe, pye, 7dip, Colors.RGB(180, 80, 220), True, 0)
			cvs.DrawCircle(pxe, pye, 3dip, Colors.White, True, 0)
		End If
	Next
End Sub

' ============================================================
' PARTÍCULAS — explosión de muerte y chispas de impacto
' Llamar Update cada tick y Draw justo antes del HUD
' ============================================================
Public Sub ActualizarParticulas
	particulas.Update
End Sub

Public Sub DibujarParticulas(camX As Float)
	particulas.Draw(cvs, camX)
End Sub

Public Sub CrearImpacto(x As Float, y As Float, color As Int)
	particulas.CrearImpacto(x, y, color)
	RegistrarImpactoProyectil(x, y, 0)
End Sub


Public Sub MuerteCompletada As Boolean
	Return particulas.HayParticulasActivas ==False
End Sub
' ============================================================
' EXPLOSIONES de enemigos al morir (la que ya tenías)
' ============================================================
Public Sub DibujarExplosiones(explosiones As List, camX As Float)
	For Each exp As Map In explosiones
		Dim ex    As Float = exp.Get("x") - camX
		Dim ey    As Float = exp.Get("y")
		Dim t     As Int   = exp.Get("timer")
		Dim radio As Float = (15 - t) * 3dip + 5dip
		cvs.DrawCircle(ex, ey, radio, Colors.RGB(255, 100, 0), True, 0)

		' Fragmentos metalicos parabolicos de destruccion para mecanoide
		If imgEarthCommander.IsInitialized Then
			Dim tipoExp As Int = 0
			If exp.ContainsKey("tipo") Then tipoExp = exp.Get("tipo")
			If tipoExp = TIPO_EARTH_COMMANDER Or tipoExp = 15 Or tipoExp = 104 Then
				Dim tProg As Float = 15 - t
				Dim vx1 As Float = -3.2dip * tProg : Dim vy1 As Float = -3.8dip * tProg + 0.35dip * tProg * tProg
				Dim vx2 As Float =  3.2dip * tProg : Dim vy2 As Float = -3.8dip * tProg + 0.35dip * tProg * tProg
				Dim vx3 As Float = -1.8dip * tProg : Dim vy3 As Float = -2.2dip * tProg + 0.35dip * tProg * tProg
				Dim vx4 As Float =  1.8dip * tProg : Dim vy4 As Float = -2.2dip * tProg + 0.35dip * tProg * tProg

				rDstCommanderFrag.Left = ex + vx1 : rDstCommanderFrag.Top = ey + vy1
				rDstCommanderFrag.Right = rDstCommanderFrag.Left + 12dip : rDstCommanderFrag.Bottom = rDstCommanderFrag.Top + 14dip
				cvs.DrawBitmap(imgEarthCommander, rCommanderFrags(0), rDstCommanderFrag)

				rDstCommanderFrag.Left = ex + vx2 : rDstCommanderFrag.Top = ey + vy2
				rDstCommanderFrag.Right = rDstCommanderFrag.Left + 12dip : rDstCommanderFrag.Bottom = rDstCommanderFrag.Top + 14dip
				cvs.DrawBitmap(imgEarthCommander, rCommanderFrags(1), rDstCommanderFrag)

				rDstCommanderFrag.Left = ex + vx3 : rDstCommanderFrag.Top = ey + vy3
				rDstCommanderFrag.Right = rDstCommanderFrag.Left + 11dip : rDstCommanderFrag.Bottom = rDstCommanderFrag.Top + 14dip
				cvs.DrawBitmap(imgEarthCommander, rCommanderFrags(2), rDstCommanderFrag)

				rDstCommanderFrag.Left = ex + vx4 : rDstCommanderFrag.Top = ey + vy4
				rDstCommanderFrag.Right = rDstCommanderFrag.Left + 10dip : rDstCommanderFrag.Bottom = rDstCommanderFrag.Top + 14dip
				cvs.DrawBitmap(imgEarthCommander, rCommanderFrags(3), rDstCommanderFrag)
			End If
		End If
	Next
End Sub

' ============================================================
' HUD
' ============================================================
' ============================================================
' HUD — vida, joystick visual y puntaje estilo Mega Man X
' ============================================================
Private Sub FormatearScore(score As Int) As String
	Dim s As String = score
	Do While s.Length < 7
		s = "0" & s
	Loop
	Return s
End Sub

Public Sub DibujarHUD(vidaX As Int, puntuacion As Int, panelJoystick As Panel, _
                       joyCentroX As Float, joyCentroY As Float, _
                       joyRadio As Float, joyDrawX As Float, joyDrawY As Float, _
                       anchoPantalla As Float, seccionActual As Int, seccionesTotal As Int, esBoss As Boolean)

	' ── BARRA DE VIDA ──
	Dim HP_MAX As Int = 20 + Starter.vidaMaxBonus + Starter.permBonusHP
	Dim capAlto As Int = 18dip
	Dim sep As Int = 2dip
	Dim startX As Float = 20dip
	Dim startY As Float = 12dip
	Dim maxBarWidth As Float = Min(220dip, anchoPantalla * 0.35)
	Dim capAncho As Float = Max(4dip, Min(8dip, (maxBarWidth - (HP_MAX * sep)) / HP_MAX))

	Dim i As Int
	For i = 0 To HP_MAX - 1
		Dim cx As Float = startX + i * (capAncho + sep)

		Dim rCap As Rect
		rCap.Initialize(cx, startY, cx + capAncho, startY + capAlto)

		cvs.DrawRect(rCap, Colors.ARGB(180, 60, 60, 60), True, 0)

		If i < vidaX Then
			cvs.DrawRect(rCap, Colors.Cyan, True, 0)
		End If

		cvs.DrawRect(rCap, Colors.White, False, 1)
	Next

	' ── BARRA DE ENERGÍA GIGA ATTACK ──
	Dim gigaY As Float = startY + capAlto + 8dip
	Dim gigaW As Float = 135dip
	Dim gigaH As Float = 6.5dip
	Dim rGigaBg As Rect
	rGigaBg.Initialize(startX, gigaY, startX + gigaW, gigaY + gigaH)
	cvs.DrawRect(rGigaBg, Colors.ARGB(190, 15, 18, 28), True, 0)
	cvs.DrawRect(rGigaBg, Colors.ARGB(140, 100, 115, 150), False, 1dip)

	Dim pctGiga As Float = Min(1.0, Starter.energiaGiga / Starter.energiaGigaMax)
	If pctGiga > 0 Then
		Dim rGigaFill As Rect
		rGigaFill.Initialize(startX + 1dip, gigaY + 1dip, startX + 1dip + (gigaW - 2dip) * pctGiga, gigaY + gigaH - 1dip)
		Dim colGiga As Int = IIf(pctGiga >= 1.0, Colors.RGB(255, 215, 20), Colors.RGB(255, 130, 20))
		cvs.DrawRect(rGigaFill, colGiga, True, 0)
	End If

	Dim txtGiga As String = "GIGA " & Round(pctGiga * 100) & "%"
	If pctGiga >= 1.0 Then txtGiga = "GIGA READY"
	Dim colTxtGiga As Int = IIf(pctGiga >= 1.0, Colors.RGB(255, 235, 80), Colors.ARGB(180, 180, 195, 210))
	cvs.DrawText(txtGiga, startX + gigaW + 6dip, gigaY + 6.0dip, Typeface.DEFAULT_BOLD, 7.5, colTxtGiga, "LEFT")

	' ── PUNTAJE ──
	Dim textoScore As String = "SCORE " & FormatearScore(puntuacion)

	Dim rFondoScore As Rect
	rFondoScore.Initialize( _
        anchoPantalla - 180dip, _
        10dip, _
        anchoPantalla - 10dip, _
        40dip)

	cvs.DrawRect(rFondoScore, Colors.ARGB(160, 0, 0, 0), True, 0)

	cvs.DrawText( _
        textoScore, _
        anchoPantalla - 170dip, _
        30dip, _
        Typeface.DEFAULT_BOLD, _
        16, _
        Colors.Yellow, _
        "LEFT")

	' ── BOTÓN DE PAUSA (HUD) ──
	Dim pausaW As Float = 80dip
	Dim pausaH As Float = 28dip
	btnPausaL = anchoPantalla / 2 - pausaW / 2
	btnPausaR = btnPausaL + pausaW
	btnPausaT = 11dip
	btnPausaB = btnPausaT + pausaH

	Dim rPausa As Rect
	rPausa.Initialize(btnPausaL, btnPausaT, btnPausaR, btnPausaB)
	cvs.DrawRect(rPausa, Colors.ARGB(180, 6, 12, 26), True, 0)
	cvs.DrawRect(rPausa, Colors.ARGB(210, 0, 210, 255), False, 1.5dip)
	cvs.DrawText("❚❚ PAUSA", anchoPantalla / 2, btnPausaT + 19dip, Typeface.DEFAULT_BOLD, 10.5, Colors.Cyan, "CENTER")

	' ── JOYSTICK VISUAL ──
	Dim joyAbsX As Float = panelJoystick.Left + joyCentroX
	Dim joyAbsY As Float = panelJoystick.Top + joyCentroY

	cvs.DrawCircle(joyAbsX, joyAbsY, joyRadio, Colors.DarkGray, False, 2dip)
	cvs.DrawCircle(joyAbsX + joyDrawX, joyAbsY + joyDrawY, 15dip, Colors.White, True, 0)

End Sub
' ============================================================
' DibujarControles — representación visual de Salto/Disparo/Dash/Giga
' ============================================================
Public Sub DibujarControles(botonSalto As Panel, panelDisparo As Panel, panelDash As Panel, panelGiga As Panel)

	' Dibuja EXCLUSIVAMENTE el botón GIGA (Salto, Disparo y Dash son gestionados por el Layout)
	If panelGiga <> Null And panelGiga.IsInitialized Then
		Dim listo As Boolean = (Starter.energiaGiga >= Starter.energiaGigaMax)
		Dim colGigaBtn As Int = IIf(listo, Colors.ARGB(150, 240, 175, 30), Colors.ARGB(75, 45, 55, 75))
		DibujarBotonCircular(panelGiga, colGigaBtn, "GIGA")
	End If

End Sub

' ============================================================
' Dibuja un botón circular semitransparente con etiqueta,
' centrado exactamente sobre el área táctil del Panel recibido
' ============================================================
Private Sub DibujarBotonCircular(panel As Panel, colorRelleno As Int, etiqueta As String)

	Dim centroX As Float = panel.Left + panel.Width / 2
	Dim centroY As Float = panel.Top + panel.Height / 2
	Dim radio   As Float = Min(panel.Width, panel.Height) / 2 * 0.85

	' Fondo circular translúcido
	cvs.DrawCircle(centroX, centroY, radio, colorRelleno, True, 0)
	' Borde circular translúcido
	cvs.DrawCircle(centroX, centroY, radio, Colors.ARGB(130, 255, 255, 255), False, 1.5dip)
	' Texto centrado
	cvs.DrawText(etiqueta, centroX, centroY + 5dip, Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")

End Sub
'---------------------'
' ============================================================
' ReiniciarEstadoMuerte — llamar desde ActJuego.ReiniciarJuego
' Permite que la próxima muerte vuelva a disparar la explosión
' ============================================================
Public Sub ReiniciarEstadoMuerte
	explosionMuerteDisparada = False
	'particulas.LimpiarTodo'
End Sub

' ============================================================
' DibujarGameOver — overlay dibujado SOBRE el canvas del juego
' No requiere botones en el Designer — se dibujan aquí
' Las posiciones quedan guardadas en goRein* y goSalir*
' para que ActJuego las lea con los getters de abajo
' ============================================================
Public Sub DibujarGameOver(anchoPantalla As Float, altoPantalla As Float, tick As Int)

	' Fondo oscuro semitransparente
	Dim rFondo As Rect
	rFondo.Initialize(0, 0, anchoPantalla, altoPantalla)
	cvs.DrawRect(rFondo, Colors.ARGB(170, 0, 0, 0), True, 0)

	' GAME OVER con tamaño pulsante
	Dim pulso As Float = 22 + (tick Mod 60) / 4.0
	' Sombra
	cvs.DrawText("GAME OVER", anchoPantalla / 2 + 2, altoPantalla * 0.32 + 2, _
                 Typeface.DEFAULT_BOLD, pulso, Colors.ARGB(130, 0, 0, 0), "CENTER")
	' Texto principal
	cvs.DrawText("GAME OVER", anchoPantalla / 2, altoPantalla * 0.32, _
                 Typeface.DEFAULT_BOLD, pulso, Colors.RGB(220, 50, 50), "CENTER")

	' Dimensiones de los botones
	Dim btnW As Float = anchoPantalla * 0.35
	Dim btnH As Float = altoPantalla  * 0.16
	Dim btnY As Float = altoPantalla  * 0.65

	' ── Botón REINTENTAR (izquierda, zona del joystick) ──
	goReinL = anchoPantalla * 0.05
	goReinR = goReinL + btnW
	goReinT = btnY
	goReinB = btnY + btnH

	Dim rRein As Rect
	rRein.Initialize(goReinL, goReinT, goReinR, goReinB)
	cvs.DrawRect(rRein, Colors.RGB(20, 100, 200), True, 0)
	cvs.DrawRect(rRein, Colors.Cyan, False, 2dip)
	cvs.DrawText("REINTENTAR", (goReinL + goReinR) / 2, goReinT + btnH * 0.62, _
                 Typeface.DEFAULT_BOLD, 14, Colors.White, "CENTER")

	' ── Botón SALIR (derecha, zona de acción) ──
	goSalirL = anchoPantalla * 0.60
	goSalirR = goSalirL + btnW
	goSalirT = btnY
	goSalirB = btnY + btnH

	Dim rSalir As Rect
	rSalir.Initialize(goSalirL, goSalirT, goSalirR, goSalirB)
	cvs.DrawRect(rSalir, Colors.RGB(120, 20, 20), True, 0)
	cvs.DrawRect(rSalir, Colors.RGB(255, 80, 80), False, 2dip)
	cvs.DrawText("SALIR", (goSalirL + goSalirR) / 2, goSalirT + btnH * 0.62, _
                 Typeface.DEFAULT_BOLD, 14, Colors.White, "CENTER")

	' Instrucción
	cvs.DrawText("Toca una opcion", anchoPantalla / 2, altoPantalla * 0.87, _
                 Typeface.DEFAULT, 11, Colors.Gray, "CENTER")
End Sub

' ── Getters para que ActJuego lea posiciones de botones ──
Public Sub GetGOReinL As Float
	Return goReinL
End Sub
Public Sub GetGOReinR As Float
	Return goReinR
End Sub
Public Sub GetGOReinT As Float
	Return goReinT
End Sub
Public Sub GetGOReinB As Float
	Return goReinB
End Sub
Public Sub GetGOSalirL As Float
	Return goSalirL
End Sub
Public Sub GetGOSalirR As Float
	Return goSalirR
End Sub
Public Sub GetGOSalirT As Float
	Return goSalirT
End Sub
Public Sub GetGOSalirB As Float
	Return goSalirB
End Sub

' ============================================================
' DibujarVictoria — pantalla de victoria al superar el Nivel 10
' Muestra estadísticas finales del Run con estética cibernética
' ============================================================
Public Sub DibujarVictoria(anchoPantalla As Float, altoPantalla As Float, _
                           usuario As String, vidaFinal As Int, scoreFinal As Int, tick As Int)

	' Overlay semitransparente oscuro
	Dim rFondo As Rect
	rFondo.Initialize(0, 0, anchoPantalla, altoPantalla)
	cvs.DrawRect(rFondo, Colors.ARGB(215, 4, 10, 26), True, 0)

	' Marco central de victoria
	Dim modW As Float = anchoPantalla * 0.72
	Dim modH As Float = altoPantalla  * 0.82
	Dim modX As Float = (anchoPantalla - modW) / 2
	Dim modY As Float = (altoPantalla  - modH) / 2

	' Sombra y caja
	Dim rSom As Rect : rSom.Initialize(modX + 5dip, modY + 5dip, modX + modW + 5dip, modY + modH + 5dip)
	cvs.DrawRect(rSom, Colors.ARGB(140, 0, 0, 0), True, 0)
	Dim rCaja As Rect : rCaja.Initialize(modX, modY, modX + modW, modY + modH)
	cvs.DrawRect(rCaja, Colors.RGB(10, 16, 36), True, 0)

	' Pulso dorado perimetral
	Dim pulsoG As Int = 180 + Round(Sin(tick * 0.08) * 60)
	cvs.DrawRect(rCaja, Colors.ARGB(pulsoG, 255, 215, 0), False, 2.5dip)

	' Brackets en esquinas
	Dim ck As Float = 18dip
	Dim cDorado As Int = Colors.RGB(255, 215, 0)
	cvs.DrawLine(modX,        modY,         modX + ck,    modY,         cDorado, 3dip)
	cvs.DrawLine(modX,        modY,         modX,         modY + ck,    cDorado, 3dip)
	cvs.DrawLine(modX + modW, modY,         modX + modW - ck, modY,     cDorado, 3dip)
	cvs.DrawLine(modX + modW, modY,         modX + modW,  modY + ck,    cDorado, 3dip)
	cvs.DrawLine(modX,        modY + modH,  modX + ck,    modY + modH,  cDorado, 3dip)
	cvs.DrawLine(modX,        modY + modH,  modX,         modY + modH - ck, cDorado, 3dip)
	cvs.DrawLine(modX + modW, modY + modH,  modX + modW - ck, modY + modH, cDorado, 3dip)
	cvs.DrawLine(modX + modW, modY + modH,  modX + modW,  modY + modH - ck, cDorado, 3dip)

	' Título "MISSION ACCOMPLISHED"
	Dim txtTit As String = "MISSION ACCOMPLISHED"
	cvs.DrawText(txtTit, anchoPantalla / 2 + 1dip, modY + 28dip + 1dip, Typeface.DEFAULT_BOLD, 18, Colors.BLACK, "CENTER")
	cvs.DrawText(txtTit, anchoPantalla / 2, modY + 28dip, Typeface.DEFAULT_BOLD, 18, cDorado, "CENTER")

	' Subtítulo
	cvs.DrawText("SIGMA DERROTADO - LA TIERRA ESTA A SALVO", anchoPantalla / 2, modY + 45dip, _
                 Typeface.DEFAULT_BOLD, 10, Colors.RGB(100, 230, 255), "CENTER")

	' Línea divisoria
	cvs.DrawLine(modX + 20dip, modY + 52dip, modX + modW - 20dip, modY + 52dip, Colors.ARGB(100, 255, 215, 0), 1.5dip)

	' Sprite de Mega Man en pose de victoria animándose junto a las estadísticas
	If animVictoria <> Null Then
		If animVictoria.IsInitialized Then
			animVictoria.Update
			Dim vW As Float = 44dip
			Dim vH As Float = 56dip
			rVicModal.Left = modX + modW - vW - 16dip
			rVicModal.Top = modY + 68dip
			rVicModal.Right = rVicModal.Left + vW
			rVicModal.Bottom = rVicModal.Top + vH
			animVictoria.Draw(cvs, rVicModal, False)
		End If
	End If

	' Desglose de estadísticas
	Dim startStatsY As Float = modY + 70dip
	Dim stepY As Float = 20dip

	cvs.DrawText("CAZADOR: " & usuario, anchoPantalla / 2, startStatsY, _
                 Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")
	cvs.DrawText("RANGO DE MISION: CLASE S (10/10 NIVELES)", anchoPantalla / 2, startStatsY + stepY, _
                 Typeface.DEFAULT_BOLD, 11, Colors.RGB(255, 235, 80), "CENTER")
	cvs.DrawText("INTEGRIDAD DE X: " & vidaFinal & " HP RESTANTES", anchoPantalla / 2, startStatsY + stepY * 2, _
                 Typeface.DEFAULT_BOLD, 11, Colors.RGB(80, 240, 120), "CENTER")
	cvs.DrawText("BONIFICACION DE VICTORIA: +5,000 PTS", anchoPantalla / 2, startStatsY + stepY * 3, _
                 Typeface.DEFAULT_BOLD, 11, Colors.RGB(120, 200, 255), "CENTER")
	cvs.DrawText("PUNTUACION FINAL: " & FormatearScore(scoreFinal), anchoPantalla / 2, startStatsY + stepY * 4 + 4dip, _
                 Typeface.DEFAULT_BOLD, 14, Colors.RGB(255, 215, 0), "CENTER")

	' Botón "REGISTRAR Y VER RANKING"
	Dim btnW As Float = modW * 0.70
	Dim btnH As Float = 36dip
	btnVicContinuarL = anchoPantalla / 2 - btnW / 2
	btnVicContinuarR = btnVicContinuarL + btnW
	btnVicContinuarT = modY + modH - 46dip
	btnVicContinuarB = btnVicContinuarT + btnH

	Dim rBtn As Rect : rBtn.Initialize(btnVicContinuarL, btnVicContinuarT, btnVicContinuarR, btnVicContinuarB)
	cvs.DrawRect(rBtn, Colors.RGB(20, 110, 220), True, 0)
	cvs.DrawRect(rBtn, Colors.RGB(120, 230, 255), False, 2dip)
	cvs.DrawText("VER RANKING GLOBAL", anchoPantalla / 2, btnVicContinuarT + btnH * 0.66, _
                 Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")
End Sub

Public Sub GetBtnVicContinuarL As Float
	Return btnVicContinuarL
End Sub
Public Sub GetBtnVicContinuarR As Float
	Return btnVicContinuarR
End Sub
Public Sub GetBtnVicContinuarT As Float
	Return btnVicContinuarT
End Sub
Public Sub GetBtnVicContinuarB As Float
	Return btnVicContinuarB
End Sub
' ============================================================
' DibujarFlechaAvance — aparece cuando la sección está limpia
' 3 chevrones animados que "corren" hacia la derecha
' Se llama desde Renderizar solo cuando HayEnemigos = False
' ============================================================
Public Sub DibujarFlechaAvance(anchoPantalla As Float, altoPantalla As Float, tick As Int)
	' Alerta de avance obsoleta desactivada para modo mapa continuo
End Sub
' ============================================================
'  BOSS — cuerpo + HUD + proyectiles
' ============================================================
Public Sub DibujarBoss(boss As ClaseBoss, camX As Float, tick As Int)
	If boss.activo==False Then Return
	If boss.invisible   Then Return   ' PHANTOM durante teleporte

	Dim sx As Float = boss.mundoX - camX
	Dim sy As Float = boss.mundoY

	' Aura de telegraphing cuando va a atacar
	If boss.atacando And boss.vivo Then
		Dim auraA As Int = 55 + (tick Mod 20) * 9
		cvs.DrawCircle(sx + boss.BW/2, sy + boss.BH/2, boss.BH * 0.55, _
                       Colors.ARGB(auraA, 255, 200, 50), True, 0)
	End If

	' Parpadeo al morir
	If  boss.vivo==False Then
		If (boss.GetTimerMuerte Mod 8) < 4 Then
			DibujarCuerpoBoss(boss, sx, sy, tick)
		End If
	Else
		DibujarCuerpoBoss(boss, sx, sy, tick)
	End If

	DibujarBarraBoss(boss)
End Sub

Private Sub DibujarCuerpoBoss(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	Select Case boss.tipo
		Case boss.TIPO_TUTORIAL_BOSS : DibujarColossus(boss, sx, sy, tick)
		Case boss.TIPO_DINOREX, boss.TIPO_CRUSHER : DibujarDinorex(boss, sx, sy, tick)
		Case boss.TIPO_PHANTOM       : DibujarPhantom(boss, sx, sy, tick)
		Case boss.TIPO_TITAN         : DibujarTitan(boss, sx, sy, tick)
		Case boss.TIPO_SIGMA         : DibujarSigma(boss, sx, sy, tick)
	End Select
End Sub

Private Sub DibujarColossus(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	Dim w As Float = boss.BW : Dim h As Float = boss.BH
	Dim rB As Rect : rB.Initialize(sx, sy, sx + w, sy + h)

	Dim dibujadoColossus As Boolean = False
	If boss.miraDerecha Then
		If imgColossusParadoDer.IsInitialized Then
			cvs.DrawBitmap(imgColossusParadoDer, Null, rB)
			dibujadoColossus = True
		End If
	Else
		If imgColossusParado.IsInitialized Then
			cvs.DrawBitmap(imgColossusParado, Null, rB)
			dibujadoColossus = True
		End If
	End If
	If dibujadoColossus Then

		' Destello de sobrecalentamiento / vulnerable
		If boss.vulnerable And (tick Mod 6) < 3 Then
			cvs.DrawRect(rB, Colors.ARGB(120, 255, 60, 60), True, 0)
		End If

		' Sobrecarga térmica en fase 2 (núcleo de plasma rojo)
		If boss.fase2Activa Then
			Dim pulsoFa2 As Int = 50 + Round(Sin(tick * 0.25) * 35)
			cvs.DrawCircle(sx + w * 0.50, sy + h * 0.48, h * 0.25, Colors.ARGB(pulsoFa2, 255, 40, 0), True, 0)
		End If

		' Destello en la boca del cañón al atacar
		If boss.atacando Then
			Dim muzzleX As Float = IIf(boss.miraDerecha, sx + w * 0.95, sx + w * 0.05)
			Dim muzzleY As Float = sy + h * 0.25
			cvs.DrawCircle(muzzleX, muzzleY, 14dip, Colors.ARGB(220, 255, 230, 50), True, 0)
			cvs.DrawCircle(muzzleX, muzzleY, 7dip, Colors.White, True, 0)
		End If
	Else
		' Fallback procedural de seguridad
		' 1. Orugas / base mecánica inferior
	Dim rTreads As Rect
	rTreads.Initialize(sx + w * 0.10, sy + h * 0.72, sx + w * 0.90, sy + h)
	cvs.DrawRect(rTreads, Colors.RGB(35, 40, 50), True, 0)
	cvs.DrawRect(rTreads, Colors.RGB(70, 75, 90), False, 2dip)

	' Ruedas dentadas de la oruga
	Dim wr As Int
	For wr = 0 To 3
		Dim rx As Float = sx + w * 0.22 + wr * (w * 0.18)
		cvs.DrawCircle(rx, sy + h * 0.86, h * 0.08, Colors.RGB(20, 22, 28), True, 0)
		cvs.DrawCircle(rx, sy + h * 0.86, h * 0.04, Colors.RGB(100, 110, 130), True, 0)
	Next

	' 2. Torso blindado principal (Gris titanio con placas reforzadas)
	Dim rTorso As Rect
	rTorso.Initialize(sx + w * 0.15, sy + h * 0.28, sx + w * 0.85, sy + h * 0.74)
	Dim colPlacas As Int = Colors.RGB(55, 65, 80)
	If boss.vulnerable And (tick Mod 6) < 3 Then
		colPlacas = Colors.RGB(180, 80, 80)   ' Destello de sobrecalentamiento / vulnerable
	End If
	cvs.DrawRect(rTorso, colPlacas, True, 0)
	cvs.DrawRect(rTorso, Colors.RGB(120, 140, 170), False, 2.5dip)

	' Franjas de peligro industrial frontal
	Dim rHazard As Rect
	rHazard.Initialize(sx + w * 0.25, sy + h * 0.65, sx + w * 0.75, sy + h * 0.71)
	cvs.DrawRect(rHazard, Colors.RGB(240, 180, 0), True, 0)
	cvs.DrawLine(sx + w * 0.35, sy + h * 0.65, sx + w * 0.40, sy + h * 0.71, Colors.Black, 2dip)
	cvs.DrawLine(sx + w * 0.50, sy + h * 0.65, sx + w * 0.55, sy + h * 0.71, Colors.Black, 2dip)
	cvs.DrawLine(sx + w * 0.65, sy + h * 0.65, sx + w * 0.70, sy + h * 0.71, Colors.Black, 2dip)

	' 3. Reactor de Plasma Central / Núcleo
	Dim coreRadio As Float = h * 0.10
	Dim coreY As Float = sy + h * 0.48
	Dim coreX As Float = sx + w * 0.50
	Dim pulsoCore As Int = 180 + Round(Sin(tick * 0.2) * 75)
	Dim colCore As Int = Colors.ARGB(pulsoCore, 0, 240, 255)
	If boss.fase2Activa Then
		colCore = Colors.ARGB(pulsoCore, 255, 60, 20)   ' Rojo sobrecarga en fase 2
	End If
	cvs.DrawCircle(coreX, coreY, coreRadio, colCore, True, 0)
	cvs.DrawCircle(coreX, coreY, coreRadio * 0.5, Colors.White, True, 0)
	cvs.DrawCircle(coreX, coreY, coreRadio + 2dip, Colors.RGB(180, 200, 230), False, 2dip)

	' 4. Cabeza y Visor Óptico Cíclope
	Dim rHead As Rect
	rHead.Initialize(sx + w * 0.32, sy + h * 0.08, sx + w * 0.68, sy + h * 0.28)
	cvs.DrawRect(rHead, Colors.RGB(40, 48, 62), True, 0)
	cvs.DrawRect(rHead, Colors.RGB(100, 120, 150), False, 2dip)

	' Visor horizontal rojo carmesí
	Dim rVisor As Rect
	Dim visorOffset As Float = IIf(boss.miraDerecha, w * 0.06, -w * 0.06)
	rVisor.Initialize(sx + w * 0.38 + visorOffset, sy + h * 0.16, sx + w * 0.62 + visorOffset, sy + h * 0.22)
	cvs.DrawRect(rVisor, Colors.RGB(255, 30, 40), True, 0)
	cvs.DrawCircle(sx + w * 0.50 + visorOffset, sy + h * 0.19, 4dip, Colors.White, True, 0)

	' 5. Cañón de hombro masivo (orientado hacia el jugador)
	Dim canonX1 As Float = IIf(boss.miraDerecha, sx + w * 0.65, sx - w * 0.05)
	Dim canonX2 As Float = IIf(boss.miraDerecha, sx + w * 1.05, sx + w * 0.35)
	Dim rCanon As Rect
	rCanon.Initialize(canonX1, sy + h * 0.22, canonX2, sy + h * 0.36)
	cvs.DrawRect(rCanon, Colors.RGB(30, 35, 45), True, 0)
	cvs.DrawRect(rCanon, Colors.RGB(90, 105, 130), False, 2dip)

	' Destello en la boca del cañón al atacar
	If boss.atacando Then
		Dim muzzleX As Float = IIf(boss.miraDerecha, canonX2, canonX1)
		cvs.DrawCircle(muzzleX, sy + h * 0.29, 12dip, Colors.ARGB(220, 255, 230, 50), True, 0)
		cvs.DrawCircle(muzzleX, sy + h * 0.29, 6dip, Colors.White, True, 0)
	End If
	End If
End Sub

Private Sub DibujarDinorex(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	If imgDinorexSheet = Null Then
		DibujarCrusher(boss, sx, sy, tick)
		Return
	End If
	If imgDinorexSheet.IsInitialized = False Then
		DibujarCrusher(boss, sx, sy, tick)
		Return
	End If

	' Dimensiones y anclaje al suelo de Dinorex
	Dim centroX As Float = sx + boss.BW * 0.5
	Dim sueloY  As Float = sy + boss.BH

	' Determinación del cuadro de animación según la FSM del jefe
	Dim sL As Int = 0 : Dim sT As Int = 0 : Dim sR As Int = 0 : Dim sB As Int = 0
	Dim fIdx As Int = 0

	If boss.vivo = False Or boss.estadoActual = 7 Then
		' Pose de impacto / derrota (agachado, Fila 6 Frame 3)
		sL = 476 : sT = 717 : sR = 584 : sB = 799
	Else If boss.vulnerable Or boss.estadoActual = 5 Then
		' Estado vulnerable (recuperándose agachado tras salto o embestida)
		sL = 476 : sT = 717 : sR = 584 : sB = 799
	Else If boss.estadoActual = 2 Or boss.estadoActual = 10 Then
		' En el aire (Salto S_ATQ1 o S_SALTO_STOMP): Vuelo propulsado por cola (Fila 0, 5 frames)
		fIdx = (tick / 5) Mod 5
		Select Case fIdx
			Case 0 : sL = 129 : sT = 9  : sR = 239 : sB = 137
			Case 1 : sL = 246 : sT = 10 : sR = 357 : sB = 137
			Case 2 : sL = 358 : sT = 4  : sR = 468 : sB = 137
			Case 3 : sL = 477 : sT = 3  : sR = 588 : sB = 130
			Case Else : sL = 601 : sT = 7  : sR = 680 : sB = 134
		End Select
		' Efecto de llamarada vertical del propulsor de la cola hacia abajo
		Dim tailJetX As Float = IIf(boss.miraDerecha, centroX - 35dip, centroX + 35dip)
		Dim tailJetY As Float = sueloY - 8dip
		cvs.DrawCircle(tailJetX, tailJetY, 13dip, Colors.ARGB(220, 255, 190, 30), True, 0)
		cvs.DrawCircle(tailJetX, tailJetY + 6dip, 8dip, Colors.ARGB(190, 255, 60, 0), True, 0)
	Else If boss.estadoActual = 9 Then
		' Embestida ígnea / Flame Dash (Fila 5, 5 frames)
		fIdx = (tick / 4) Mod 5
		Select Case fIdx
			Case 0 : sL = 22  : sT = 570 : sR = 189 : sB = 680
			Case 1 : sL = 198 : sT = 573 : sR = 370 : sB = 683
			Case 2 : sL = 373 : sT = 574 : sR = 500 : sB = 684
			Case 3 : sL = 515 : sT = 577 : sR = 642 : sB = 687
			Case Else : sL = 656 : sT = 579 : sR = 783 : sB = 689
		End Select
		' Estela de fuego y propulsión
		Dim jetRushX As Float = IIf(boss.miraDerecha, centroX - 48dip, centroX + 48dip)
		cvs.DrawCircle(jetRushX, sueloY - 35dip, 18dip, Colors.ARGB(180, 255, 100, 20), True, 0)
		cvs.DrawCircle(jetRushX, sueloY - 35dip, 11dip, Colors.ARGB(230, 255, 230, 50), True, 0)
	Else If (boss.estadoActual = 8 Or boss.estadoActual = 3) Or (boss.atacando And boss.estadoActual <> 0 And boss.estadoActual <> 1) Then
		' Ataque S_ATQ2 o S_LANZALLAMAS: Rugido y Lanzallamas (Fila 3, 6 frames)
		fIdx = (tick / 4) Mod 6
		Select Case fIdx
			Case 0 : sL = 49  : sT = 351 : sR = 175 : sB = 431
			Case 1 : sL = 181 : sT = 349 : sR = 307 : sB = 429
			Case 2 : sL = 313 : sT = 350 : sR = 439 : sB = 431
			Case 3 : sL = 448 : sT = 356 : sR = 574 : sB = 436
			Case 4 : sL = 582 : sT = 357 : sR = 708 : sB = 438
			Case Else : sL = 714 : sT = 357 : sR = 840 : sB = 437
		End Select
		' Ráfaga de fuego continua a ras de suelo delante de la boca
		Dim bocaX As Float = IIf(boss.miraDerecha, centroX + 45dip, centroX - 45dip)
		Dim bocaY As Float = sueloY - 32dip
		DibujarLanzallamasBoca(bocaX, bocaY, boss.miraDerecha, tick)
	Else If boss.estadoActual = 4 Or boss.estadoActual = 11 Then
		' Giro y barrido de cola ígneo / Overdrive (Fila 4, 5 frames)
		fIdx = (tick / 4) Mod 5
		Select Case fIdx
			Case 0 : sL = 114 : sT = 471 : sR = 224 : sB = 553
			Case 1 : sL = 234 : sT = 468 : sR = 345 : sB = 552
			Case 2 : sL = 350 : sT = 467 : sR = 461 : sB = 552
			Case 3 : sL = 469 : sT = 450 : sR = 564 : sB = 555
			Case Else : sL = 592 : sT = 452 : sR = 773 : sB = 562
		End Select
	Else If boss.estadoActual = 0 Then
		' Caminata / Avance (S_ENTRADA - Fila 2, 6 frames)
		fIdx = (tick / 5) Mod 6
		Select Case fIdx
			Case 0 : sL = 41  : sT = 239 : sR = 178 : sB = 345
			Case 1 : sL = 178 : sT = 257 : sR = 302 : sB = 345
			Case 2 : sL = 309 : sT = 259 : sR = 435 : sB = 339
			Case 3 : sL = 445 : sT = 259 : sR = 571 : sB = 339
			Case 4 : sL = 580 : sT = 259 : sR = 706 : sB = 339
			Case Else : sL = 715 : sT = 259 : sR = 841 : sB = 340
		End Select
	Else
		' Reposo / Respiración (S_IDLE - Fila 1, 6 frames)
		fIdx = (tick / 7) Mod 6
		Select Case fIdx
			Case 0 : sL = 75  : sT = 137 : sR = 181 : sB = 231
			Case 1 : sL = 190 : sT = 137 : sR = 297 : sB = 226
			Case 2 : sL = 311 : sT = 148 : sR = 418 : sB = 226
			Case 3 : sL = 431 : sT = 143 : sR = 542 : sB = 227
			Case 4 : sL = 553 : sT = 144 : sR = 665 : sB = 229
			Case Else : sL = 676 : sT = 147 : sR = 787 : sB = 231
		End Select
	End If

	' Selección de orientación
	Dim bmpDraw As Bitmap = imgDinorexSheet
	Dim drawL As Int = sL
	Dim drawR As Int = sR
	If boss.miraDerecha Then
		If imgDinorexSheetFlipped <> Null Then
			If imgDinorexSheetFlipped.IsInitialized Then
				bmpDraw = imgDinorexSheetFlipped
				drawL = 852 - sR
				drawR = 852 - sL
			End If
		End If
	End If

	' Escalado proporcional 1:1 con anclaje firme al suelo (sin deformación ni temblores)
	Dim srcW As Float = sR - sL
	Dim srcH As Float = sB - sT
	Dim renScale As Float = 1.08dip
	Dim renW As Float = srcW * renScale
	Dim renH As Float = srcH * renScale

	rSrcDinorex.Left = drawL : rSrcDinorex.Top = sT
	rSrcDinorex.Right = drawR : rSrcDinorex.Bottom = sB
	rDstDinorex.Left = centroX - renW * 0.5
	rDstDinorex.Top = sueloY - renH
	rDstDinorex.Right = centroX + renW * 0.5
	rDstDinorex.Bottom = sueloY

	cvs.DrawBitmap(bmpDraw, rSrcDinorex, rDstDinorex)

	' Efecto de vulnerabilidad (destello rojo térmico)
	If boss.vulnerable And (tick Mod 6) < 3 Then
		cvs.DrawRect(rDstDinorex, Colors.ARGB(120, 255, 60, 60), True, 0)
	End If
End Sub

Private Sub DibujarLanzallamasBoca(bocaX As Float, bocaY As Float, miraDer As Boolean, tick As Int)
	Dim dir As Float = IIf(miraDer, 1.0, -1.0)
	Dim iLama As Int
	For iLama = 1 To 5
		Dim dist As Float = iLama * 20dip
		Dim radio As Float = 6dip + iLama * 4.5dip
		Dim fX As Float = bocaX + dir * dist + Cos(tick * 0.4 + iLama) * 4dip
		Dim fY As Float = bocaY + (iLama * 3.2dip) + Sin(tick * 0.5 + iLama) * 4dip
		Dim alpha As Int = Max(40, 230 - iLama * 35)
		cvs.DrawCircle(fX, fY, radio, Colors.ARGB(alpha, 255, 60 + iLama * 25, 0), True, 0)
		cvs.DrawCircle(fX, fY, radio * 0.55, Colors.ARGB(alpha + 20, 255, 200, 40), True, 0)
		cvs.DrawCircle(fX, fY, radio * 0.25, Colors.ARGB(alpha + 40, 255, 255, 200), True, 0)
	Next
End Sub

Private Sub DibujarCrusher(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	Dim w As Float = boss.BW : Dim h As Float = boss.BH
	Dim rB As Rect : rB.Initialize(sx, sy, sx+w, sy+h)
	If imgCrusherParado.IsInitialized Then
		cvs.DrawBitmap(imgCrusherParado, Null, rB)
		If boss.vulnerable And (tick Mod 6) < 3 Then
			cvs.DrawRect(rB, Colors.ARGB(120, 255, 60, 60), True, 0)
		End If
	Else
		' Fallback procedural
		Dim col As Int = IIf(boss.vulnerable And (tick Mod 6) < 3, _
		Colors.RGB(220, 60, 60), Colors.RGB(100, 40, 160))
		rB.Initialize(sx, sy + h*0.15, sx+w, sy+h)
		cvs.DrawRect(rB, col, True, 0)
		cvs.DrawRect(rB, Colors.RGB(60, 20, 100), False, 3dip)
		' Cuernos
		cvs.DrawLine(sx+w*0.2, sy+h*0.15, sx+w*0.1, sy, Colors.RGB(80,30,130), 5dip)
		cvs.DrawLine(sx+w*0.8, sy+h*0.15, sx+w*0.9, sy, Colors.RGB(80,30,130), 5dip)
		' Ojos
		cvs.DrawCircle(sx+w*0.3, sy+h*0.35, 14dip, Colors.Yellow, True, 0)
		cvs.DrawCircle(sx+w*0.7, sy+h*0.35, 14dip, Colors.Yellow, True, 0)
		cvs.DrawCircle(sx+w*0.3, sy+h*0.35,  7dip, Colors.Black,  True, 0)
		cvs.DrawCircle(sx+w*0.7, sy+h*0.35,  7dip, Colors.Black,  True, 0)
	End If
End Sub

Private Sub DibujarPhantom(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	Dim w As Float = boss.BW : Dim h As Float = boss.BH
	Dim rB As Rect : rB.Initialize(sx, sy, sx+w, sy+h)
	If imgPhantomParado.IsInitialized Then
		cvs.DrawBitmap(imgPhantomParado, Null, rB)
		If boss.vulnerable Then
			cvs.DrawCircle(sx+w/2, sy+h*0.45, h*0.42, Colors.ARGB(180,255,255,100), False, 4dip)
		End If
	Else
		' Fallback procedural
		Dim alpha As Int = 160 + Round(Sin(tick * 0.15) * 50)
		cvs.DrawCircle(sx+w/2, sy+h*0.45, h*0.45, Colors.ARGB(60,0,150,255), True, 0)
		cvs.DrawCircle(sx+w/2, sy+h*0.45, h*0.40, Colors.ARGB(alpha,30,180,255), True, 0)
		cvs.DrawCircle(sx+w/2, sy+h*0.45, h*0.22, Colors.ARGB(alpha,100,220,255), True, 0)
		Dim ox As Float = IIf(boss.miraDerecha, 14dip, -14dip)
		cvs.DrawCircle(sx+w/2-ox, sy+h*0.38, 10dip, Colors.Red, True, 0)
		cvs.DrawCircle(sx+w/2+ox, sy+h*0.38, 10dip, Colors.Red, True, 0)
		If boss.vulnerable Then
			cvs.DrawCircle(sx+w/2, sy+h*0.45, h*0.42, Colors.ARGB(180,255,255,100), False, 4dip)
		End If
	End If
End Sub

Private Sub DibujarTitan(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	Dim w As Float = boss.BW : Dim h As Float = boss.BH
	Dim rB As Rect : rB.Initialize(sx, sy, sx+w, sy+h)
	If imgTitanParado.IsInitialized Then
		cvs.DrawBitmap(imgTitanParado, Null, rB)
		If boss.vulnerable And (tick Mod 6) < 3 Then
			cvs.DrawRect(rB, Colors.ARGB(120, 255, 60, 60), True, 0)
		End If
		If boss.escudoActivo Then
			Dim ex As Float = IIf(boss.miraDerecha, sx+w*0.87, sx-12dip)
			Dim rE As Rect : rE.Initialize(ex, sy+h*0.10, ex+16dip, sy+h*0.90)
			cvs.DrawRect(rE, Colors.ARGB(220,0,220,255), True, 0)
			cvs.DrawRect(rE, Colors.Cyan, False, 2dip)
		End If
	Else
		' Fallback procedural
		Dim col As Int = IIf(boss.vulnerable And (tick Mod 6) < 3, _
		Colors.RGB(255,100,100), Colors.RGB(180,30,30))
		rB.Initialize(sx+w*0.05, sy+h*0.05, sx+w*0.95, sy+h)
		cvs.DrawRect(rB, col, True, 0)
		cvs.DrawRect(rB, Colors.RGB(100,10,10), False, 4dip)
		Dim rP As Rect : rP.Initialize(sx+w*0.1, sy+h*0.15, sx+w*0.9, sy+h*0.40)
		cvs.DrawRect(rP, Colors.RGB(200,40,40), True, 0)
		If boss.escudoActivo Then
			Dim ex As Float = IIf(boss.miraDerecha, sx+w*0.87, sx-12dip)
			Dim rE As Rect : rE.Initialize(ex, sy+h*0.10, ex+16dip, sy+h*0.90)
			cvs.DrawRect(rE, Colors.ARGB(220,0,220,255), True, 0)
			cvs.DrawRect(rE, Colors.Cyan, False, 2dip)
		End If
		cvs.DrawCircle(sx+w*0.32, sy+h*0.10, 12dip, Colors.Red, True, 0)
		cvs.DrawCircle(sx+w*0.68, sy+h*0.10, 12dip, Colors.Red, True, 0)
	End If
End Sub

Private Sub DibujarSigma(boss As ClaseBoss, sx As Float, sy As Float, tick As Int)
	Dim w As Float = boss.BW : Dim h As Float = boss.BH
	Dim rB As Rect : rB.Initialize(sx, sy, sx+w, sy+h)
	If boss.fase2Activa Then
		Dim fa As Int = 55 + (tick Mod 30) * 5
		cvs.DrawCircle(sx+w/2, sy+h*0.50, h*0.65, Colors.ARGB(fa,255,50,0), True, 0)
	End If
	If imgSigmaParado.IsInitialized Then
		cvs.DrawBitmap(imgSigmaParado, Null, rB)
		If boss.vulnerable And (tick Mod 6) < 3 Then
			cvs.DrawRect(rB, Colors.ARGB(120, 255, 60, 60), True, 0)
		End If
	Else
		' Fallback procedural
		Dim col As Int = IIf(boss.vulnerable And (tick Mod 6) < 3, _
                             Colors.RGB(255,80,80), Colors.RGB(40,10,10))
		rB.Initialize(sx+w*0.08, sy+h*0.18, sx+w*0.92, sy+h)
		cvs.DrawRect(rB, col, True, 0)
		cvs.DrawRect(rB, Colors.RGB(200,0,0), False, 4dip)
		Dim rH As Rect : rH.Initialize(sx+w*0.18, sy, sx+w*0.82, sy+h*0.22)
		cvs.DrawRect(rH, Colors.RGB(30,8,8), True, 0)
		cvs.DrawRect(rH, Colors.RGB(200,0,0), False, 3dip)
		Dim coreR As Float = 22dip + Sin(tick * 0.2) * 6dip
		Dim coreC As Int   = IIf(boss.fase2Activa, Colors.RGB(255,100,0), Colors.RGB(255,50,50))
		cvs.DrawCircle(sx+w/2, sy+h*0.52, coreR,       coreC,                    True, 0)
		cvs.DrawCircle(sx+w/2, sy+h*0.52, coreR * 0.5, Colors.RGB(255,200,200), True, 0)
		cvs.DrawCircle(sx+w*0.34, sy+h*0.12, 10dip, Colors.RGB(255,200,0), True, 0)
		cvs.DrawCircle(sx+w*0.66, sy+h*0.12, 10dip, Colors.RGB(255,200,0), True, 0)
	End If
End Sub


' ============================================================
' DibujarModalMejoras — modal in-game estilo Mega Man X / Cyberpunk
' tick = modalTick (inicia en 0 al abrir para animación fluida)
' ============================================================
Public Sub DibujarModalMejoras(oferta As List, anchoPantalla As Float, _
                                altoPantalla As Float, nivelActual As Int, _
                                gestor As ClaseMejoras, tick As Int)

	' ── 1. Velo oscuro semitransparente sobre el juego pausado ──
	Dim rVelo As Rect : rVelo.Initialize(0, 0, anchoPantalla, altoPantalla)
	cvs.DrawRect(rVelo, Colors.ARGB(225, 4, 8, 18), True, 0)
	
	' ── 2. Dimensiones y posición del marco central ──
	Dim modW As Float = anchoPantalla * 0.94
	Dim modH As Float = altoPantalla  * 0.92
	Dim modX As Float = (anchoPantalla - modW) / 2
	Dim modY As Float = (altoPantalla  - modH) / 2

	' ── 3. Color de acento según la fase/dificultad ──
	Dim esMinijefe As Boolean = (nivelActual = 3 Or nivelActual = 5 Or nivelActual = 7)
	Dim esBoss     As Boolean = (nivelActual >= 10)
	Dim aR As Int = 0 : Dim aG As Int = 220 : Dim aB As Int = 255   ' Neón cian
	If esMinijefe Then
		aR = 255 : aG = 195 : aB = 25   ' Oro / plasma
	Else If esBoss Then
		aR = 255 : aG = 65  : aB = 40   ' Rojo fuego
	End If
	
	' ── 4. Pulso de iluminación del marco ──
	Dim pulso As Int = 160 + Round(Sin(tick * 0.09) * 55)
	
	' Sombra del marco
	Dim rSom As Rect : rSom.Initialize(modX + 5dip, modY + 5dip, modX + modW + 5dip, modY + modH + 5dip)
	cvs.DrawRect(rSom, Colors.ARGB(140, 0, 0, 0), True, 0)
	
	' Fondo cibernético
	Dim rMod As Rect : rMod.Initialize(modX, modY, modX + modW, modY + modH)
	cvs.DrawRect(rMod, Colors.RGB(6, 10, 24), True, 0)
	
	' Resplandor superior
	Dim rGrad As Rect : rGrad.Initialize(modX, modY, modX + modW, modY + 45dip)
	cvs.DrawRect(rGrad, Colors.ARGB(30, aR, aG, aB), True, 0)
	
	' Borde exterior
	cvs.DrawRect(rMod, Colors.ARGB(pulso, aR, aG, aB), False, 2dip)
	
	' Brackets / esquinas tecnológicas
	Dim ck As Float = 16dip
	Dim cc As Int   = Colors.ARGB(240, aR, aG, aB)
	cvs.DrawLine(modX,       modY,        modX + ck,   modY,        cc, 2.5dip)
	cvs.DrawLine(modX,       modY,        modX,        modY + ck,   cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY,        modX + modW - ck, modY,   cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY,        modX + modW, modY + ck,   cc, 2.5dip)
	cvs.DrawLine(modX,       modY + modH, modX + ck,   modY + modH, cc, 2.5dip)
	cvs.DrawLine(modX,       modY + modH, modX,        modY + modH - ck, cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY + modH, modX + modW - ck, modY + modH, cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY + modH, modX + modW, modY + modH - ck, cc, 2.5dip)

	' ── 5. Cabecera del Modal ──
	Dim hdrH As Float = 48dip
	Dim ftrH As Float = 26dip

	Dim titulo As String
	If nivelActual = 0 Then
		titulo = "TUTORIAL COMPLETADO - SECTOR URBANO LIBERADO"
	Else If esBoss Then
		titulo = "!! JEFE FINAL DERROTADO !!"
	Else If esMinijefe Then
		titulo = "MINIJEFE VENCIDO  -  NIVEL " & nivelActual
	Else
		titulo = "NIVEL " & nivelActual & " COMPLETADO"
	End If

	' Título principal con sombra
	cvs.DrawText(titulo, modX + modW / 2 + 1dip, modY + 21dip + 1dip, _
                 Typeface.DEFAULT_BOLD, 15, Colors.ARGB(180, 0, 0, 0), "CENTER")
	cvs.DrawText(titulo, modX + modW / 2, modY + 21dip, _
                 Typeface.DEFAULT_BOLD, 15, Colors.ARGB(255, aR, aG, aB), "CENTER")

	Dim cantTot As Int = gestor.ContarTotalSlotsInstalados
	Dim cantCom As Int = gestor.ContarSlotsInstalados(gestor.COMUN)
	Dim cantRar As Int = gestor.ContarSlotsInstalados(gestor.RARA)
	Dim cantEpi As Int = gestor.ContarSlotsInstalados(gestor.EPICA)

	Dim subTxt As String = "RANURAS: " & cantTot & "/" & gestor.SLOTS_TOTALES_MAX & "  [COM: " & cantCom & "/" & gestor.MAX_SLOTS_COMUN & " | RAR: " & cantRar & "/" & gestor.MAX_SLOTS_RARA & " | EPIC: " & cantEpi & "/" & gestor.MAX_SLOTS_EPICA & "]"
	cvs.DrawText(subTxt, modX + modW / 2, modY + 38dip, _
                 Typeface.DEFAULT_BOLD, 9.0, Colors.ARGB(220, 160, 215, 255), "CENTER")

	' Línea divisoria tecnológica
	Dim lineY As Float = modY + hdrH
	cvs.DrawLine(modX + 16dip, lineY, modX + modW - 16dip, lineY, Colors.ARGB(80, aR, aG, aB), 1.5dip)
	Dim dX As Float = modX + modW / 2
	cvs.DrawLine(dX - 6dip, lineY,        dX,        lineY - 4dip, cc, 1.5dip)
	cvs.DrawLine(dX,        lineY - 4dip, dX + 6dip, lineY,        cc, 1.5dip)
	cvs.DrawLine(dX - 6dip, lineY,        dX,        lineY + 4dip, cc, 1.5dip)
	cvs.DrawLine(dX,        lineY + 4dip, dX + 6dip, lineY,        cc, 1.5dip)

	' ── 6. Distribución de las 3 Tarjetas ──
	Dim cardT As Float = modY + hdrH + 6dip
	Dim cardH As Float = modH - hdrH - ftrH - 12dip
	Dim gap   As Float = modW * 0.020
	Dim cardW As Float = (modW - gap * 4) / 3

	Dim cx1 As Float = modX + gap
	Dim cx2 As Float = modX + gap * 2 + cardW
	Dim cx3 As Float = modX + gap * 3 + cardW * 2

	' Alpha escalonado suave
	Dim a1 As Int = Min(255, tick * 22)
	Dim a2 As Int = Min(255, Max(0, (tick - 6) * 22))
	Dim a3 As Int = Min(255, Max(0, (tick - 12) * 22))

	' Guardar límites para detección táctil
	mC1L = cx1 : mC1R = cx1 + cardW : mC1T = cardT : mC1B = cardT + cardH
	mC2L = cx2 : mC2R = cx2 + cardW : mC2T = cardT : mC2B = cardT + cardH
	mC3L = cx3 : mC3R = cx3 + cardW : mC3T = cardT : mC3B = cardT + cardH
	
	If oferta.Size > 0 Then DibujarCardMejora(oferta.Get(0), cx1, cardT, cardW, cardH, gestor, tick, a1, 0)
	If oferta.Size > 1 Then DibujarCardMejora(oferta.Get(1), cx2, cardT, cardW, cardH, gestor, tick, a2, 1)
	If oferta.Size > 2 Then DibujarCardMejora(oferta.Get(2), cx3, cardT, cardW, cardH, gestor, tick, a3, 2)
	
	' ── 7. Pie de página / Instrucción inferior (visible tras el cooldown) ──
	If tick >= 45 Then
		Dim instrAlpha As Int = Min(230, (tick - 45) * 16)
		Dim pieY As Float = modY + modH - 8dip
		cvs.DrawText(">> Toca una tarjeta para instalar la mejora e iniciar el siguiente nivel <<", _
                     modX + modW / 2, pieY, Typeface.DEFAULT_BOLD, 9.5, _
                     Colors.ARGB(instrAlpha, 0, 225, 255), "CENTER")
	End If
End Sub

' ============================================================
' DibujarCardMejora — Tarjeta individual de mejora roguelite
' ============================================================
Private Sub DibujarCardMejora(m As Map, x As Float, y As Float, _
                               w As Float, h As Float, _
                               gestor As ClaseMejoras, tick As Int, _
                               alpha As Int, idx As Int)
	If alpha <= 0 Then Return

	Dim id       As Int    = m.Get("id")
	Dim nombre   As String = m.Get("nombre")
	Dim desc     As String = m.Get("desc")
	Dim rareza   As Int    = m.Get("rareza")
	Dim maxStack As Int    = 1
	If m.ContainsKey("maxStack") Then maxStack = m.Get("maxStack")

	' Extraer componentes RGB
	Dim rgb() As Int = gestor.GetColorRGB(rareza)
	Dim rR As Int = rgb(0)
	Dim rG As Int = rgb(1)
	Dim rB As Int = rgb(2)
	
	' Pulso de borde desfasado por tarjeta
	Dim bordePulso As Int = 140 + Round(Sin(tick * 0.12 + idx * 1.5) * 65)

	' ── Sombra de la tarjeta ──
	Dim rSom As Rect : rSom.Initialize(x + 3dip, y + 3dip, x + w + 3dip, y + h + 3dip)
	cvs.DrawRect(rSom, Colors.ARGB(Round(80 * alpha / 255), 0, 0, 0), True, 0)
	
	' ── Fondo base de la tarjeta ──
	Dim rCard As Rect : rCard.Initialize(x, y, x + w, y + h)
	cvs.DrawRect(rCard, Colors.ARGB(alpha, 10, 15, 30), True, 0)
	
	' Tinte translúcido de rareza en la mitad superior
	Dim rTinte As Rect : rTinte.Initialize(x, y, x + w, y + h * 0.38)
	cvs.DrawRect(rTinte, Colors.ARGB(Round(25 * alpha / 255), rR, rG, rB), True, 0)
	
	' Borde exterior con pulso
	cvs.DrawRect(rCard, Colors.ARGB(Round(bordePulso * alpha / 255), rR, rG, rB), False, 1.5dip)

	' ── Banner de Rareza (Top) ──
	Dim banH As Float = 22dip
	Dim rBan As Rect : rBan.Initialize(x, y, x + w, y + banH)
	cvs.DrawRect(rBan, Colors.ARGB(Round(225 * alpha / 255), rR, rG, rB), True, 0)
	
	' Brillo superior en banner
	Dim rBrillo As Rect : rBrillo.Initialize(x, y, x + w, y + banH * 0.45)
	cvs.DrawRect(rBrillo, Colors.ARGB(Round(60 * alpha / 255), 255, 255, 255), True, 0)
	
	cvs.DrawText(gestor.GetNombreRareza(rareza), x + w / 2, y + 15dip, _
                 Typeface.DEFAULT_BOLD, 9.5, Colors.ARGB(alpha, 4, 8, 20), "CENTER")

	' ── Tag de Categoría y Stack Status ──
	Dim tagY As Float = y + banH + 13dip
	Dim catTxt As String = "[" & gestor.GetCategoria(id) & "]"
	Dim stackTxt As String = gestor.GetStackInfo(id, maxStack)
	
	cvs.DrawText(catTxt, x + 8dip, tagY, Typeface.DEFAULT_BOLD, 8.0, _
                 Colors.ARGB(Round(190 * alpha / 255), 140, 185, 230), "LEFT")
	cvs.DrawText(stackTxt, x + w - 8dip, tagY, Typeface.DEFAULT_BOLD, 8.0, _
                 Colors.ARGB(Round(220 * alpha / 255), rR, rG, rB), "RIGHT")

	' ── Núcleo Holográfico / Ícono Central ──
	Dim iconCX As Float = x + w / 2
	Dim iconCY As Float = y + banH + 37dip
	Dim iconR  As Float = 17dip

	' Aura pulsante
	Dim auraPulse As Float = Sin(tick * 0.14 + idx) * 2dip
	cvs.DrawCircle(iconCX, iconCY, iconR + 3dip + auraPulse, _
                   Colors.ARGB(Round(35 * alpha / 255), rR, rG, rB), True, 0)
	' Cuerpo del núcleo
	cvs.DrawCircle(iconCX, iconCY, iconR, _
                   Colors.ARGB(Round(85 * alpha / 255), 14, 24, 46), True, 0)
	' Anillo de neón
	cvs.DrawCircle(iconCX, iconCY, iconR, _
                   Colors.ARGB(Round(210 * alpha / 255), rR, rG, rB), False, 1.5dip)

	' Sigla / Badge dentro del núcleo
	Dim badgeTxt As String = gestor.GetBadgeTexto(id)
	cvs.DrawText(badgeTxt, iconCX, iconCY + 3.5dip, _
                 Typeface.DEFAULT_BOLD, 9.5, Colors.ARGB(alpha, 255, 255, 255), "CENTER")

	' ── Línea divisoria y Nombre de la Mejora ──
	Dim sepY As Float = y + banH + 59dip
	cvs.DrawLine(x + 10dip, sepY, x + w - 10dip, sepY, Colors.ARGB(Round(50 * alpha / 255), 140, 170, 210), 1dip)

	Dim nameY As Float = sepY + 16dip
	' Sombra del nombre
	cvs.DrawText(nombre, x + w / 2 + 1dip, nameY + 1dip, _
                 Typeface.DEFAULT_BOLD, 11.0, Colors.ARGB(Round(160 * alpha / 255), 0, 0, 0), "CENTER")
	' Texto del nombre
	cvs.DrawText(nombre, x + w / 2, nameY, _
                 Typeface.DEFAULT_BOLD, 11.0, Colors.ARGB(alpha, 240, 248, 255), "CENTER")

	' ── Caja de Descripción ──
	Dim descBoxT As Float = nameY + 5dip
	Dim btnT     As Float = y + h - 30dip
	Dim descBoxB As Float = btnT - 5dip
	Dim rDescBox As Rect
	rDescBox.Initialize(x + 6dip, descBoxT, x + w - 6dip, descBoxB)
	cvs.DrawRect(rDescBox, Colors.ARGB(Round(90 * alpha / 255), 6, 10, 22), True, 0)
	cvs.DrawRect(rDescBox, Colors.ARGB(Round(40 * alpha / 255), 80, 130, 190), False, 1dip)

	Dim descCol As Int   = Colors.ARGB(Round(230 * alpha / 255), 180, 205, 235)
	Dim lineas  As List  = PartirTexto(desc, 17)
	
	' Centrar verticalmente las líneas dentro de la caja de descripción
	Dim numLineas As Int = Max(1, lineas.Size)
	Dim lineSpacing As Float = 12dip
	Dim totalTextH As Float = numLineas * lineSpacing
	Dim startDescY As Float = (descBoxT + descBoxB - totalTextH) / 2 + 9dip

	Dim li As Int
	For li = 0 To lineas.Size - 1
		Dim curLineY As Float = startDescY + li * lineSpacing
		If curLineY < descBoxB Then
			cvs.DrawText(lineas.Get(li), x + w / 2, curLineY, Typeface.DEFAULT, 8.5, descCol, "CENTER")
		End If
	Next

	' ── Botón EQUIPAR / ELEGIR ──
	Dim btnB   As Float = y + h - 5dip
	Dim btnL   As Float = x + 8dip
	Dim btnR   As Float = x + w - 8dip
	Dim btnPulso As Int = Round((185 + Round(Sin(tick * 0.16 + idx * 2.0) * 55)) * alpha / 255)

	Dim rBtn As Rect : rBtn.Initialize(btnL, btnT, btnR, btnB)
	cvs.DrawRect(rBtn, Colors.ARGB(btnPulso, rR, rG, rB), True, 0)

	' Brillo superior en botón
	Dim rBtnTop As Rect : rBtnTop.Initialize(btnL, btnT, btnR, btnT + (btnB - btnT) * 0.45)
	cvs.DrawRect(rBtnTop, Colors.ARGB(Round(65 * alpha / 255), 255, 255, 255), True, 0)
	
	' Borde del botón
	cvs.DrawRect(rBtn, Colors.ARGB(Round(220 * alpha / 255), _
                 Min(255, rR + 50), Min(255, rG + 50), Min(255, rB + 50)), False, 1.2dip)

	' Texto del botón
	Dim btnMid As Float = (btnT + btnB) / 2 + 4dip
	cvs.DrawText("EQUIPAR", x + w / 2, btnMid, _
                 Typeface.DEFAULT_BOLD, 10.5, Colors.ARGB(alpha, 4, 8, 20), "CENTER")
End Sub

' ============================================================
' PartirTexto — Divide un texto en líneas respetando palabras
' ============================================================
Private Sub PartirTexto(texto As String, maxChars As Int) As List
	Dim lineas As List : lineas.Initialize
	If texto.Trim.Length = 0 Then Return lineas
	
	Dim palabras() As String = Regex.Split(" ", texto)
	Dim lineaActual As String = ""
	
	Dim i As Int
	For i = 0 To palabras.Length - 1
		Dim p As String = palabras(i).Trim
		If p.Length = 0 Then Continue
		
		If lineaActual.Length = 0 Then
			lineaActual = p
		Else
			If (lineaActual.Length + 1 + p.Length) <= maxChars Then
				lineaActual = lineaActual & " " & p
			Else
				lineas.Add(lineaActual)
				lineaActual = p
			End If
		End If
	Next
	
	If lineaActual.Length > 0 Then
		lineas.Add(lineaActual)
	End If
	
	Return lineas
End Sub

' Barra de HP fija en la parte superior de pantalla
Private Sub DibujarBarraBoss(boss As ClaseBoss)
	Dim bx As Float = 30dip : Dim by As Float = 46dip
	Dim bw As Float = 220dip : Dim bh As Float = 14dip
	Dim nombre As String
	Select Case boss.tipo
		Case boss.TIPO_TUTORIAL_BOSS : nombre = "COLOSSUS-V0"
		Case boss.TIPO_DINOREX, boss.TIPO_CRUSHER : nombre = "BURN DINOREX"
		Case boss.TIPO_PHANTOM       : nombre = "PHANTOM"
		Case boss.TIPO_TITAN         : nombre = "TITAN"
		Case boss.TIPO_SIGMA         : nombre = "SIGMA"
	End Select
	If boss.fase2Activa Then nombre = nombre & "  FASE 2"
	cvs.DrawText(nombre, bx, by - 4dip, Typeface.DEFAULT_BOLD, 11, Colors.White, "LEFT")
	Dim rBg As Rect : rBg.Initialize(bx, by, bx+bw, by+bh)
	cvs.DrawRect(rBg, Colors.ARGB(200,30,30,30), True, 0)
	Dim pct As Float = Max(0, boss.HP / boss.HP_MAX)
	Dim colHP As Int
	If pct > 0.5 Then
		colHP = Colors.RGB(255, 50, 50)
	Else If pct > 0.25 Then
		colHP = Colors.RGB(255, 150, 0)
	Else
		colHP = Colors.RGB(255, 0, 255)
	End If
	Dim rHP As Rect : rHP.Initialize(bx, by, bx+bw*pct, by+bh)
	cvs.DrawRect(rHP, colHP, True, 0)
	cvs.DrawRect(rBg, Colors.White, False, 1.5dip)
End Sub

Public Sub DibujarProyectilesBoss(proyectiles As List, camX As Float)
	Dim i As Int
	For i = 0 To proyectiles.Size - 1
		Dim p     As Map   = proyectiles.Get(i)
		Dim px    As Float = p.Get("x") - camX
		Dim py    As Float = p.Get("y")
		Dim dano  As Int   = p.Get("dano")
		Dim rast  As Boolean = p.Get("rastrero")
		If Starter.nivelActual = 1 Then
			' Proyectiles de fuego y magma de Burn Dinorex
			If rast Then
				' Onda de magma eruptiva a ras de suelo
				rVolcanBala.Left = px - 20dip : rVolcanBala.Top = py - 14dip
				rVolcanBala.Right = px + 20dip : rVolcanBala.Bottom = py + 6dip
				cvs.DrawRect(rVolcanBala, Colors.RGB(255, 60, 0), True, 0)
				rVolcanBala.Left = px - 12dip : rVolcanBala.Top = py - 8dip
				rVolcanBala.Right = px + 12dip : rVolcanBala.Bottom = py + 4dip
				cvs.DrawRect(rVolcanBala, Colors.RGB(255, 230, 60), True, 0)
				cvs.DrawCircle(px, py - 10dip, 6dip, Colors.RGB(255, 255, 150), True, 0)
			Else
				' Bolas de magma incandescentes giratorias
				Dim rMagma As Float = 8dip + dano * 2.2dip
				cvs.DrawCircle(px, py, rMagma + 4dip, Colors.ARGB(110, 255, 60, 0), True, 0)
				cvs.DrawCircle(px, py, rMagma, Colors.RGB(255, 120, 10), True, 0)
				cvs.DrawCircle(px, py, rMagma * 0.52, Colors.RGB(255, 240, 120), True, 0)
				' Chispas orbitales de lava
				Dim orbX As Float = px + Cos(tickFondo * 0.35 + i * 2) * (rMagma + 3dip)
				Dim orbY As Float = py + Sin(tickFondo * 0.35 + i * 2) * (rMagma + 3dip)
				cvs.DrawCircle(orbX, orbY, 2.5dip, Colors.RGB(255, 255, 200), True, 0)
			End If
		Else If rast Then
			rVolcanBala.Left = px - 18dip : rVolcanBala.Top = py - 10dip : rVolcanBala.Right = px + 18dip : rVolcanBala.Bottom = py + 10dip
			cvs.DrawRect(rVolcanBala, Colors.RGB(255,120,0), True, 0)
			cvs.DrawRect(rVolcanBala, Colors.RGB(255,200,100), False, 2dip)
		Else
			Dim r As Float = 7dip + dano * 2dip
			cvs.DrawCircle(px, py, r,       Colors.RGB(255,60,60),  True, 0)
			cvs.DrawCircle(px, py, r * 0.5, Colors.RGB(255,180,180), True, 0)
		End If
	Next
End Sub
' ============================================================
' DibujarModalMejoras — overlay modal sobre el juego congelado
' Se dibuja igual que DibujarGameOver: sobre el Canvas,
' sin Activity ni layout separados.
' tick → anima el borde pulsante
' ============================================================


' ─────────────────────────────────────────────────────────────

' ── Getters de límites de tarjetas ──────────────────────────
Public Sub GetMC1L As Float
	Return mC1L
End Sub

Public Sub GetMC1R As Float
	Return mC1R
End Sub

Public Sub GetMC1T As Float
	Return mC1T
End Sub

Public Sub GetMC1B As Float
	Return mC1B
End Sub

Public Sub GetMC2L As Float
	Return mC2L
End Sub

Public Sub GetMC2R As Float
	Return mC2R
End Sub

Public Sub GetMC2T As Float
	Return mC2T
End Sub

Public Sub GetMC2B As Float
	Return mC2B
End Sub

Public Sub GetMC3L As Float
	Return mC3L
End Sub

Public Sub GetMC3R As Float
	Return mC3R
End Sub

Public Sub GetMC3T As Float
	Return mC3T
End Sub

Public Sub GetMC3B As Float
	Return mC3B
End Sub

' ============================================================
' DibujarModalPausa — modal de pausa e inventario de mejoras
' ============================================================
Public Sub DibujarModalPausa(listaMejorasResumen As List, gestor As ClaseMejoras, _
                             anchoPantalla As Float, altoPantalla As Float, _
                             nivelActual As Int, vidaActual As Int, _
                             puntuacion As Int, tick As Int)

	' ── 1. Velo oscuro semitransparente sobre el juego pausado ──
	Dim rVelo As Rect : rVelo.Initialize(0, 0, anchoPantalla, altoPantalla)
	cvs.DrawRect(rVelo, Colors.ARGB(225, 4, 8, 20), True, 0)

	' ── 2. Marco central cibernético ──
	Dim modW As Float = anchoPantalla * 0.92
	Dim modH As Float = altoPantalla  * 0.90
	Dim modX As Float = (anchoPantalla - modW) / 2
	Dim modY As Float = (altoPantalla  - modH) / 2

	Dim pulso As Int = 160 + Round(Sin(tick * 0.08) * 55)

	' Sombra del marco
	Dim rSom As Rect : rSom.Initialize(modX + 5dip, modY + 5dip, modX + modW + 5dip, modY + modH + 5dip)
	cvs.DrawRect(rSom, Colors.ARGB(140, 0, 0, 0), True, 0)

	' Fondo cibernético
	Dim rMod As Rect : rMod.Initialize(modX, modY, modX + modW, modY + modH)
	cvs.DrawRect(rMod, Colors.RGB(6, 12, 26), True, 0)

	' Resplandor superior
	Dim rGrad As Rect : rGrad.Initialize(modX, modY, modX + modW, modY + 45dip)
	cvs.DrawRect(rGrad, Colors.ARGB(35, 0, 200, 255), True, 0)

	' Borde exterior
	cvs.DrawRect(rMod, Colors.ARGB(pulso, 0, 210, 255), False, 2dip)

	' Brackets / esquinas
	Dim ck As Float = 16dip
	Dim cc As Int   = Colors.ARGB(240, 0, 220, 255)
	cvs.DrawLine(modX,       modY,        modX + ck,   modY,        cc, 2.5dip)
	cvs.DrawLine(modX,       modY,        modX,        modY + ck,   cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY,        modX + modW - ck, modY,   cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY,        modX + modW, modY + ck,   cc, 2.5dip)
	cvs.DrawLine(modX,       modY + modH, modX + ck,   modY + modH, cc, 2.5dip)
	cvs.DrawLine(modX,       modY + modH, modX,        modY + modH - ck, cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY + modH, modX + modW - ck, modY + modH, cc, 2.5dip)
	cvs.DrawLine(modX + modW, modY + modH, modX + modW, modY + modH - ck, cc, 2.5dip)

	' ── 3. Cabecera ──
	cvs.DrawText("[ SISTEMA EN PAUSA ]", modX + modW / 2 + 1dip, modY + 22dip + 1dip, _
                 Typeface.DEFAULT_BOLD, 15, Colors.ARGB(180, 0, 0, 0), "CENTER")
	cvs.DrawText("[ SISTEMA EN PAUSA ]", modX + modW / 2, modY + 22dip, _
                 Typeface.DEFAULT_BOLD, 15, Colors.Cyan, "CENTER")

	Dim vidaMax As Int = 20 + Starter.vidaMaxBonus + Starter.permBonusHP
	Dim elemTxt As String = IIf(Starter.elementoActivo = "NINGUNO", "BUSTER NORMAL", "ELEM: " & Starter.elementoActivo)
	Dim txtNvl As String = "NIVEL: " & nivelActual
	If nivelActual = 0 Then txtNvl = "TUTORIAL: AUTOPISTA CENTRAL"
	Dim statusTxt As String = txtNvl & "  |  HP: " & vidaActual & "/" & vidaMax & "  |  " & elemTxt & "  |  SCORE: " & puntuacion
	cvs.DrawText(statusTxt, modX + modW / 2, modY + 38dip, _
                 Typeface.DEFAULT_BOLD, 9.0, Colors.ARGB(220, 180, 210, 245), "CENTER")

	Dim lineY As Float = modY + 48dip
	cvs.DrawLine(modX + 16dip, lineY, modX + modW - 16dip, lineY, Colors.ARGB(90, 0, 210, 255), 1.5dip)

	' ── 4. Inventario de Mejoras Activas ──
	Dim cantMejoras As Int = listaMejorasResumen.Size
	Dim cantTot As Int = gestor.ContarTotalSlotsInstalados
	Dim cantCom As Int = gestor.ContarSlotsInstalados(gestor.COMUN)
	Dim cantRar As Int = gestor.ContarSlotsInstalados(gestor.RARA)
	Dim cantEpi As Int = gestor.ContarSlotsInstalados(gestor.EPICA)

	Dim invHdr As String = ">> MÓDULOS ACTIVOS (" & cantTot & "/" & gestor.SLOTS_TOTALES_MAX & "  |  COM: " & cantCom & "/" & gestor.MAX_SLOTS_COMUN & "  |  RAR: " & cantRar & "/" & gestor.MAX_SLOTS_RARA & "  |  EPIC: " & cantEpi & "/" & gestor.MAX_SLOTS_EPICA & "):"
	cvs.DrawText(invHdr, modX + 18dip, lineY + 16dip, Typeface.DEFAULT_BOLD, 9.0, Colors.Yellow, "LEFT")

	Dim invAreaT As Float = lineY + 22dip
	Dim invAreaB As Float = modY + modH - 46dip
	Dim invAreaH As Float = invAreaB - invAreaT

	If cantMejoras = 0 Then
		' Estado vacío si no hay mejoras aún
		Dim rVacio As Rect : rVacio.Initialize(modX + 18dip, invAreaT, modX + modW - 18dip, invAreaB)
		cvs.DrawRect(rVacio, Colors.ARGB(60, 6, 14, 28), True, 0)
		cvs.DrawRect(rVacio, Colors.ARGB(40, 0, 200, 255), False, 1dip)
		cvs.DrawText("[ NINGÚN MÓDULO INSTALADO EN ESTA PARTIDA ]", _
                     modX + modW / 2, invAreaT + invAreaH * 0.44, _
                     Typeface.DEFAULT_BOLD, 11.0, Colors.ARGB(200, 180, 200, 225), "CENTER")
		cvs.DrawText("Completa las secciones del nivel para adquirir mejoras roguelite.", _
                     modX + modW / 2, invAreaT + invAreaH * 0.65, _
                     Typeface.DEFAULT, 9.0, Colors.Gray, "CENTER")
	Else
		' Cuadrícula de 2 columnas para mostrar los módulos instalados
		Dim numCols As Int = 2
		Dim colW As Float = (modW - 46dip) / numCols
		Dim rowH As Float = 36dip
		Dim maxFilasVisibles As Int = Floor(invAreaH / (rowH + 4dip))

		Dim i As Int
		For i = 0 To cantMejoras - 1
			If i >= maxFilasVisibles * numCols Then
				Dim extras As Int = cantMejoras - (maxFilasVisibles * numCols)
				cvs.DrawText("+ " & extras & " módulo(s) adicional(es) activo(s)", _
                             modX + modW / 2, invAreaB - 2dip, _
                             Typeface.DEFAULT_BOLD, 8.5, Colors.Cyan, "CENTER")
				Exit
			End If

			Dim colIdx As Int = i Mod numCols
			Dim rowIdx As Int = Floor(i / numCols)

			Dim chipX As Float = modX + 18dip + colIdx * (colW + 10dip)
			Dim chipY As Float = invAreaT + rowIdx * (rowH + 4dip)

			Dim mej As Map = listaMejorasResumen.Get(i)
			Dim mId As Int = mej.Get("id")
			Dim mNombre As String = mej.Get("nombre")
			Dim mDesc As String = mej.Get("desc")
			Dim mRareza As Int = mej.Get("rareza")
			Dim mMaxStack As Int = mej.Get("maxStack")
			Dim mCount As Int = mej.Get("count")

			Dim rgb() As Int = gestor.GetColorRGB(mRareza)
			Dim rR As Int = rgb(0) : Dim rG As Int = rgb(1) : Dim rB As Int = rgb(2)

			' Fondo del chip
			Dim rChip As Rect : rChip.Initialize(chipX, chipY, chipX + colW, chipY + rowH)
			cvs.DrawRect(rChip, Colors.ARGB(120, 10, 18, 36), True, 0)
			cvs.DrawRect(rChip, Colors.ARGB(160, rR, rG, rB), False, 1dip)

			' Ícono / Sigla
			Dim iconBox As Rect : iconBox.Initialize(chipX + 2dip, chipY + 2dip, chipX + 32dip, chipY + rowH - 2dip)
			cvs.DrawRect(iconBox, Colors.ARGB(180, rR, rG, rB), True, 0)
			cvs.DrawText(gestor.GetBadgeTexto(mId), chipX + 17dip, chipY + rowH * 0.65, _
                         Typeface.DEFAULT_BOLD, 8.5, Colors.ARGB(255, 4, 8, 20), "CENTER")

			' Nombre y Stack
			Dim stackInfo As String
			If mMaxStack > 1 Then
				stackInfo = " (x" & mCount & "/" & mMaxStack & ")"
			Else
				stackInfo = " [MAX]"
			End If

			cvs.DrawText(mNombre & stackInfo, chipX + 38dip, chipY + 13dip, _
                         Typeface.DEFAULT_BOLD, 9.0, Colors.ARGB(255, 235, 245, 255), "LEFT")

			' Descripción resumida
			Dim dCorta As String = mDesc
			If dCorta.Length > 28 Then dCorta = dCorta.SubString2(0, 26) & "..."
			cvs.DrawText(dCorta, chipX + 38dip, chipY + 27dip, _
                         Typeface.DEFAULT, 7.5, Colors.ARGB(210, 170, 195, 225), "LEFT")
		Next
	End If

	' ── 5. Botones de Acción Inferiores ──
	Dim btnY As Float = modY + modH - 38dip
	Dim btnH As Float = 30dip
	Dim btnW As Float = (modW - 50dip) / 3

	' Botón 1: REANUDAR (Izquierda)
	btnPausaReanudarL = modX + 18dip
	btnPausaReanudarR = btnPausaReanudarL + btnW
	btnPausaReanudarT = btnY
	btnPausaReanudarB = btnY + btnH

	Dim rRean As Rect : rRean.Initialize(btnPausaReanudarL, btnPausaReanudarT, btnPausaReanudarR, btnPausaReanudarB)
	cvs.DrawRect(rRean, Colors.RGB(15, 120, 80), True, 0)
	cvs.DrawRect(rRean, Colors.RGB(50, 240, 150), False, 1.5dip)
	cvs.DrawText("▶ REANUDAR", (btnPausaReanudarL + btnPausaReanudarR) / 2, btnPausaReanudarT + 20dip, _
                 Typeface.DEFAULT_BOLD, 10.5, Colors.White, "CENTER")

	' Botón 2: REINICIAR (Centro)
	btnPausaReiniciarL = btnPausaReanudarR + 7dip
	btnPausaReiniciarR = btnPausaReiniciarL + btnW
	btnPausaReiniciarT = btnY
	btnPausaReiniciarB = btnY + btnH

	Dim rRein As Rect : rRein.Initialize(btnPausaReiniciarL, btnPausaReiniciarT, btnPausaReiniciarR, btnPausaReiniciarB)
	cvs.DrawRect(rRein, Colors.RGB(20, 90, 180), True, 0)
	cvs.DrawRect(rRein, Colors.Cyan, False, 1.5dip)
	cvs.DrawText("↺ REINICIAR", (btnPausaReiniciarL + btnPausaReiniciarR) / 2, btnPausaReiniciarT + 20dip, _
                 Typeface.DEFAULT_BOLD, 10.5, Colors.White, "CENTER")

	' Botón 3: SALIR AL MENÚ (Derecha)
	btnPausaSalirL = btnPausaReiniciarR + 7dip
	btnPausaSalirR = btnPausaSalirL + btnW
	btnPausaSalirT = btnY
	btnPausaSalirB = btnY + btnH

	Dim rSalir As Rect : rSalir.Initialize(btnPausaSalirL, btnPausaSalirT, btnPausaSalirR, btnPausaSalirB)
	cvs.DrawRect(rSalir, Colors.RGB(140, 25, 25), True, 0)
	cvs.DrawRect(rSalir, Colors.RGB(255, 90, 90), False, 1.5dip)
	cvs.DrawText("✕ SALIR", (btnPausaSalirL + btnPausaSalirR) / 2, btnPausaSalirT + 20dip, _
                 Typeface.DEFAULT_BOLD, 10.5, Colors.White, "CENTER")
End Sub

' ── Getters para botón de Pausa del HUD ──
Public Sub GetBtnPausaL As Float
	Return btnPausaL
End Sub
Public Sub GetBtnPausaR As Float
	Return btnPausaR
End Sub
Public Sub GetBtnPausaT As Float
	Return btnPausaT
End Sub
Public Sub GetBtnPausaB As Float
	Return btnPausaB
End Sub

' ── Getters para botones del Modal de Pausa ──
Public Sub GetBtnPausaReanudarL As Float
	Return btnPausaReanudarL
End Sub
Public Sub GetBtnPausaReanudarR As Float
	Return btnPausaReanudarR
End Sub
Public Sub GetBtnPausaReanudarT As Float
	Return btnPausaReanudarT
End Sub
Public Sub GetBtnPausaReanudarB As Float
	Return btnPausaReanudarB
End Sub

Public Sub GetBtnPausaReiniciarL As Float
	Return btnPausaReiniciarL
End Sub
Public Sub GetBtnPausaReiniciarR As Float
	Return btnPausaReiniciarR
End Sub
Public Sub GetBtnPausaReiniciarT As Float
	Return btnPausaReiniciarT
End Sub
Public Sub GetBtnPausaReiniciarB As Float
	Return btnPausaReiniciarB
End Sub

Public Sub GetBtnPausaSalirL As Float
	Return btnPausaSalirL
End Sub
Public Sub GetBtnPausaSalirR As Float
	Return btnPausaSalirR
End Sub
Public Sub GetBtnPausaSalirT As Float
	Return btnPausaSalirT
End Sub
' ─────────────────────────────────────────────────────────────
'  INDICADORES VISUALES DE FOCO PARA GAMEPAD (AGENTE 8)
' ─────────────────────────────────────────────────────────────
Public Sub DibujarFocoCarta(indiceFoco As Int, tick As Int)
	If indiceFoco < 0 Or indiceFoco > 2 Then Return
	Dim fL As Float = 0
	Dim fR As Float = 0
	Dim fT As Float = 0
	Dim fB As Float = 0
	Select indiceFoco
		Case 0: fL = mC1L : fR = mC1R : fT = mC1T : fB = mC1B
		Case 1: fL = mC2L : fR = mC2R : fT = mC2T : fB = mC2B
		Case 2: fL = mC3L : fR = mC3R : fT = mC3T : fB = mC3B
	End Select

	Dim pulso As Int = 180 + Round(Sin(tick * 0.15) * 70)
	Dim rFoco As Rect
	rFoco.Initialize(fL - 4dip, fT - 4dip, fR + 4dip, fB + 4dip)
	cvs.DrawRect(rFoco, Colors.ARGB(pulso, 0, 240, 255), False, 3.5dip)

	cvs.DrawText("[ BOTÓN A : ELEGIR ]", (fL + fR) / 2, fB + 16dip, Typeface.DEFAULT_BOLD, 9.5, Colors.ARGB(pulso, 0, 255, 200), "CENTER")
End Sub

Public Sub DibujarFocoPausa(indiceFoco As Int, tick As Int)
	Dim fL As Float = 0
	Dim fR As Float = 0
	Dim fT As Float = 0
	Dim fB As Float = 0
	Select indiceFoco
		Case 0: fL = btnPausaReanudarL : fR = btnPausaReanudarR : fT = btnPausaReanudarT : fB = btnPausaReanudarB
		Case 1: fL = btnPausaReiniciarL : fR = btnPausaReiniciarR : fT = btnPausaReiniciarT : fB = btnPausaReiniciarB
		Case 2: fL = btnPausaSalirL : fR = btnPausaSalirR : fT = btnPausaSalirT : fB = btnPausaSalirB
		Case Else: Return
	End Select

	Dim pulso As Int = 180 + Round(Sin(tick * 0.15) * 70)
	Dim rFoco As Rect
	rFoco.Initialize(fL - 3dip, fT - 3dip, fR + 3dip, fB + 3dip)
	cvs.DrawRect(rFoco, Colors.ARGB(pulso, 255, 215, 0), False, 3dip)

	cvs.DrawText("[ BOTÓN A : SELECCIONAR ]", (fL + fR) / 2, fB + 14dip, Typeface.DEFAULT_BOLD, 8.5, Colors.ARGB(pulso, 255, 240, 150), "CENTER")
End Sub

Public Sub GetBtnPausaSalirB As Float
	Return btnPausaSalirB
End Sub

' ============================================================
' TEXTOS FLOTANTES DE COMBATE (DAMAGE POPUPS)
' ============================================================
Public Sub AgregarTextoFlotante(texto As String, x As Float, y As Float, color As Int, esCritico As Boolean)
	If textosFlotantes.IsInitialized == False Then textosFlotantes.Initialize
	If textosFlotantes.Size >= 15 Then
		textosFlotantes.RemoveAt(0)
	End If
	RegistrarImpactoProyectil(x, y + 6dip, IIf(esCritico, 2, 0))
	Dim tf As Map : tf.Initialize
	tf.Put("texto",   texto)
	tf.Put("x",       x)
	tf.Put("y",       y)
	tf.Put("color",   color)
	tf.Put("critico", esCritico)
	tf.Put("vida",    34)    ' duración en frames (~0.55s)
	tf.Put("vidaMax", 34)
	tf.Put("velY",    -1.9dip)
	textosFlotantes.Add(tf)
End Sub

Public Sub ActualizarTextosFlotantes
	For i = textosFlotantes.Size - 1 To 0 Step -1
		Dim tf As Map = textosFlotantes.Get(i)
		Dim v As Int = tf.Get("vida") - 1
		tf.Put("vida", v)
		If v <= 0 Then
			textosFlotantes.RemoveAt(i)
		Else
			Dim cy As Float = tf.Get("y") + tf.Get("velY")
			tf.Put("y", cy)
		End If
	Next
End Sub

Public Sub DibujarTextosFlotantes(camX As Float)
	For i = 0 To textosFlotantes.Size - 1
		Dim tf As Map = textosFlotantes.Get(i)
		Dim tx As Float = tf.Get("x") - camX
		Dim ty As Float = tf.Get("y")
		Dim texto As String = tf.Get("texto")
		Dim esCrit As Boolean = tf.Get("critico")
		Dim colBase As Int = tf.Get("color")
		Dim vida As Int = tf.Get("vida")
		Dim vidaM As Int = tf.Get("vidaMax")

		' Desvanecimiento de opacidad suave (Alpha Fade-out)
		Dim alpha As Int = Max(25, Min(255, Round(255 * (vida / vidaM))))

		If esCrit Then
			' ── IMPACTO CRÍTICO DORADO: Tamaño aumentado, sombra oscura y núcleo brillante ──
			Dim txtCrit As String = "CRIT! " & texto
			' Sombra profunda de alto contraste
			cvs.DrawText(txtCrit, tx + 1.8dip, ty + 1.8dip, Typeface.DEFAULT_BOLD, 13.0, Colors.ARGB(alpha, 0, 0, 0), "CENTER")
			' Halo dorado cálido
			cvs.DrawText(txtCrit, tx, ty, Typeface.DEFAULT_BOLD, 13.0, Colors.ARGB(alpha, 255, 205, 30), "CENTER")
			' Núcleo luminoso amarillo pálido
			cvs.DrawText(txtCrit, tx, ty - 0.8dip, Typeface.DEFAULT_BOLD, 11.5, Colors.ARGB(alpha, 255, 255, 210), "CENTER")
		Else
			' ── TEXTO ESTÁNDAR / ELEMENTAL / CURACIÓN ──
			' Sombra sutil
			cvs.DrawText(texto, tx + 1.2dip, ty + 1.2dip, Typeface.DEFAULT_BOLD, 10.0, Colors.ARGB(alpha, 0, 0, 0), "CENTER")
			' Color asignado
			cvs.DrawText(texto, tx, ty, Typeface.DEFAULT_BOLD, 10.0, colBase, "CENTER")
		End If
	Next
End Sub

' ============================================================
' SACUDIDA DE PANTALLA (SCREEN SHAKE)
' ============================================================
Public Sub AplicarShake(intensidad As Float, duracion As Int)
	shakeIntensidad = intensidad
	shakeTimer      = duracion
	If duracion >= 5 Then Starter.Vibrar(18)
End Sub

Public Sub GetShakeOffsetX As Float
	If shakeTimer > 0 Then
		shakeTimer = shakeTimer - 1
		Return (Rnd(-100, 100) / 100.0) * shakeIntensidad
	End If
	Return 0.0
End Sub

Public Sub GetShakeOffsetY As Float
	If shakeTimer > 0 Then
		Return (Rnd(-100, 100) / 100.0) * (shakeIntensidad * 0.7)
	End If
	Return 0.0
End Sub

' ============================================================
' DROPS DE ENERGÍA Y SALUD CON ATRACCIÓN MAGNÉTICA
' ============================================================
Public Sub SpawnDrop(x As Float, y As Float, sueloY As Float)
	' 30% de probabilidad de drop al morir un enemigo
	If Rnd(1, 101) > 30 Then Return

	' 80% pequeña (+2 HP), 20% grande (+6 HP)
	Dim esGrande As Boolean = (Rnd(1, 101) <= 20)
	Dim valor As Int = IIf(esGrande, 6, 2)

	Dim d As Map : d.Initialize
	d.Put("x",        x)
	d.Put("y",        y)
	d.Put("velY",     -4.5)   ' Salto inicial
	d.Put("velX",     (Rnd(-25, 25) / 10.0))
	d.Put("valor",    valor)
	d.Put("grande",   esGrande)
	d.Put("sueloY",   sueloY)
	d.Put("vida",     420)    ' dura 7 segundos antes de desvanecerse
	drops.Add(d)
End Sub

Public Sub ActualizarDrops(pX As Float, pY As Float, pW As Int, pH As Int, sueloY As Float) As Int
	Dim curacionTotal As Int = 0
	Dim centroPX As Float = pX + pW / 2
	Dim centroPY As Float = pY + pH / 2

	For i = drops.Size - 1 To 0 Step -1
		Dim d As Map = drops.Get(i)
		Dim dx As Float = d.Get("x")
		Dim dy As Float = d.Get("y")
		Dim vx As Float = d.Get("velX")
		Dim vy As Float = d.Get("velY")
		Dim vida As Int = d.Get("vida") - 1
		d.Put("vida", vida)

		If vida <= 0 Then
			drops.RemoveAt(i)
			Continue
		End If

		' Gravedad y física de rebote en suelo
		vy = vy + 0.38
		dy = dy + vy
		dx = dx + vx
		If dy >= sueloY - 14dip Then
			dy = sueloY - 14dip
			vy = 0
			vx = vx * 0.75
		End If

		' ATRACCIÓN MAGNÉTICA HACIA MEGA MAN (radio 140px)
		Dim dist As Float = Sqrt(Power(dx - centroPX, 2) + Power(dy - centroPY, 2))
		If dist < 140dip Then
			Dim dirX As Float = (centroPX - dx) / Max(1, dist)
			Dim dirY As Float = (centroPY - dy) / Max(1, dist)
			dx = dx + dirX * 7.5dip
			dy = dy + dirY * 7.5dip
		End If

		' RECOGIDA AL CONTACTO
		If dist < 26dip Then
			Dim val As Int = d.Get("valor")
			curacionTotal = curacionTotal + val
			' Spawn número verde flotante de curación
			AgregarTextoFlotante("+" & val & " HP", centroPX, centroPY - 12dip, Colors.RGB(50, 255, 120), False)
			drops.RemoveAt(i)
			Continue
		End If

		d.Put("x", dx)
		d.Put("y", dy)
		d.Put("velX", vx)
		d.Put("velY", vy)
	Next

	Return curacionTotal
End Sub

Public Sub DibujarDrops(camX As Float, tick As Int)
	For i = 0 To drops.Size - 1
		Dim d As Map = drops.Get(i)
		Dim dx As Float = d.Get("x") - camX
		Dim dy As Float = d.Get("y")
		Dim grande As Boolean = d.Get("grande")
		Dim vida As Int = d.Get("vida")

		' Parpadeo cuando está por expirar
		If vida < 90 And (vida Mod 6 < 3) Then Continue

		Dim rad As Float = IIf(grande, 11dip, 7dip)
		Dim pulso As Float = Sin(tick * 0.15) * 1.5dip

		' Resplandor exterior
		cvs.DrawCircle(dx, dy, rad + 4dip + pulso, Colors.ARGB(110, 0, 220, 255), True, 0)
		' Cápsula exterior
		cvs.DrawCircle(dx, dy, rad, Colors.RGB(20, 160, 255), True, 0)
		cvs.DrawCircle(dx, dy, rad, Colors.White, False, 1.5dip)
		' Núcleo de plasma verde esmeralda o cian brillante
		Dim colNucleo As Int = IIf(grande, Colors.RGB(80, 255, 120), Colors.White)
		cvs.DrawCircle(dx, dy, rad * 0.5, colNucleo, True, 0)
	Next
End Sub

' ============================================================
' BANNER EMERGENTE DE LOGROS DESBLOQUEADOS
' ============================================================
Public Sub MostrarBannerLogro(titulo As String)
	bannerLogroTexto = titulo
	bannerLogroTimer = 180   ' 3 segundos en pantalla
	Starter.Vibrar(35)
End Sub

Public Sub DibujarBannerLogro(anchoPantalla As Float)
	If bannerLogroTimer <= 0 Then Return
	bannerLogroTimer = bannerLogroTimer - 1
	Dim bW As Float = Min(anchoPantalla * 0.70, 360dip)
	Dim bH As Float = 38dip
	Dim bX As Float = (anchoPantalla - bW) / 2
	Dim bY As Float = 14dip

	Dim rBanner As Rect : rBanner.Initialize(bX, bY, bX + bW, bY + bH)
	cvs.DrawRect(rBanner, Colors.ARGB(230, 8, 16, 38), True, 0)
	cvs.DrawRect(rBanner, Colors.RGB(255, 215, 0), False, 1.5dip)
	cvs.DrawText("✦ LOGRO DESBLOQUEADO ✦", anchoPantalla / 2, bY + 14dip, Typeface.DEFAULT_BOLD, 9.5, Colors.RGB(255, 215, 0), "CENTER")
	cvs.DrawText(bannerLogroTexto, anchoPantalla / 2, bY + 29dip, Typeface.DEFAULT_BOLD, 11, Colors.White, "CENTER")
End Sub

' ============================================================
' SISTEMA DE DIÁLOGO TIPO MEGA MAN X
' ============================================================
Public Sub DibujarDialogoMegaManX(emisor As String, textoVisible As String, _
                                  colorEmisor As Int, anchoPantalla As Float, _
                                  altoPantalla As Float, tick As Int, _
                                  terminado As Boolean)
	' 1. Velo sutil sobre el juego pausado
	Dim rVelo As Rect
	rVelo.Initialize(0, 0, anchoPantalla, altoPantalla)
	cvs.DrawRect(rVelo, Colors.ARGB(120, 2, 6, 16), True, 0)

	' 2. Dimensiones y posición del HUD inferior de transmisión
	Dim boxW As Float = anchoPantalla * 0.90
	Dim boxH As Float = Min(128dip, altoPantalla * 0.38)
	Dim boxX As Float = (anchoPantalla - boxW) / 2
	Dim boxY As Float = altoPantalla - boxH - 16dip

	' Sombra proyectada
	Dim rSom As Rect
	rSom.Initialize(boxX + 4dip, boxY + 4dip, boxX + boxW + 4dip, boxY + boxH + 4dip)
	cvs.DrawRect(rSom, Colors.ARGB(160, 0, 0, 0), True, 0)

	' Marco cibernético azul oscuro translúcido
	Dim rBox As Rect
	rBox.Initialize(boxX, boxY, boxX + boxW, boxY + boxH)
	cvs.DrawRect(rBox, Colors.ARGB(240, 8, 16, 32), True, 0)

	' Scanlines horizontales estilo pantalla CRT / comunicador Reploid
	Dim slY As Float
	For slY = boxY + 4dip To boxY + boxH - 4dip Step 6dip
		cvs.DrawLine(boxX + 2dip, slY, boxX + boxW - 2dip, slY, Colors.ARGB(18, 0, 220, 255), 1dip)
	Next

	' Borde exterior neón cian
	Dim colBorde As Int = Colors.ARGB(220, 0, 210, 255)
	cvs.DrawRect(rBox, colBorde, False, 2dip)

	' Biseles en esquinas (tech brackets MMX)
	Dim bsz As Float = 14dip
	cvs.DrawLine(boxX, boxY, boxX + bsz, boxY, Colors.White, 2.5dip)
	cvs.DrawLine(boxX, boxY, boxX, boxY + bsz, Colors.White, 2.5dip)
	cvs.DrawLine(boxX + boxW, boxY, boxX + boxW - bsz, boxY, Colors.White, 2.5dip)
	cvs.DrawLine(boxX + boxW, boxY, boxX + boxW, boxY + bsz, Colors.White, 2.5dip)
	cvs.DrawLine(boxX, boxY + boxH, boxX + bsz, boxY + boxH, Colors.White, 2.5dip)
	cvs.DrawLine(boxX, boxY + boxH, boxX, boxY + boxH - bsz, Colors.White, 2.5dip)
	cvs.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW - bsz, boxY + boxH, Colors.White, 2.5dip)
	cvs.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW, boxY + boxH - bsz, Colors.White, 2.5dip)

	' 3. Barra de cabecera: Canal táctico
	Dim hdrH As Float = 24dip
	Dim rHdr As Rect
	rHdr.Initialize(boxX + 2dip, boxY + 2dip, boxX + boxW - 2dip, boxY + hdrH)
	cvs.DrawRect(rHdr, Colors.ARGB(180, 6, 28, 52), True, 0)
	cvs.DrawLine(boxX, boxY + hdrH, boxX + boxW, boxY + hdrH, colBorde, 1.5dip)

	' Indicador "REC" parpadeante
	Dim parpadeo As Boolean = (tick Mod 30) < 15
	Dim colRec As Int = IIf(parpadeo, Colors.Red, Colors.ARGB(120, 180, 0, 0))
	cvs.DrawCircle(boxX + 12dip, boxY + hdrH / 2, 4dip, colRec, True, 0)
	cvs.DrawText("COMMS // TRANSMISIÓN TÁCTICA", boxX + 22dip, boxY + 16dip, Typeface.MONOSPACE, 8.5, Colors.ARGB(230, 0, 230, 255), "LEFT")

	' Tag de Identificación del Emisor
	Dim tagW As Float = Min(240dip, boxW * 0.46)
	Dim rTag As Rect
	rTag.Initialize(boxX + boxW - tagW - 6dip, boxY + 3dip, boxX + boxW - 6dip, boxY + hdrH - 2dip)
	cvs.DrawRect(rTag, Colors.ARGB(220, 10, 22, 38), True, 0)
	cvs.DrawRect(rTag, colorEmisor, False, 1.5dip)
	cvs.DrawText(emisor, boxX + boxW - tagW / 2 - 6dip, boxY + 16dip, Typeface.DEFAULT_BOLD, 8.5, colorEmisor, "CENTER")

	' 4. Cuerpo de Texto con máquina de escribir
	Dim lineas As List = DividirTextoEnLineas(textoVisible, 52)
	Dim textStartY As Float = boxY + hdrH + 18dip
	Dim l As Int
	For l = 0 To Min(3, lineas.Size - 1)
		Dim linStr As String = lineas.Get(l)
		cvs.DrawText(linStr, boxX + 16dip + 1dip, textStartY + l * 18dip + 1dip, Typeface.MONOSPACE, 11, Colors.Black, "LEFT")
		cvs.DrawText(linStr, boxX + 16dip, textStartY + l * 18dip, Typeface.MONOSPACE, 11, Colors.RGB(240, 248, 255), "LEFT")
	Next

	' 5. Indicador interactivo de avance estilo MMX
	Dim btnPromptY As Float = boxY + boxH - 10dip
	If terminado Then
		Dim pulsoPrompt As Int = 180 + Round(Sin(tick * 0.16) * 75)
		Dim promptTxt As String = "[ TOCAR PANTALLA PARA AVANZAR ▼ ]"
		cvs.DrawText(promptTxt, boxX + boxW - 14dip, btnPromptY, Typeface.DEFAULT_BOLD, 9, Colors.ARGB(pulsoPrompt, 255, 215, 0), "RIGHT")
	Else
		cvs.DrawText("[ TOCAR PARA OMITIR ▶▶ ]", boxX + boxW - 14dip, btnPromptY, Typeface.DEFAULT_BOLD, 8.5, Colors.ARGB(150, 0, 220, 255), "RIGHT")
	End If
End Sub

Private Sub DividirTextoEnLineas(texto As String, maxCaracteres As Int) As List
	Dim lineas As List : lineas.Initialize
	If texto = "" Then Return lineas

	Dim palabras() As String = Regex.Split(" ", texto)
	Dim lineaActual As String = ""
	Dim i As Int
	For i = 0 To palabras.Length - 1
		Dim pal As String = palabras(i)
		If lineaActual = "" Then
			lineaActual = pal
		Else If (lineaActual & " " & pal).Length <= maxCaracteres Then
			lineaActual = lineaActual & " " & pal
		Else
			lineas.Add(lineaActual)
			lineaActual = pal
		End If
	Next
	If lineaActual <> "" Then lineas.Add(lineaActual)
	Return lineas
End Sub

Public Sub GetBtnMapaIniciarL As Float
	Return btnMapaIniciarL
End Sub

Public Sub GetBtnMapaIniciarR As Float
	Return btnMapaIniciarR
End Sub

Public Sub GetBtnMapaIniciarT As Float
	Return btnMapaIniciarT
End Sub

Public Sub GetBtnMapaIniciarB As Float
	Return btnMapaIniciarB
End Sub

' ============================================================
'  SALA DIDÁCTICA ESTILO CUPHEAD (ENTRENAMIENTO PURO)
' ============================================================
Public Sub DibujarTutorialCuphead(j As ClaseJugador, camX As Float, anchoPantalla As Float, altoPantalla As Float, sueloY As Float, tick As Int, plataformas As List, puertaX As Float)
	jugador = j
	' 1. Fondo de papel pergamino / cuaderno de bocetos retro
	Dim rPant As Rect : rPant.Initialize(0, 0, anchoPantalla, altoPantalla)
	cvs.DrawRect(rPant, Colors.RGB(246, 243, 235), True, 0)

	' Líneas sutiles de cuadrícula de libreta
	Dim gx As Float
	Dim stepX As Float = 60dip
	Dim offX As Float = (camX Mod stepX)
	For gx = -offX To anchoPantalla Step stepX
		cvs.DrawLine(gx, 0, gx, altoPantalla, Colors.ARGB(25, 120, 110, 95), 1dip)
	Next
	Dim gy As Float
	For gy = 0 To altoPantalla Step stepX
		cvs.DrawLine(0, gy, anchoPantalla, gy, Colors.ARGB(25, 120, 110, 95), 1dip)
	Next

	' 2. Suelo dibujado con estilo lápiz / carboncillo
	cvs.DrawLine(0, sueloY, anchoPantalla, sueloY, Colors.RGB(45, 45, 50), 4dip)
	' Achurado diagonal del suelo
	Dim hx As Float
	For hx = -(camX Mod 18dip) To anchoPantalla Step 18dip
		cvs.DrawLine(hx, sueloY, hx + 12dip, sueloY + 22dip, Colors.ARGB(140, 70, 70, 75), 2dip)
	Next

	' 3. Título general de la sala de entrenamiento
	Dim titleX As Float = 120 - camX
	If titleX > -300 And titleX < anchoPantalla + 300 Then
		cvs.DrawText("LABORATORIO DE ENTRENAMIENTO", titleX, 65dip, Typeface.DEFAULT_BOLD, 16, Colors.RGB(40, 40, 45), "LEFT")
		cvs.DrawText("REPLIKETTLE // DOMINIO DE MECÁNICAS BÁSICAS", titleX, 85dip, Typeface.MONOSPACE, 10, Colors.RGB(110, 110, 120), "LEFT")
	End If

	' 4. Dibujar los obstáculos geométricos rotulados (Cubo, Cilindro, etc.)
	If plataformas.IsInitialized Then
		Dim i As Int
		For i = 0 To plataformas.Size - 1
			Dim plat As Map = plataformas.Get(i)
			Dim px As Float = plat.Get("x") - camX
			Dim py As Float = plat.Get("y")
			Dim pw As Float = plat.Get("w")
			Dim ph As Float = plat.Get("h")
			Dim pTipo As String = plat.Get("tipo")

			If px + pw < -100 Or px > anchoPantalla + 100 Then Continue

			If pTipo = "CUBO" Then
				' ── CUBO 3D DE SALTO ──
				' Cara frontal
				Dim rCuboF As Rect : rCuboF.Initialize(px, py, px + pw, py + ph)
				cvs.DrawRect(rCuboF, Colors.RGB(215, 215, 220), True, 0)
				cvs.DrawRect(rCuboF, Colors.RGB(40, 40, 45), False, 3dip)
				' Cara superior (isométrica)
				Dim pathTop As Path : pathTop.Initialize(px, py)
				pathTop.LineTo(px + 20dip, py - 16dip)
				pathTop.LineTo(px + pw + 20dip, py - 16dip)
				pathTop.LineTo(px + pw, py)
				pathTop.LineTo(px, py)
				cvs.DrawPath(pathTop, Colors.RGB(235, 235, 240), True, 0)
				cvs.DrawPath(pathTop, Colors.RGB(40, 40, 45), False, 2.5dip)
				' Cara lateral derecha
				Dim pathSide As Path : pathSide.Initialize(px + pw, py)
				pathSide.LineTo(px + pw + 20dip, py - 16dip)
				pathSide.LineTo(px + pw + 20dip, py + ph - 16dip)
				pathSide.LineTo(px + pw, py + ph)
				pathSide.LineTo(px + pw, py)
				cvs.DrawPath(pathSide, Colors.RGB(175, 175, 185), True, 0)
				cvs.DrawPath(pathSide, Colors.RGB(40, 40, 45), False, 2.5dip)

				' Rotulación didáctica estilo Cuphead
				Dim midCX As Float = px + pw / 2
				cvs.DrawCircle(midCX, py - 65dip, 14dip, Colors.RGB(35, 35, 40), True, 0)
				cvs.DrawText("A", midCX, py - 60dip, Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")
				cvs.DrawText("JUMP", midCX, py - 42dip, Typeface.DEFAULT_BOLD, 12, Colors.RGB(35, 35, 40), "CENTER")
				cvs.DrawText("TAP FOR SHORT -", midCX, py - 30dip, Typeface.DEFAULT, 9, Colors.RGB(80, 80, 90), "CENTER")
				cvs.DrawText("HOLD FOR HIGH JUMP", midCX, py - 20dip, Typeface.DEFAULT, 9, Colors.RGB(80, 80, 90), "CENTER")

				' Flecha curva de trayectoria de salto
				cvs.DrawLine(px - 35dip, py + 10dip, px - 15dip, py - 35dip, Colors.RGB(40, 40, 45), 2.5dip)
				cvs.DrawLine(px - 15dip, py - 35dip, midCX, py - 25dip, Colors.RGB(40, 40, 45), 2.5dip)
				cvs.DrawLine(midCX, py - 25dip, px + pw + 25dip, py + 10dip, Colors.RGB(40, 40, 45), 2.5dip)

			Else If pTipo = "CILINDRO" Then
				' ── CILINDRO ALTO DE DASH Y WALL KICK ──
				Dim rCilF As Rect : rCilF.Initialize(px, py, px + pw, py + ph)
				cvs.DrawRect(rCilF, Colors.RGB(200, 200, 210), True, 0)
				cvs.DrawRect(rCilF, Colors.RGB(40, 40, 45), False, 3dip)
				' Tapa elíptica superior
				Dim rTopEl As Rect : rTopEl.Initialize(px, py - 14dip, px + pw, py + 14dip)
				cvs.DrawOval(rTopEl, Colors.RGB(230, 230, 238), True, 0)
				cvs.DrawOval(rTopEl, Colors.RGB(40, 40, 45), False, 2.5dip)

				' Rotulación superior (DASH)
				Dim midCilX As Float = px + pw / 2
				cvs.DrawCircle(midCilX, py - 60dip, 14dip, Colors.RGB(35, 35, 40), True, 0)
				cvs.DrawText("Y", midCilX, py - 55dip, Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")
				cvs.DrawText("DASH", midCilX, py - 38dip, Typeface.DEFAULT_BOLD, 12, Colors.RGB(35, 35, 40), "CENTER")
				cvs.DrawText("QUICK EVADE ON", midCilX, py - 26dip, Typeface.DEFAULT, 9, Colors.RGB(80, 80, 90), "CENTER")
				cvs.DrawText("GROUND OR AIR", midCilX, py - 16dip, Typeface.DEFAULT, 9, Colors.RGB(80, 80, 90), "CENTER")
				' Flecha horizontal de dash
				cvs.DrawLine(midCilX + 25dip, py - 58dip, midCilX + 65dip, py - 58dip, Colors.RGB(40, 40, 45), 3dip)
				cvs.DrawLine(midCilX + 55dip, py - 64dip, midCilX + 65dip, py - 58dip, Colors.RGB(40, 40, 45), 3dip)
				cvs.DrawLine(midCilX + 55dip, py - 52dip, midCilX + 65dip, py - 58dip, Colors.RGB(40, 40, 45), 3dip)

				' Rotulación en el muro lateral (WALL KICK)
				cvs.DrawText("WALL KICK", px - 10dip, py + ph * 0.40, Typeface.DEFAULT_BOLD, 10, Colors.RGB(30, 30, 35), "RIGHT")
				cvs.DrawText("SLIDE DOWN WALL &", px - 10dip, py + ph * 0.40 + 13dip, Typeface.DEFAULT, 8.5, Colors.RGB(70, 70, 80), "RIGHT")
				cvs.DrawText("TAP JUMP TO CLIMB", px - 10dip, py + ph * 0.40 + 25dip, Typeface.DEFAULT, 8.5, Colors.RGB(70, 70, 80), "RIGHT")
				' Flechas de rebote en zig-zag
				cvs.DrawLine(px - 14dip, py + ph * 0.75, px - 2dip, py + ph * 0.60, Colors.RGB(0, 160, 220), 3dip)
				cvs.DrawLine(px - 2dip, py + ph * 0.60, px - 22dip, py + ph * 0.45, Colors.RGB(0, 160, 220), 3dip)
				cvs.DrawLine(px - 22dip, py + ph * 0.45, px - 2dip, py + ph * 0.30, Colors.RGB(0, 160, 220), 3dip)
			End If
		Next
	End If

	' 5. Rotulación didáctica de DISPARO (X SHOOT)
	Dim shootSecX As Float = 1150 - camX
	If shootSecX > -200 And shootSecX < anchoPantalla + 200 Then
		cvs.DrawCircle(shootSecX, sueloY - 240dip, 14dip, Colors.RGB(35, 35, 40), True, 0)
		cvs.DrawText("X", shootSecX, sueloY - 235dip, Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")
		cvs.DrawText("SHOOT", shootSecX, sueloY - 215dip, Typeface.DEFAULT_BOLD, 12, Colors.RGB(35, 35, 40), "CENTER")
		cvs.DrawText("TAP FOR RAPID FIRE", shootSecX, sueloY - 200dip, Typeface.DEFAULT, 9, Colors.RGB(80, 80, 90), "CENTER")
		cvs.DrawText("HOLD TO CHARGE BUSTER", shootSecX, sueloY - 188dip, Typeface.DEFAULT_BOLD, 9, Colors.RGB(0, 130, 200), "CENTER")
	End If

	' 6. Rotulación de GIGA ATTACK
	Dim gigaSecX As Float = 1550 - camX
	If gigaSecX > -200 And gigaSecX < anchoPantalla + 200 Then
		cvs.DrawCircle(gigaSecX, sueloY - 240dip, 14dip, Colors.RGB(200, 30, 30), True, 0)
		cvs.DrawText("G", gigaSecX, sueloY - 235dip, Typeface.DEFAULT_BOLD, 12, Colors.White, "CENTER")
		cvs.DrawText("GIGA ATTACK", gigaSecX, sueloY - 215dip, Typeface.DEFAULT_BOLD, 12, Colors.RGB(180, 20, 20), "CENTER")
		cvs.DrawText("MASSIVE SCREEN BLAST", gigaSecX, sueloY - 200dip, Typeface.DEFAULT, 9, Colors.RGB(80, 80, 90), "CENTER")
		cvs.DrawText("PRESS WHEN BAR IS FULL", gigaSecX, sueloY - 188dip, Typeface.DEFAULT_BOLD, 9, Colors.RGB(220, 120, 0), "CENTER")
	End If

	' 7. Compuerta final de salida (EXIT DOOR)
	Dim pDoorX As Float = puertaX - camX
	If pDoorX > -150 And pDoorX < anchoPantalla + 150 Then
		Dim rDoor As Rect : rDoor.Initialize(pDoorX - 35dip, sueloY - 150dip, pDoorX + 35dip, sueloY)
		cvs.DrawRect(rDoor, Colors.RGB(50, 50, 55), True, 0)
		cvs.DrawRect(rDoor, Colors.RGB(255, 215, 0), False, 3.5dip)
		' Luz parpadeante dentro de la puerta
		Dim flashD As Int = 180 + Round(Sin(tick * 0.15) * 60)
		cvs.DrawCircle(pDoorX, sueloY - 80dip, 22dip, Colors.ARGB(flashD, 0, 230, 255), True, 0)
		cvs.DrawText("EXIT", pDoorX, sueloY - 160dip, Typeface.DEFAULT_BOLD, 12, Colors.RGB(40, 40, 45), "CENTER")
		cvs.DrawText("COMPUERTA A LA CAMPAÑA", pDoorX, sueloY - 173dip, Typeface.DEFAULT_BOLD, 8.5, Colors.RGB(0, 120, 180), "CENTER")
	End If

End Sub

' ============================================================
'  MAPA OVERWORLD INTERACTIVO (SIN LÍNEAS PUNTEADAS, TOKENS ACUMULATIVOS GRANDES)
' ============================================================
Public Sub DibujarMapaOverworld(nivelActual As Int, nivelCompletado As Int, tick As Int, anchoPantalla As Float, altoPantalla As Float, tRecorrido As Float)
	Dim idxNivel As Int = Min(4, Max(0, nivelActual))

	' 1. Fondo del Mapa: Imagen de referencia (que ya contiene los pedestales y paisajes ilustrados)
	If imgMapaMundo.IsInitialized Then
		Dim rMap As Rect : rMap.Initialize(0, 0, anchoPantalla, altoPantalla)
		cvs.DrawBitmap(imgMapaMundo, Null, rMap)
	Else
		' Paisaje procedural fallback si no existiera la imagen
		Dim rCielo As Rect : rCielo.Initialize(0, 0, anchoPantalla, altoPantalla)
		cvs.DrawRect(rCielo, Colors.RGB(212, 236, 246), True, 0)
		DibujarBrujulaNauticaRetro(48dip, 48dip, tick)
	End If

	' 2. Coordenadas Exactas de los 5 Puntos de Control sobre los pedestales
	Dim nodosX(5) As Float
	Dim nodosY(5) As Float
	nodosX(0) = anchoPantalla * 0.1758 : nodosY(0) = altoPantalla * 0.7908  ' P0: Autopista Central
	nodosX(1) = anchoPantalla * 0.4073 : nodosY(1) = altoPantalla * 0.5845  ' P1: Fundición de Crusher
	nodosX(2) = anchoPantalla * 0.5710 : nodosY(2) = altoPantalla * 0.3653  ' P2: Fortaleza de Titan (Cantera)
	nodosX(3) = anchoPantalla * 0.6758 : nodosY(3) = altoPantalla * 0.6862  ' P3: Matriz de Phantom (Domo)
	nodosX(4) = anchoPantalla * 0.8645 : nodosY(4) = altoPantalla * 0.3911  ' P4: Palacio de Sigma (Castillo)

	' 3. Lazy Load seguro de mapa_token_megaman si aún no estuviese inicializado
	If imgTokenMegaMan.IsInitialized == False Then
		Try
			imgTokenMegaMan = LoadBitmap(File.DirAssets, "mapa_token_megaman.png")
		Catch
			Try
				imgTokenMegaMan = LoadBitmap(File.DirAssets, "mapa_tocken_megaman.png")
			Catch
				Try
					imgTokenMegaMan = LoadBitmap(File.DirAssets, "mapa_token_x.png")
				Catch
				End Try
			End Try
		End Try
	End If

	' 4. DIBUJAR TOKENS DE MEGA MAN EN TODOS LOS NIVELES SUPERADOS Y EN EL ACTUAL
	' El token del nivel 0 queda pintado en su posición y se pinta otro token nuevo en la siguiente posición
	For n = 0 To idxNivel
		Dim nx As Float = nodosX(n)
		Dim ny As Float = nodosY(n)

		' Tamaño grande optimizado para cubrir el pedestal de madera con sus márgenes
		Dim tokenW As Float = 108dip
		Dim tokenH As Float = 60dip

		If imgTokenMegaMan.IsInitialized Then
			If imgTokenMegaMan.Width > 0 Then
				tokenH = tokenW * (imgTokenMegaMan.Height / imgTokenMegaMan.Width)
			End If

			' El nivel activo tiene un aura pulsante neón
			If n = idxNivel Then
				Dim pulsoR As Float = 30dip + Round(Sin(tick * 0.22) * 3dip)
				Dim pulsoAlfa As Int = 110 + Round(Sin(tick * 0.22) * 60)
				cvs.DrawCircle(nx, ny, pulsoR + 4dip, Colors.ARGB(pulsoAlfa, 0, 235, 255), False, 2.5dip)
			End If

			Dim rToken As Rect
			rToken.Initialize(nx - tokenW / 2, ny - tokenH / 2, nx + tokenW / 2, ny + tokenH / 2)
			cvs.DrawBitmap(imgTokenMegaMan, Null, rToken)

		Else
			' Fallback procedural si la imagen no se encontrara
			Dim pulsoAlfa As Int = 140 + Round(Sin(tick * 0.22) * 70)
			cvs.DrawCircle(nx, ny, 24dip, Colors.RGB(25, 38, 55), True, 0)
			cvs.DrawCircle(nx, ny, 24dip, Colors.ARGB(pulsoAlfa, 0, 225, 255), False, 2.5dip)
			cvs.DrawCircle(nx, ny, 15dip, Colors.RGB(200, 25, 20), True, 0)
			cvs.DrawText("X", nx, ny + 7dip, Typeface.DEFAULT_BOLD, 15, Colors.RGB(0, 240, 255), "CENTER")
		End If
	Next

	' 5. Mega Man corriendo entre niveles durante la transición post-jefe
	Dim segEnCurso As Int = idxNivel - 1
	If segEnCurso >= 0 And tRecorrido < 1.0 Then
		Dim s0X() As Float = Array As Float(0.2258, 0.2435, 0.2597, 0.2758, 0.3048, 0.3468, 0.3645)
		Dim s0Y() As Float = Array As Float(0.7450, 0.7192, 0.7249, 0.7221, 0.6819, 0.6418, 0.6361)

		Dim s1X() As Float = Array As Float(0.4500, 0.4710, 0.4919, 0.5032, 0.5129, 0.5242, 0.5306)
		Dim s1Y() As Float = Array As Float(0.5272, 0.4842, 0.4728, 0.4413, 0.4327, 0.4155, 0.4011)

		Dim s2X() As Float = Array As Float(0.5774, 0.5839, 0.6177, 0.6290, 0.6387, 0.6468)
		Dim s2Y() As Float = Array As Float(0.4097, 0.4670, 0.5215, 0.5731, 0.5960, 0.6390)

		Dim s3X() As Float = Array As Float(0.7032, 0.7242, 0.7403, 0.7581, 0.7758, 0.7968, 0.8129)
		Dim s3Y() As Float = Array As Float(0.6562, 0.6275, 0.5960, 0.5645, 0.5530, 0.5244, 0.4728)

		Dim runXs() As Float
		Dim runYs() As Float
		Select Case segEnCurso
			Case 0: runXs = s0X : runYs = s0Y
			Case 1: runXs = s1X : runYs = s1Y
			Case 2: runXs = s2X : runYs = s2Y
			Case Else: runXs = s3X : runYs = s3Y
		End Select

		Dim totWp As Int = runXs.Length + 2
		Dim tGlobal As Float = tRecorrido * (totWp - 1)
		Dim wpIdx As Int = Min(totWp - 2, Floor(tGlobal))
		Dim fracWp As Float = tGlobal - wpIdx

		Dim pX1 As Float, pY1 As Float, pX2 As Float, pY2 As Float
		If wpIdx = 0 Then
			pX1 = nodosX(segEnCurso) : pY1 = nodosY(segEnCurso)
		Else
			pX1 = runXs(wpIdx - 1) * anchoPantalla : pY1 = runYs(wpIdx - 1) * altoPantalla
		End If

		If wpIdx + 1 = totWp - 1 Then
			pX2 = nodosX(idxNivel) : pY2 = nodosY(idxNivel)
		Else
			pX2 = runXs(wpIdx) * anchoPantalla : pY2 = runYs(wpIdx) * altoPantalla
		End If

		Dim mmX As Float = pX1 + (pX2 - pX1) * fracWp
		Dim mmY As Float = pY1 + (pY2 - pY1) * fracWp
		Dim miraDerecha As Boolean = (pX2 >= pX1)

		' Dibujar avatar de Mega Man
		Dim puedeAnimRun As Boolean = False
		If animRun <> Null Then
			If animRun.IsInitialized Then puedeAnimRun = True
		End If
		If puedeAnimRun Then
			animRun.Update
			cvs.DrawCircle(mmX, mmY + 2dip, 12dip, Colors.ARGB(110, 0, 0, 0), True, 0)
			Dim rMM As Rect : rMM.Initialize(mmX - 20dip, mmY - 46dip, mmX + 20dip, mmY)
			animRun.Draw(cvs, rMM, miraDerecha)
		Else
			cvs.DrawCircle(mmX, mmY + 2dip, 11dip, Colors.ARGB(100, 0, 0, 0), True, 0)
			cvs.DrawCircle(mmX, mmY - 20dip, 15dip, Colors.RGB(0, 140, 240), True, 0)
			cvs.DrawCircle(mmX, mmY - 20dip, 15dip, Colors.White, False, 2.5dip)
			cvs.DrawCircle(mmX + 4dip, mmY - 22dip, 4dip, Colors.Cyan, True, 0)
		End If
	End If

	' Reseteo seguro de coordenadas del botón de inicio para evitar toques fantasmas
	btnMapaIniciarL = 0
	btnMapaIniciarR = 0
	btnMapaIniciarT = 0
	btnMapaIniciarB = 0

End Sub

' ============================================================
'  ROSA DE LOS VIENTOS / BRÚJULA NÁUTICA RETRO
' ============================================================
Private Sub DibujarBrujulaNauticaRetro(compX As Float, compY As Float, tick As Int)
	Dim rComp As Float = 24dip
	cvs.DrawCircle(compX + 2dip, compY + 2dip, rComp, Colors.ARGB(100, 0, 0, 0), True, 0)
	cvs.DrawCircle(compX, compY, rComp, Colors.RGB(165, 125, 50), True, 0)
	cvs.DrawCircle(compX, compY, rComp, Colors.RGB(40, 30, 20), False, 2.5dip)
	cvs.DrawCircle(compX, compY, rComp - 3dip, Colors.RGB(250, 244, 225), True, 0)
	cvs.DrawCircle(compX, compY, rComp - 3dip, Colors.RGB(180, 150, 90), False, 1.5dip)

	Dim pathN As Path : pathN.Initialize(compX, compY - 17dip)
	pathN.LineTo(compX + 4dip, compY)
	pathN.LineTo(compX - 4dip, compY)
	pathN.LineTo(compX, compY - 17dip)
	cvs.DrawPath(pathN, Colors.RGB(215, 35, 30), True, 0)
	cvs.DrawPath(pathN, Colors.RGB(40, 30, 20), False, 1.2dip)

	Dim pathS As Path : pathS.Initialize(compX, compY + 17dip)
	pathS.LineTo(compX + 4dip, compY)
	pathS.LineTo(compX - 4dip, compY)
	pathS.LineTo(compX, compY + 17dip)
	cvs.DrawPath(pathS, Colors.RGB(50, 55, 65), True, 0)
	cvs.DrawPath(pathS, Colors.RGB(40, 30, 20), False, 1.2dip)

	Dim pathE As Path : pathE.Initialize(compX + 17dip, compY)
	pathE.LineTo(compX, compY - 4dip)
	pathE.LineTo(compX, compY + 4dip)
	pathE.LineTo(compX + 17dip, compY)
	cvs.DrawPath(pathE, Colors.RGB(215, 165, 40), True, 0)
	cvs.DrawPath(pathE, Colors.RGB(40, 30, 20), False, 1.2dip)

	Dim pathO As Path : pathO.Initialize(compX - 17dip, compY)
	pathO.LineTo(compX, compY - 4dip)
	pathO.LineTo(compX, compY + 4dip)
	pathO.LineTo(compX - 17dip, compY)
	cvs.DrawPath(pathO, Colors.RGB(215, 165, 40), True, 0)
	cvs.DrawPath(pathO, Colors.RGB(40, 30, 20), False, 1.2dip)

	cvs.DrawCircle(compX, compY, 3.5dip, Colors.RGB(40, 30, 20), True, 0)
	cvs.DrawCircle(compX, compY, 2.5dip, Colors.RGB(245, 195, 60), True, 0)

	cvs.DrawText("N", compX, compY - 18dip, Typeface.DEFAULT_BOLD, 7.5, Colors.RGB(200, 30, 25), "CENTER")
	cvs.DrawText("S", compX, compY + 25dip, Typeface.DEFAULT_BOLD, 7.5, Colors.RGB(50, 50, 60), "CENTER")
	cvs.DrawText("E", compX + 22dip, compY + 3dip, Typeface.DEFAULT_BOLD, 7.5, Colors.RGB(50, 50, 60), "CENTER")
	cvs.DrawText("O", compX - 22dip, compY + 3dip, Typeface.DEFAULT_BOLD, 7.5, Colors.RGB(50, 50, 60), "CENTER")
End Sub


' ============================================================
'  STAGE SELECT (MEGA MAN X - SPRITE BASE STAGE_SELECT_BASE)
' ============================================================
Public Sub DibujarStageSelect(cursorActual As Int, derrotados As List, tick As Int, anchoPantalla As Float, altoPantalla As Float)
	' 1. Ajuste armónico 16:9 proporcional (1024 x 571) a la resolución del dispositivo
	Dim baseAspect As Float = 1.793345   ' 1024 / 571
	Dim screenAspect As Float = anchoPantalla / altoPantalla
	Dim drawW As Float, drawH As Float, drawX As Float, drawY As Float

	If screenAspect > baseAspect Then
		' Pantallas alargadas (ej. 20:9 o 21:9): la altura ocupa el 100% y se centra horizontalmente
		drawH = altoPantalla
		drawW = drawH * baseAspect
		drawX = (anchoPantalla - drawW) / 2
		drawY = 0
	Else
		' Pantallas más cuadradas (ej. 16:10 o 4:3): el ancho ocupa el 100% y se centra verticalmente
		drawW = anchoPantalla
		drawH = drawW / baseAspect
		drawX = 0
		drawY = (altoPantalla - drawH) / 2
	End If

	rStageGrid.Left   = drawX : rStageGrid.Top    = drawY
	rStageGrid.Right  = drawX + drawW : rStageGrid.Bottom = drawY + drawH

	' Fondo espacial oscuro de respaldo en los laterales
	cvs.DrawColor(Colors.RGB(6, 10, 18))

	' 2. DIBUJAR EL SPRITE PIXEL ART DEL MARCO BASE (stage_select_base.png)
	If imgStageSelectBase.IsInitialized Then
		cvs.DrawBitmap(imgStageSelectBase, Null, rStageGrid)
	Else
		' Fallback visual procedural si el archivo no estuviera en assets
		DibujarFondoProceduralStage(drawX, drawY, drawW, drawH, anchoPantalla, altoPantalla)
	End If

	' 3. ASIGNAR LAS COORDENADAS EXACTAS DE LA CORONA DE 8 CASILLAS SOBRE EL SPRITE (1024 x 571)
	' Arriba (2 casillas): 1 (Izquierda), 8 (Derecha)
	AsignarRectCasillaStage(1, drawX, drawY, drawW, drawH, 0.2676, 0.0053, 0.4668, 0.2207)
	AsignarRectCasillaStage(8, drawX, drawY, drawW, drawH, 0.5332, 0.0053, 0.7324, 0.2207)

	' Izquierda (2 casillas): 4 (Superior), 6 (Inferior)
	AsignarRectCasillaStage(4, drawX, drawY, drawW, drawH, 0.0312, 0.2487, 0.2324, 0.4693)
	AsignarRectCasillaStage(6, drawX, drawY, drawW, drawH, 0.0312, 0.5289, 0.2324, 0.7461)

	' Derecha (2 casillas): 5 (Superior), 2 (Inferior)
	AsignarRectCasillaStage(5, drawX, drawY, drawW, drawH, 0.7656, 0.2487, 0.9668, 0.4693)
	AsignarRectCasillaStage(2, drawX, drawY, drawW, drawH, 0.7656, 0.5289, 0.9668, 0.7461)

	' Abajo (2 casillas): 3 (Izquierda), 7 (Derecha)
	AsignarRectCasillaStage(3, drawX, drawY, drawW, drawH, 0.2676, 0.7636, 0.4668, 0.9772)
	AsignarRectCasillaStage(7, drawX, drawY, drawW, drawH, 0.5332, 0.7636, 0.7324, 0.9772)

	' Monitor Central Panorámico
	rStageMonitor.Left   = drawX + drawW * 0.2715
	rStageMonitor.Top    = drawY + drawH * 0.2557
	rStageMonitor.Right  = drawX + drawW * 0.7285
	rStageMonitor.Bottom = drawY + drawH * 0.7426

	' 4. RENDERIZAR LAS 8 CASILLAS (RETRATOS, NOMBRES, SELLOS CLEARED Y CURSOR MMX)
	Dim idJefe As Int
	For idJefe = 1 To 8
		DibujarCasillaJefeStage(idJefe, cursorActual, derrotados, tick)
	Next

	' 5. RENDERIZAR EL MONITOR CENTRAL INTERACTIVO (RADAR, TARGET LOCKED / SIGMA ALARM)
	DibujarMonitorCentralStage(cursorActual, derrotados, tick)
End Sub

' ─────────────────────────────────────────────────────────────
' Asigna las coordenadas de una casilla escalada sin asignaciones de heap
' ─────────────────────────────────────────────────────────────
Private Sub AsignarRectCasillaStage(id As Int, dX As Float, dY As Float, dW As Float, dH As Float, x1 As Float, y1 As Float, x2 As Float, y2 As Float)
	rCasillasStage(id).Left   = dX + dW * x1
	rCasillasStage(id).Top    = dY + dH * y1
	rCasillasStage(id).Right  = dX + dW * x2
	rCasillasStage(id).Bottom = dY + dH * y2
End Sub

' ─────────────────────────────────────────────────────────────
' Dibuja una casilla individual de jefe (IDs 1 al 8) sobre el marco del sprite
' ─────────────────────────────────────────────────────────────
Private Sub DibujarCasillaJefeStage(idJefe As Int, cursorActual As Int, derrotados As List, tick As Int)
	Dim esSeleccionado As Boolean = (idJefe = cursorActual)
	Dim esDerrotado    As Boolean = False
	If derrotados.IsInitialized Then
		esDerrotado = (derrotados.IndexOf(idJefe) <> -1)
	End If

	Dim cL As Float = rCasillasStage(idJefe).Left
	Dim cT As Float = rCasillasStage(idJefe).Top
	Dim cR As Float = rCasillasStage(idJefe).Right
	Dim cB As Float = rCasillasStage(idJefe).Bottom
	Dim bW As Float = cR - cL
	Dim bH As Float = cB - cT

	' Área interior de la pantalla (dentro del bisel metálico del sprite)
	rStagePortrait.Left   = cL + (bW * 0.11)
	rStagePortrait.Top    = cT + (bH * 0.14)
	rStagePortrait.Right  = cR - (bW * 0.11)
	rStagePortrait.Bottom = cB - (bH * 0.14)

	' Fondo oscuro limpio dentro de la pantalla
	cvs.DrawRect(rStagePortrait, Colors.RGB(8, 14, 22), True, 0)

	' Dibuja emblema / icono vectorial del Maverick según su elemento
	Dim cx As Float = (rStagePortrait.Left + rStagePortrait.Right) / 2
	Dim cy As Float = rStagePortrait.Top + ((rStagePortrait.Bottom - rStagePortrait.Top) * 0.42)
	Dim colElem As Int = ObtenerColorJefeStage(idJefe)
	DibujarEmblemaMaverick(idJefe, cx, cy, colElem, rStagePortrait.Right - rStagePortrait.Left, rStagePortrait.Bottom - rStagePortrait.Top, tick)

	' Placa inferior con nombre abreviado
	cvs.DrawText(ObtenerNombreCortoJefeStage(idJefe), cx, rStagePortrait.Bottom - 3dip, Typeface.DEFAULT_BOLD, 7.5, Colors.White, "CENTER")

	' ── ESTADO: DERROTADO (SELLO "CLEARED") ──
	If esDerrotado Then
		cvs.DrawRect(rStagePortrait, Colors.ARGB(195, 5, 8, 14), True, 0)

		rStageCleared.Left   = cL + (bW * 0.08)
		rStageCleared.Top    = cy - 9dip
		rStageCleared.Right  = cR - (bW * 0.08)
		rStageCleared.Bottom = cy + 9dip
		cvs.DrawRect(rStageCleared, Colors.ARGB(235, 195, 20, 20), True, 0)
		cvs.DrawRect(rStageCleared, Colors.RGB(255, 215, 0), False, 1.2dip)
		cvs.DrawText("CLEARED", cx, cy + 3.5dip, Typeface.DEFAULT_BOLD, 8, Colors.White, "CENTER")
	End If

	' ── ESTADO: SELECCIONADO (CURSOR NEÓN PARPADEANTE Y 4 ESQUINAS ROJAS MMX) ──
	If esSeleccionado Then
		Dim pulso As Float = Sin(tick * 0.25)
		Dim alphaCursor As Int = 180 + Round(pulso * 65)
		Dim colCursor As Int
		If tick Mod 16 < 8 Then
			colCursor = Colors.ARGB(alphaCursor, 0, 245, 255)
		Else
			colCursor = Colors.ARGB(alphaCursor, 255, 235, 0)
		End If
		cvs.DrawRect(rCasillasStage(idJefe), colCursor, False, 2.5dip)

		' 4 Esquinas angulares rojas clásicas de Mega Man X
		Dim cornerLen As Float = 9dip
		Dim colRojoAngle As Int = Colors.RGB(235, 30, 30)
		cvs.DrawLine(cL, cT, cL + cornerLen, cT, colRojoAngle, 2.5dip)
		cvs.DrawLine(cL, cT, cL, cT + cornerLen, colRojoAngle, 2.5dip)

		cvs.DrawLine(cR, cT, cR - cornerLen, cT, colRojoAngle, 2.5dip)
		cvs.DrawLine(cR, cT, cR, cT + cornerLen, colRojoAngle, 2.5dip)

		cvs.DrawLine(cL, cB, cL + cornerLen, cB, colRojoAngle, 2.5dip)
		cvs.DrawLine(cL, cB, cL, cB - cornerLen, colRojoAngle, 2.5dip)

		cvs.DrawLine(cR, cB, cR - cornerLen, cB, colRojoAngle, 2.5dip)
		cvs.DrawLine(cR, cB, cR, cB - cornerLen, colRojoAngle, 2.5dip)
	End If
End Sub

' ─────────────────────────────────────────────────────────────
' Dibuja el Monitor Central interactivo sobre la pantalla cian del sprite
' ─────────────────────────────────────────────────────────────
Private Sub DibujarMonitorCentralStage(cursorActual As Int, derrotados As List, tick As Int)
	Dim monL As Float = rStageMonitor.Left
	Dim monT As Float = rStageMonitor.Top
	Dim monR As Float = rStageMonitor.Right
	Dim monB As Float = rStageMonitor.Bottom
	Dim monW As Float = monR - monL
	Dim monH As Float = monB - monT

	Dim cx As Float = (monL + monR) / 2
	Dim cy As Float = (monT + monB) / 2

	' Área interior activa del monitor
	rStagePortrait.Left   = monL + (monW * 0.08)
	rStagePortrait.Top    = monT + (monH * 0.12)
	rStagePortrait.Right  = monR - (monW * 0.08)
	rStagePortrait.Bottom = monB - (monH * 0.10)

	' Línea de barrido de radar vertical animada
	Dim scanH As Float = Max(1dip, rStagePortrait.Bottom - rStagePortrait.Top)
	Dim scanY As Float = rStagePortrait.Top + ((tick * 1.5) Mod scanH)
	cvs.DrawLine(rStagePortrait.Left, scanY, rStagePortrait.Right, scanY, Colors.ARGB(45, 0, 240, 255), 1dip)

	' Círculo de radar central tenue
	cvs.DrawCircle(cx, cy - 8dip, Min(monW, monH) * 0.28, Colors.ARGB(30, 0, 220, 255), False, 1dip)

	' ── CONDICIÓN: ¿TODOS LOS 8 JEFES DERROTADOS? ➔ FORTALEZA DE SIGMA ──
	Dim todosDerrotados As Boolean = False
	If derrotados.IsInitialized Then
		todosDerrotados = (derrotados.Size >= 8)
	End If

	If todosDerrotados Then
		' Alarma roja intermitente de la Fortaleza de Sigma
		Dim alphaAlarma As Int = 110 + Round(Sin(tick * 0.28) * 80)
		cvs.DrawRect(rStagePortrait, Colors.ARGB(alphaAlarma, 140, 15, 15), True, 0)
		cvs.DrawRect(rStagePortrait, Colors.RGB(255, 30, 30), False, 2dip)

		cvs.DrawText("WARNING // SIGMA", cx, rStagePortrait.Top + 14dip, Typeface.DEFAULT_BOLD, 8.5, Colors.Yellow, "CENTER")
		cvs.DrawText("Σ", cx, cy - 2dip, Typeface.DEFAULT_BOLD, 22, Colors.RGB(255, 60, 60), "CENTER")
		cvs.DrawText("SIGMA FORTRESS", cx, cy + 18dip, Typeface.DEFAULT_BOLD, 7.5, Colors.White, "CENTER")

		' Botón de asalto final
		Dim btnW As Float = Min(rStagePortrait.Right - rStagePortrait.Left - 20dip, 140dip)
		btnMapaIniciarL = cx - (btnW / 2) : btnMapaIniciarR = cx + (btnW / 2)
		btnMapaIniciarT = rStagePortrait.Bottom - 26dip : btnMapaIniciarB = rStagePortrait.Bottom - 4dip
		rStageBtn.Left = btnMapaIniciarL : rStageBtn.Right = btnMapaIniciarR
		rStageBtn.Top = btnMapaIniciarT : rStageBtn.Bottom = btnMapaIniciarB

		cvs.DrawRect(rStageBtn, Colors.RGB(190, 25, 25), True, 0)
		cvs.DrawRect(rStageBtn, Colors.RGB(255, 215, 0), False, 1.2dip)
		cvs.DrawText("ASALTAR FORTALEZA", cx, btnMapaIniciarT + 14dip, Typeface.DEFAULT_BOLD, 7.5, Colors.White, "CENTER")

	Else
		' ── MODO NORMAL: DATOS DEL JEFE SELECCIONADO Y BOTÓN INICIAR ──
		Dim idSel As Int = Max(1, Min(8, cursorActual))
		Dim yaDerrotado As Boolean = False
		If derrotados.IsInitialized Then
			yaDerrotado = (derrotados.IndexOf(idSel) <> -1)
		End If

		If yaDerrotado Then
			cvs.DrawText("[ STATUS: CLEARED ]", cx, rStagePortrait.Top + 16dip, Typeface.DEFAULT_BOLD, 7.5, Colors.RGB(100, 230, 140), "CENTER")
			cvs.DrawText("MAVERICK ELIMINADO", cx, cy, Typeface.DEFAULT_BOLD, 8.5, Colors.RGB(160, 180, 200), "CENTER")
			cvs.DrawText("SELECCIONE OTRO SECTOR", cx, cy + 16dip, Typeface.DEFAULT, 7, Colors.RGB(120, 140, 160), "CENTER")

			' Limpiar coordenadas de botón para evitar toques
			btnMapaIniciarL = 0 : btnMapaIniciarR = 0 : btnMapaIniciarT = 0 : btnMapaIniciarB = 0

		Else
			' Jefe activo listo para ser enfrentado
			cvs.DrawText("[ TARGET LOCKED ]", cx, rStagePortrait.Top + 14dip, Typeface.DEFAULT_BOLD, 7.5, Colors.RGB(0, 240, 255), "CENTER")
			cvs.DrawText(ObtenerNombreJefeStage(idSel), cx, cy - 8dip, Typeface.DEFAULT_BOLD, 9.5, Colors.RGB(0, 240, 255), "CENTER")
			cvs.DrawText(ObtenerBiomaJefeStage(idSel), cx, cy + 8dip, Typeface.DEFAULT, 6.8, Colors.RGB(170, 215, 235), "CENTER")

			' Botón interactivo "INICIAR MISIÓN"
			Dim btnW As Float = Min(rStagePortrait.Right - rStagePortrait.Left - 20dip, 140dip)
			btnMapaIniciarL = cx - (btnW / 2) : btnMapaIniciarR = cx + (btnW / 2)
			btnMapaIniciarT = rStagePortrait.Bottom - 26dip : btnMapaIniciarB = rStagePortrait.Bottom - 4dip
			rStageBtn.Left = btnMapaIniciarL : rStageBtn.Right = btnMapaIniciarR
			rStageBtn.Top = btnMapaIniciarT : rStageBtn.Bottom = btnMapaIniciarB

			Dim colBtnBorde As Int = Colors.ARGB(180 + Round(Sin(tick * 0.22) * 60), 0, 245, 255)
			cvs.DrawRect(rStageBtn, Colors.RGB(0, 105, 170), True, 0)
			cvs.DrawRect(rStageBtn, colBtnBorde, False, 1.5dip)
			cvs.DrawText("> INICIAR MISION <", cx, btnMapaIniciarT + 14dip, Typeface.DEFAULT_BOLD, 8, Colors.White, "CENTER")
		End If
	End If
End Sub

' ─────────────────────────────────────────────────────────────
' Fallback procedural si faltara el bitmap en Assets
' ─────────────────────────────────────────────────────────────
Private Sub DibujarFondoProceduralStage(dX As Float, dY As Float, dW As Float, dH As Float, anchoPantalla As Float, altoPantalla As Float)
	cvs.DrawRect(rStageGrid, Colors.RGB(10, 16, 28), True, 0)
	Dim stepGrid As Float = 28dip
	Dim gx As Float
	For gx = 0 To anchoPantalla Step stepGrid
		cvs.DrawLine(gx, 0, gx, altoPantalla, Colors.ARGB(25, 0, 210, 255), 1dip)
	Next
	Dim gy As Float
	For gy = 0 To altoPantalla Step stepGrid
		cvs.DrawLine(0, gy, anchoPantalla, gy, Colors.ARGB(25, 0, 210, 255), 1dip)
	Next
End Sub

' ─────────────────────────────────────────────────────────────
' Emblema cibernético de alta precisión para cada Maverick
' ─────────────────────────────────────────────────────────────
Private Sub DibujarEmblemaMaverick(id As Int, cx As Float, cy As Float, col As Int, w As Float, h As Float, tick As Int)
	Dim rad As Float = Min(w, h) * 0.32
	cvs.DrawCircle(cx, cy, rad, Colors.ARGB(35, 255, 255, 255), False, 1dip)
	cvs.DrawCircle(cx, cy, rad * 0.85, Colors.ARGB(60, 0, 0, 0), True, 0)

	Select id
		Case 1 ' Burn Dinorex (Fuego / Magma)
			cvs.DrawCircle(cx, cy + 2dip, 7dip, col, True, 0)
			cvs.DrawLine(cx - 6dip, cy + 3dip, cx, cy - 9dip, Colors.Yellow, 2.2dip)
			cvs.DrawLine(cx + 6dip, cy + 3dip, cx, cy - 9dip, Colors.Yellow, 2.2dip)
		Case 2 ' Spark Mandrill (Relámpago Eléctrico)
			cvs.DrawLine(cx - 3dip, cy - 10dip, cx + 5dip, cy - 2dip, col, 2.5dip)
			cvs.DrawLine(cx + 5dip, cy - 2dip, cx - 4dip, cy + 2dip, Colors.White, 2.5dip)
			cvs.DrawLine(cx - 4dip, cy + 2dip, cx + 3dip, cy + 10dip, col, 2.5dip)
		Case 3 ' Armored Armadillo (Escudo Blindado)
			cvs.DrawCircle(cx, cy, 9dip, col, False, 2.2dip)
			cvs.DrawCircle(cx, cy, 5dip, Colors.RGB(255, 215, 0), True, 0)
		Case 4 ' Launch Octopus (Torpedo / Vórtice)
			cvs.DrawCircle(cx, cy, 8dip, col, False, 2dip)
			cvs.DrawLine(cx - 8dip, cy - 8dip, cx + 8dip, cy + 8dip, col, 1.8dip)
			cvs.DrawLine(cx - 8dip, cy + 8dip, cx + 8dip, cy - 8dip, col, 1.8dip)
		Case 5 ' Boomer Kuwanger (Cuchillas Bumerang)
			cvs.DrawLine(cx - 9dip, cy - 8dip, cx, cy + 8dip, col, 2.2dip)
			cvs.DrawLine(cx + 9dip, cy - 8dip, cx, cy + 8dip, col, 2.2dip)
			cvs.DrawLine(cx - 8dip, cy - 5dip, cx + 8dip, cy - 5dip, Colors.White, 1.5dip)
		Case 6 ' Sting Chameleon (Visor Láser / Ojo Cibernético)
			cvs.DrawCircle(cx, cy, 8dip, col, True, 0)
			cvs.DrawCircle(cx, cy, 4dip, Colors.RGB(10, 20, 10), True, 0)
			cvs.DrawLine(cx - 10dip, cy, cx + 10dip, cy, Colors.Yellow, 1dip)
		Case 7 ' Storm Eagle (Alas de Viento Rapaz)
			cvs.DrawLine(cx - 11dip, cy + 4dip, cx, cy - 8dip, col, 2.5dip)
			cvs.DrawLine(cx + 11dip, cy + 4dip, cx, cy - 8dip, col, 2.5dip)
			cvs.DrawLine(cx - 8dip, cy + 7dip, cx + 8dip, cy + 7dip, Colors.White, 1.5dip)
		Case 8 ' Chill Penguin (Cristales de Hielo)
			cvs.DrawLine(cx - 10dip, cy, cx + 10dip, cy, col, 2dip)
			cvs.DrawLine(cx, cy - 10dip, cx, cy + 10dip, col, 2dip)
			cvs.DrawLine(cx - 7dip, cy - 7dip, cx + 7dip, cy + 7dip, Colors.White, 1.2dip)
			cvs.DrawLine(cx - 7dip, cy + 7dip, cx + 7dip, cy - 7dip, Colors.White, 1.2dip)
	End Select

	' Números de serie
	cvs.DrawText("0" & id, cx, cy + 3.5dip, Typeface.DEFAULT_BOLD, 7.5, Colors.White, "CENTER")
End Sub

' ─────────────────────────────────────────────────────────────
' Helpers de datos configurables para los 8 Mavericks
' ─────────────────────────────────────────────────────────────
Private Sub ObtenerNombreJefeStage(id As Int) As String
	Select id
		Case 1 : Return "BURN DINOREX"
		Case 2 : Return "SPARK MANDRILL"
		Case 3 : Return "ARMOR ARMADILLO"
		Case 4 : Return "LAUNCH OCTOPUS"
		Case 5 : Return "BOOMER KUWANGER"
		Case 6 : Return "STING CHAMELEON"
		Case 7 : Return "STORM EAGLE"
		Case 8 : Return "CHILL PENGUIN"
		Case Else : Return "MAVERICK UNKNOWN"
	End Select
End Sub

Private Sub ObtenerNombreCortoJefeStage(id As Int) As String
	Select id
		Case 1 : Return "BURN D."
		Case 2 : Return "SPARK M."
		Case 3 : Return "ARMOR A."
		Case 4 : Return "LAUNCH O."
		Case 5 : Return "BOOMER K."
		Case 6 : Return "STING C."
		Case 7 : Return "STORM E."
		Case 8 : Return "CHILL P."
		Case Else : Return "MAV. " & id
	End Select
End Sub

Private Sub ObtenerBiomaJefeStage(id As Int) As String
	Select id
		Case 1 : Return "FUNDICIÓN VOLCÁNICA // FIRE"
		Case 2 : Return "CENTRAL ELÉCTRICA // THUNDER"
		Case 3 : Return "MINA DE ENERGÍA // STEEL"
		Case 4 : Return "BASE SUBMARINA // AQUA"
		Case 5 : Return "TORRE ESPACIAL // GRAVITY"
		Case 6 : Return "SELVA PROFUNDA // WOOD"
		Case 7 : Return "FORTALEZA AÉREA // WIND"
		Case 8 : Return "MONTAÑA NEVADA // ICE"
		Case Else : Return "SECTOR DESCONOCIDO"
	End Select
End Sub

Private Sub ObtenerColorJefeStage(id As Int) As Int
	Select id
		Case 1 : Return Colors.RGB(255, 80, 25)   ' Rojo Fuego
		Case 2 : Return Colors.RGB(255, 230, 0)   ' Amarillo
		Case 3 : Return Colors.RGB(235, 175, 30)  ' Oro / Bronce
		Case 4 : Return Colors.RGB(0, 160, 240)   ' Azul Océano
		Case 5 : Return Colors.RGB(195, 70, 240)  ' Violeta
		Case 6 : Return Colors.RGB(40, 220, 75)   ' Verde Esmeralda
		Case 7 : Return Colors.RGB(130, 205, 255) ' Celeste
		Case 8 : Return Colors.RGB(0, 230, 255)   ' Cian Hielo
		Case Else : Return Colors.Cyan
	End Select
End Sub

' ─────────────────────────────────────────────────────────────
' Detección táctil directa 1:1 contra los rectángulos de la pantalla
' ─────────────────────────────────────────────────────────────
Public Sub DetectarCasillaStageSelect(touchX As Float, touchY As Float) As Int
	Dim i As Int
	For i = 1 To 8
		If touchX >= rCasillasStage(i).Left And touchX <= rCasillasStage(i).Right And _
		   touchY >= rCasillasStage(i).Top And touchY <= rCasillasStage(i).Bottom Then
			Return i
		End If
	Next
	If touchX >= rStageMonitor.Left And touchX <= rStageMonitor.Right And _
	   touchY >= rStageMonitor.Top And touchY <= rStageMonitor.Bottom Then
		Return 0
	End If
	Return -1
End Sub

Public Sub GetRectMonitorCentral As Rect
	Return rStageMonitor
End Sub

Public Sub GetRectCasillaStage(id As Int) As Rect
	If id >= 1 And id <= 8 Then Return rCasillasStage(id)
	Dim rDummy As Rect : rDummy.Initialize(0, 0, 0, 0)
	Return rDummy
End Sub
