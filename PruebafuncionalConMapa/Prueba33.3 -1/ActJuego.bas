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

Sub Process_Globals
	Private xui As XUI
	Public Const BOSS_TUTORIAL As Int = 0
	Public Const BOSS_DINOREX As Int = 1
	Public Const BOSS_CRUSHER  As Int = 3
	Public Const BOSS_PHANTOM  As Int = 5
	Public Const BOSS_TITAN    As Int = 7
	Public Const BOSS_SIGMA    As Int = 10

	' ── MÁQUINA DE ESTADOS FINITOS (FSM) ──
	Public Const ST_MAPA     As Int = 0
	Public Const ST_JUGANDO  As Int = 1
	Public Const ST_DIALOGO  As Int = 2
	Public Const ST_PAUSA    As Int = 3
	Public Const ST_MEJORAS  As Int = 4
	Public Const ST_MUERTE   As Int = 5
	Public Const ST_GAMEOVER As Int = 6
	Public Const ST_VICTORIA As Int = 7
	Public Const ST_TRANSICION_PUERTA As Int = 8

	' ── LÍMITES DE SECTOR ACTIVO Y CÁMARA CONTINUA ──
	Public sectorMinX As Float = 0
	Public sectorMaxX As Float = 0
End Sub

Sub Globals
	' ── ESTADO ACTUAL (FSM) ──
	Dim estadoActual As Int = ST_JUGANDO

	Dim modalTick As Int = 0   ' contador propio del modal — empieza en 0 cada vez que abre
	
	' ── Modal de mejoras (en lugar de ActMejoras Activity) ──
	Dim modalMejorasActivo As Boolean = False
	Dim modalOferta        As List
	Dim gestorMejoras      As ClaseMejoras

	' ── Modal de pausa e inventario ──
	Dim modalPausaActivo  As Boolean = False
	Dim modalPausaTick    As Int     = 0
	Dim modalPausaResumen As List
	
	Dim regenTimer As Int = 0   ' timer interno para la regeneración de vida
	Dim timerSeccionLimpia As Int = 0
	Dim mapaActivo         As Boolean = False
	Dim mapaTick           As Int     = 0
	Dim mapaRecorrido      As Float   = 0.0
	Public jefeCursorActual As Int    = 1   ' Cursor selector de jefes 1 a 8 en Stage Select
	Dim plataformasCuphead As List   ' ticks transcurridos con la sección libre de enemigos
	' ── TOPOLOGÍA NIVEL 1 (FUNDICIÓN VOLCÁNICA) ──
	Dim pozasLavaNivel1    As List
	Dim plataformasNivel1  As List
	Dim barreraBusterDestruida As Boolean = False
	Dim barreraGigaDestruida   As Boolean = False
	Dim monedaTutorialRecogida As Boolean = False
	Dim seccionPrevia      As Int = 0   ' rastreo para detectar transición de zona/subnivel
	
	Dim boss       As ClaseBoss
	Dim bossActivo As Boolean = False
	Dim derrotoBossEnEsteNivel As Boolean = False
	Dim nivelCompleto      As Boolean = False
	Dim timerVictoriaBoss      As Int     = 0
	Dim celebrandoVictoriaBoss As Boolean = False
	Dim seccionesPorNivel  As Int     = 5   ' se recalcula en init (4 fases de combate + 1 arena de boss)

	' ── SISTEMA DE DIÁLOGOS TIPO MEGA MAN X ──
	Dim dialogoActivo          As Boolean = False
	Dim colaDialogos           As List
	Dim dialogoEmisor          As String  = ""
	Dim dialogoTextoCompleto   As String  = ""
	Dim dialogoTextoActual     As String  = ""
	Dim dialogoColor           As Int     = 0
	Dim dialogoCharIndex       As Int     = 0
	Dim dialogoCharTick        As Int     = 0
	Dim dialogoTerminado       As Boolean = False
	Dim dialogoSeccionesVistas As Map
	Dim dialogoJefeSpawneado   As Boolean = False
	Dim estadoBossPrevio       As Int     = -1
	' ── MOTOR ──
	Dim tmr      As Timer
	Dim cvsListo As Boolean = False
	Private PantallaJuego As Panel

	' ── CLASES ──
	Dim jugador        As ClaseJugador
	Dim gestorEnemigos As ClaseEnemigos
	Dim render         As ClaseRenderizado
	Private enemigosActivados As Boolean = False

	' ── CÁMARA Y MUNDO ──
	Dim camX             As Float = 0
	Dim anchoPantalla    As Float = 0
	Dim SUELO_Y          As Float = 0
	Dim mundoAncho       As Float = 0

	' • TOPOLOGÍA DE NIVELES Y ARENA DE JEFE •
	Public xFinNivelRegular  As Float = 0
	Public xTunelInicio      As Float = 0
	Public xInicioArena      As Float = 0
	Public xFinArena         As Float = 0
	Public enArenaBoss       As Boolean = False

	' ── RESTRICCIÓN DE RETROCESO ──
	' Megaman no puede ir a la izquierda de este valor.
	' Avanza cada vez que Megaman entra en una sección más alta.
	Dim xLimiteIzquierdo As Float = 0

	' ── GAME OVER ──
	Dim gameOverActivo As Boolean = False
	Dim goTickCounter  As Int     = 0

	' ── PANTALLA DE VICTORIA (FIN DE RUN TRAS NIVEL 10) ──
	Dim victoriaActiva As Boolean = False
	Dim vicTickCounter As Int     = 0

	' ── PUNTAJE ──
	Dim puntuacion           As Int = 0
	Dim contadorAutoguardado As Int = 0

	' ── TICK DE ANIMACIÓN (flecha avanza, efectos visuales) ──
	Dim tickRender As Int = 0

	' ── INPUTS ──
	' ── GAMEPAD Y CONTROLES FÍSICOS (AGENTE 8) ──
	Private gamepad As ClaseGamepad
	Private ticksChequeoMando As Int = 0
	Private mandoConectadoPrev As Boolean = False
	Private controlesVisiblesActuales As Boolean = True
	Private focusCartaIndex As Int = 0
	Private focusPausaIndex As Int = 0

	Dim joyX        As Float   = 0
	Dim presSalto   As Boolean = False
	Dim presDisparo As Boolean = False
	Dim presDash    As Boolean = False

	' ── CONTROLES DEL LAYOUT ──
	Private PanelJoystick As Panel
	Private BotonSalto    As Panel
	Private PanelDisparo  As Panel
	Private PanelDash     As Panel
	Private PanelGiga     As Panel

	' ── JOYSTICK VISUAL ──
	Dim joyCentroX As Float = 0
	Dim joyCentroY As Float = 0
	Dim joyRadio   As Float = 0
	Dim joyDrawX   As Float = 0
	Dim joyDrawY   As Float = 0

	' ── CONSTANTES Y VARIABLES ESCLUSA DE PUERTAS DOBLES (MEGA MAN X) ──
	Public ESTADO_CERRADA  As Int = 0
	Public ESTADO_ABRIENDO As Int = 1
	Public ESTADO_ABIERTA  As Int = 2
	Public ESTADO_CERRANDO As Int = 3

	Type TipoEsclusa ( _
		id As Int, _
		xPuertaA As Float, _
		xPuertaB As Float, _
		xCentro As Float, _
		ancho As Float, _
		alto As Float, _
		estado As Int, _
		estadoA As Int, _
		estadoB As Int, _
		progresoA As Float, _
		progresoB As Float, _
		bloqueadaFisica As Boolean, _
		xParedFisica As Float, _
		completada As Boolean _
	)

	Public esclusa1 As TipoEsclusa
	Public esclusa2 As TipoEsclusa
	Public esclusaActivaId As Int = -1
	Public xCentroEsclusa As Float = 0

	' ── SUB-MÁQUINA DE ESTADOS ESCLUSA (ST_TRANSICION_PUERTA) ──
	Public subFasePuerta       As Int   = 0
	Public puertaAnimTimer     As Int   = 0
	Public puertaTransicionId  As Int   = 0
	Public xSalidaEsclusa      As Float = 0
	Public panCamaraObjetivo   As Float = 0
	Public sectorDestino       As Int   = 0
End Sub

' ─────────────────────────────────────────────────────────────
Sub Activity_Create(FirstTime As Boolean)
	Activity.LoadLayout("Layout")
	GestorAudio.Inicializar

	gamepad.Initialize
	gamepad.IniciarListenerNativo(Activity)

	' Solo resetear el run si es inicio nuevo de sesión (FirstTime = True).
	' Si la Activity es recreada por Android en segundo plano por baja memoria, se preserva el run en curso.
	If FirstTime Then
		Starter.ResetearRun
		puntuacion = 0
		Log("Partida limpia iniciada para: " & Starter.usuarioActual)
	Else
		Log("ActJuego recreada por el sistema — preservando run en curso de: " & Starter.usuarioActual)
	End If

	tmr.Initialize("tmr", 16)
	tmr.Enabled = True
End Sub

' Detener el timer cuando la app pierde el foco.
' Sin esto, Android acumula ticks durante la transición

Sub Activity_Pause(UserClosed As Boolean)
	If tmr.IsInitialized Then tmr.Enabled = False
	GestorAudio.PausarAudio

	' Si la app pasa a segundo plano durante el gameplay activo,
	' activar automáticamente la pausa para proteger al jugador de recibir daño sorpresa
	If UserClosed = False Then
		If cvsListo Then
			If modalMejorasActivo = False Then
				If gameOverActivo = False Then
					If jugador.IsInitialized Then
						If jugador.GetMuerto = False Then
							AbrirPausa
						End If
					End If
				End If
			End If
			' Guardado preventivo del progreso actual en SQLite
			If Starter.usuarioActual <> "" Then
				If jugador.IsInitialized Then
					Starter.MiDB.GuardarProgreso(Starter.usuarioActual, Starter.nivelActual, puntuacion, jugador.vidaX)
				End If
			End If
		End If
	End If
End Sub

Sub Activity_KeyPress (KeyCode As Int) As Boolean
	If gamepad.IsInitialized Then
		If gamepad.OnKeyDown(KeyCode) Then Return True
	End If
	If KeyCode = KeyCodes.KEYCODE_BACK Then
		If estadoActual = ST_JUGANDO Then
			AbrirPausa
			Return True
		Else If estadoActual = ST_PAUSA Then
			focusPausaIndex = 0
		CerrarPausa
			Return True
		End If
	End If
	Return False
End Sub

Sub Activity_KeyUp (KeyCode As Int) As Boolean
	If gamepad.IsInitialized Then
		If gamepad.OnKeyUp(KeyCode) Then Return True
	End If
	Return False
End Sub

Sub Activity_OnGenericMotionEvent (Event As Object) As Boolean
	If gamepad.IsInitialized Then
		gamepad.OnMotionEvent(Event)
		Return True
	End If
	Return False
End Sub

Sub Activity_Resume
	If tmr.IsInitialized Then tmr.Enabled = True
	GestorAudio.ReanudarAudio
	If gamepad.IsInitialized Then
		gamepad.ResetearInputs
		gamepad.IniciarListenerNativo(Activity)
	End If
	If estadoActual = ST_JUGANDO Then
		If Starter.modoControl = "MANDO" Then
			SetControlesVisibles(False)
		Else
			If jugador.IsInitialized Then
				If jugador.GetIsAparicion Then
					SetControlesVisibles(False)
				Else
					SetControlesVisibles(True)
				End If
			Else
				SetControlesVisibles(True)
			End If
		End If
	Else
		SetControlesVisibles(False)
	End If
End Sub

' ============================================================
' CambiarEstado — Máquina de Estados Finitos (FSM)
' Centraliza transiciones, visibilidad de controles y sincroniza banderas
' ============================================================
Public Sub CambiarEstado(nuevoEstado As Int)
	estadoActual = nuevoEstado

	' Sincronizar banderas booleanas para mantener compatibilidad total con eventos existentes
	mapaActivo         = (nuevoEstado = ST_MAPA)
	If mapaActivo Then
		GestorAudio.PlayMusicaStageSelect
	End If
	dialogoActivo      = (nuevoEstado = ST_DIALOGO)
	modalPausaActivo   = (nuevoEstado = ST_PAUSA)
	modalMejorasActivo = (nuevoEstado = ST_MEJORAS)
	gameOverActivo     = (nuevoEstado = ST_GAMEOVER)
	victoriaActiva     = (nuevoEstado = ST_VICTORIA)

	If victoriaActiva Then
		jugador.SetVictoria(True)
	Else If nuevoEstado = ST_JUGANDO Then
		jugador.SetVictoria(False)
	End If

	If nuevoEstado = ST_JUGANDO Then
		If Starter.modoControl = "MANDO" Then
			SetControlesVisibles(False)
		Else
			If jugador.IsInitialized Then
				If jugador.GetIsAparicion Then
					SetControlesVisibles(False)
				Else
					SetControlesVisibles(True)
				End If
			Else
				SetControlesVisibles(True)
			End If
		End If
	Else
		SetControlesVisibles(False)
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  LOOP PRINCIPAL (~60 veces por segundo gobernado por FSM)
' ─────────────────────────────────────────────────────────────
Sub tmr_Tick
	If cvsListo = False Then
		InicializarJuego
		Return
	End If

	tickRender = tickRender + 1

	If Starter.modoControl = "MANDO" Then
		If gamepad.IsInitialized Then
			gamepad.SetMandoActivo(True)
			gamepad.ActualizarTick

			' Apertura / Cierre de Pausa con botón físico Start o Select
			If estadoActual = ST_JUGANDO And gamepad.JustPressedPause Then
				AbrirPausa
			Else If estadoActual = ST_PAUSA And (gamepad.JustPressedPause Or gamepad.JustPressedCancel) Then
				focusPausaIndex = 0
				CerrarPausa
			End If
		End If

		If controlesVisiblesActuales Then
			controlesVisiblesActuales = False
			SetControlesVisibles(False)
		End If
	Else
		' Modo TÁCTIL: 60 FPS limpios sin sobrecarga de gamepad
		If controlesVisiblesActuales = False And estadoActual = ST_JUGANDO Then
			controlesVisiblesActuales = True
			SetControlesVisibles(True)
		End If
		If gamepad.IsInitialized Then
			gamepad.SetMandoActivo(False)
		End If
	End If

	' Detección de transición a muerte cuando el jugador cae en combate
	If estadoActual = ST_JUGANDO Then
		If jugador.IsInitialized Then
			If jugador.GetMuerto Then
				CambiarEstado(ST_MUERTE)
			End If
		End If
	End If

	Select estadoActual
		Case ST_MAPA
			ProcesarTickMapa
		Case ST_VICTORIA
			ProcesarTickVictoria
		Case ST_GAMEOVER
			ProcesarTickGameOver
		Case ST_MUERTE
			ProcesarTickMuerte
		Case ST_DIALOGO
			ProcesarTickDialogo
		Case ST_PAUSA
			ProcesarTickPausa
		Case ST_MEJORAS
			ProcesarTickMejoras
		Case ST_TRANSICION_PUERTA
			ProcesarTickTransicionPuerta
		Case ST_JUGANDO
			ProcesarTickJugando
	End Select
End Sub

Private Sub ProcesarTickMapa
	mapaTick = mapaTick + 1
	render.DibujarStageSelect(jefeCursorActual, Starter.jefesDerrotados, tickRender, anchoPantalla, PantallaJuego.Height)
	PantallaJuego.Invalidate
End Sub

Private Sub ProcesarTickVictoria
	vicTickCounter = vicTickCounter + 1
	Renderizar
	render.DibujarVictoria(anchoPantalla, PantallaJuego.Height, Starter.usuarioActual, jugador.vidaX, puntuacion, vicTickCounter)
	PantallaJuego.Invalidate
End Sub

Private Sub ProcesarTickGameOver
	goTickCounter = goTickCounter + 1
	Renderizar
	render.DibujarGameOver(anchoPantalla, PantallaJuego.Height, goTickCounter)
	PantallaJuego.Invalidate
End Sub

Private Sub ProcesarTickMuerte
	render.ActualizarParticulas
	Renderizar
	render.DibujarParticulas(camX)
	PantallaJuego.Invalidate
	If render.MuerteCompletada Then
		Starter.MiDB.GuardarProgreso(Starter.usuarioActual, 1, puntuacion, 0)
		goTickCounter = 0
		CambiarEstado(ST_GAMEOVER)
	End If
End Sub

Private Sub ProcesarTickDialogo
	ActualizarDialogo
	Renderizar
	render.DibujarDialogoMegaManX(dialogoEmisor, dialogoTextoActual, dialogoColor, anchoPantalla, PantallaJuego.Height, tickRender, dialogoTerminado)
	PantallaJuego.Invalidate
End Sub

Private Sub ProcesarTickPausa
	modalPausaTick = modalPausaTick + 1

	' Navegación vertical de opciones de pausa con mando
	If gamepad.IsInitialized And gamepad.GetMandoActivo Then
		If gamepad.JustPressedNavUp Then
			focusPausaIndex = (focusPausaIndex - 1 + 3) Mod 3
			PlaySfxCursor
		Else If gamepad.JustPressedNavDown Then
			focusPausaIndex = (focusPausaIndex + 1) Mod 3
			PlaySfxCursor
		End If

		If gamepad.JustPressedConfirm Then
			SeleccionarOpcionPausaPorIndice(focusPausaIndex)
			Return
		End If
	End If
	Renderizar
	render.DibujarModalPausa(modalPausaResumen, gestorMejoras, _
                            anchoPantalla, PantallaJuego.Height, Starter.nivelActual, _
                            jugador.vidaX, puntuacion, modalPausaTick)
	If gamepad.IsInitialized And gamepad.GetMandoActivo Then
		render.DibujarFocoPausa(focusPausaIndex, modalPausaTick)
	End If
	PantallaJuego.Invalidate
End Sub

Private Sub ProcesarTickMejoras
	' Navegación horizontal de la oferta de cartas con mando
	If gamepad.IsInitialized And gamepad.GetMandoActivo Then
		If gamepad.JustPressedNavLeft Then
			If modalOferta.IsInitialized And modalOferta.Size > 0 Then
				focusCartaIndex = (focusCartaIndex - 1 + modalOferta.Size) Mod modalOferta.Size
				PlaySfxCursor
			End If
		Else If gamepad.JustPressedNavRight Then
			If modalOferta.IsInitialized And modalOferta.Size > 0 Then
				focusCartaIndex = (focusCartaIndex + 1) Mod modalOferta.Size
				PlaySfxCursor
			End If
		End If

		If gamepad.JustPressedConfirm And modalTick >= 45 Then
			SeleccionarCartaPorIndice(focusCartaIndex)
			Return
		End If
	End If
	modalTick = modalTick + 1
	Renderizar
	render.DibujarModalMejoras(modalOferta, anchoPantalla, _
                           PantallaJuego.Height, Starter.nivelActual, _
                           gestorMejoras, modalTick)
	If gamepad.IsInitialized And gamepad.GetMandoActivo Then
		render.DibujarFocoCarta(focusCartaIndex, modalTick)
	End If
	PantallaJuego.Invalidate
End Sub

' ============================================================
'  SUB-MÁQUINA DE ESTADOS: ESCLUSA DE PUERTAS DOBLES (ST_TRANSICION_PUERTA)
' ============================================================
Public Sub IniciarTransicionEsclusa(idPuerta As Int)
	puertaTransicionId = idPuerta
	esclusaActivaId    = idPuerta
	subFasePuerta      = 0
	puertaAnimTimer    = 0

	' Detener temporizador de permanencia en sector limpio
	timerSeccionLimpia = 0

	' Desactivar entradas de control del jugador de inmediato
	joyX = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto = False : presDisparo = False : presDash = False

	' Limpiar balas y proyectiles activos en pantalla
	jugador.LimpiarProyectiles
	gestorEnemigos.LimpiarProyectiles

	' Otorgar inmunidad total al jugador contra daño sorpresa
	jugador.cooldownDanoX = 9999

	' Ordenar abrir Puerta A
	AbrirPuertaA(puertaTransicionId)
	PlaySfxPuertaAbrir

	' Determinar sector destino y coordenadas (Esclusa Única Pre-Boss)
	xCentroEsclusa    = esclusa2.xCentro
	xSalidaEsclusa    = xInicioArena + 75dip
	sectorDestino     = seccionesPorNivel - 1
	panCamaraObjetivo = xCentroEsclusa - (anchoPantalla / 2)
	sectorMaxX        = mundoAncho
	' Liberar limites de pared para permitir que Mega Man entre libremente a la esclusa
	jugador.SetLimitesPared(xLimiteIzquierdo, mundoAncho)

	' Cambiar estado a transición de puerta (apaga controles táctiles en pantalla)
	CambiarEstado(ST_TRANSICION_PUERTA)
	Log("Iniciando cinemática de esclusa: Puerta " & idPuerta & " -> Fase 0 (Apertura Puerta A)")
End Sub

Private Sub ProcesarTickTransicionPuerta
	' Seguridad total: mantener invulnerable a Mega Man y sin balas
	jugador.cooldownDanoX = 9999
	jugador.LimpiarProyectiles

	ActualizarEsclusas

	Select subFasePuerta
		Case 0
			' ── Fase 0 (Apertura Puerta A): Puerta A sube. Al completarse ➔ pasar a Fase 1 ──
			puertaAnimTimer = puertaAnimTimer + 1
			DesplazarCamaraHacia(panCamaraObjetivo, 0.08)
			Dim progA As Float = GetPuertaAApertura(puertaTransicionId)
			If progA >= 1.0 Or puertaAnimTimer >= 25 Then
				subFasePuerta = 1
				puertaAnimTimer = 0
				Log("Esclusa Fase 1: Mega Man auto-walk hacia el centro (" & xCentroEsclusa & ")")
			End If

		Case 1
			' ── Fase 1 (Auto-walk a esclusa): Mega Man camina hacia la derecha hasta alcanzar xCentroEsclusa ──
			' La cámara se desplaza suavemente siguiendo el avance hacia el centro del pasillo. Al llegar ➔ pasar a Fase 2.
			puertaAnimTimer = puertaAnimTimer + 1
			jugador.miraderecha = True
			jugador.Mover(1.0, False)
			jugador.AplicarFisica(False)
			DesplazarCamaraHacia(panCamaraObjetivo, 0.10)

			If jugador.pX >= xCentroEsclusa Or puertaAnimTimer >= 80 Then
				jugador.pX = xCentroEsclusa
				jugador.Mover(0, False)   ' Detener animación de caminar, quedar parado
				subFasePuerta = 2
				puertaAnimTimer = 0
				CerrarPuertaA(puertaTransicionId)
				Log("Esclusa Fase 2: Puerta A cerrándose a la espalda de Mega Man")
			End If

		Case 2
			' ── Fase 2 (Sellado Puerta A): Puerta A baja y se sella a la espalda de Mega Man con impacto sonoro ──
			' Se levanta la barrera de no-retorno en xPuertaA. Al cerrarse ➔ pasar a Fase 3.
			puertaAnimTimer = puertaAnimTimer + 1
			Dim progA2 As Float = GetPuertaAApertura(puertaTransicionId)
			If progA2 <= 0.0 Or puertaAnimTimer >= 25 Then
				' Levantar barrera física de no-retorno en xPuertaA
				Dim xParedSellada As Float = esclusa2.xPuertaA
				BloquearRetrocesoFisico(xParedSellada)
				jugador.SetLimitesPared(xParedSellada, mundoAncho)

				' Impacto sonoro y sacudida al sellarse la Puerta A
				PlaySfxPuertaCerrar
				AplicarImpactoPuertaShake

				' Pasar a Fase 3 (Modal Roguelite): Disparar la oferta de 3 cartas
				subFasePuerta = 3
				puertaAnimTimer = 0
				modalTick = 0
				gestorMejoras.Initialize
				Dim mapSectorOferta As Map = gestorMejoras.GenerarOfertaSector(Starter.nivelActual, 1)
				modalOferta = mapSectorOferta.Get("cartas")
				GestorAudio.DuckingMusica(True)
				Log("Esclusa Fase 3: Puerta A sellada. Oferta de 3 cartas desplegada.")
			End If

		Case 3
			' ── Fase 3 (Modal Roguelite): El bucle de transición se suspende a la espera de la elección del jugador ──
			modalTick = modalTick + 1
			jugador.Mover(0, False)

			' Navegación horizontal de la oferta de cartas con mando
			If gamepad.IsInitialized And gamepad.GetMandoActivo Then
				If gamepad.JustPressedNavLeft Then
					If modalOferta.IsInitialized And modalOferta.Size > 0 Then
						focusCartaIndex = (focusCartaIndex - 1 + modalOferta.Size) Mod modalOferta.Size
						PlaySfxCursor
					End If
				Else If gamepad.JustPressedNavRight Then
					If modalOferta.IsInitialized And modalOferta.Size > 0 Then
						focusCartaIndex = (focusCartaIndex + 1) Mod modalOferta.Size
						PlaySfxCursor
					End If
				End If

				If gamepad.JustPressedConfirm And modalTick >= 20 Then
					SeleccionarCartaPorIndice(focusCartaIndex)
				End If
			End If
			' El modal se dibuja al final del tick mediante render.DibujarModalMejoras

		Case 4
			' ── Fase 4 (Apertura Puerta B y Paneo a Arena): Puerta B se abre hacia arriba y la cámara inicia el paneo suave directo a xInicioArena ──
			' Al abrirse ➔ pasar a Fase 5.
			puertaAnimTimer = puertaAnimTimer + 1
			Dim progB As Float = GetPuertaBApertura(puertaTransicionId)

			' Paneo suave de cámara directo hacia xInicioArena
			Dim panListo As Boolean = DesplazarCamaraHacia(xInicioArena, 0.12)

			' Esperar a que la cámara haya paneado y la Puerta B esté completamente abierta
			If (progB >= 1.0 Or puertaAnimTimer >= 25) And (panListo Or puertaAnimTimer >= 50) Then
				subFasePuerta = 5
				puertaAnimTimer = 0
				Log("Esclusa Fase 5: Puerta B abierta y paneo listo. Mega Man entrando a la Arena.")
			End If

		Case 5
			' ── Fase 5 (Entrada a Arena): Mega Man camina automáticamente hasta (xInicioArena + 75dip). Al llegar ➔ pasar a Fase 6 ──
			puertaAnimTimer = puertaAnimTimer + 1
			jugador.miraderecha = True
			jugador.Mover(1.0, False)
			jugador.AplicarFisica(False)

			Dim xMetaEntrada As Float = xInicioArena + 75dip
			If jugador.pX >= xMetaEntrada Or puertaAnimTimer >= 70 Then
				jugador.pX = xMetaEntrada
				jugador.Mover(0, False)

				' Ordenar sellar Puerta B
				subFasePuerta = 6
				puertaAnimTimer = 0
				CerrarPuertaB(puertaTransicionId)
				Log("Esclusa Fase 6: Mega Man en Arena. Sellando Puerta B tras él.")
			End If

		Case 6
			' ── Fase 6 (Sellado de Arena y Combate): Puerta B se sella tras Mega Man ──
			' Se bloquea la cámara permanentemente con FijarArenaBoss(xInicioArena, xFinArena).
			' Se reactivan los controles del jugador, se inicializa el Boss y el estado vuelve a ST_JUGANDO.
			puertaAnimTimer = puertaAnimTimer + 1
			Dim progB2 As Float = GetPuertaBApertura(puertaTransicionId)
			If progB2 <= 0.0 Or puertaAnimTimer >= 25 Then
				' Impacto sonoro de sellado
				PlaySfxPuertaCerrar
				AplicarImpactoPuertaShake

				' Bloquear retroceso definitivo detrás de Puerta B
				Dim xParedFinal As Float = esclusa2.xPuertaB
				BloquearRetrocesoFisico(xParedFinal)

				' Fijar Arena del Jefe permanentemente
				FijarArenaBoss(xInicioArena, xFinArena)

				' Notificar al gestor de enemigos y diálogos del nuevo sector
				gestorEnemigos.VerificarSeccion(sectorDestino, anchoPantalla, SUELO_Y)
				VerificarDialogosPorSeccion(sectorDestino)

				' Reactivar controles del jugador
				jugador.cooldownDanoX = 30   ' Breve ventana de gracia al salir
				timerSeccionLimpia = 0
				joyX = 0 : joyDrawX = 0 : joyDrawY = 0
				presSalto = False : presDisparo = False : presDash = False
				subFasePuerta = 0

				' Inicializar / Spawnear Boss
				If Starter.nivelActual = 1 Then
					boss.Initialize(xInicioArena + anchoPantalla * 0.70, SUELO_Y, BOSS_DINOREX, anchoPantalla, xInicioArena)
					bossActivo = True
					render.AplicarShake(6.0dip, 14)
					Starter.Vibrar(40)
					GestorAudio.PlaySfxDinorexRoar
					GestorAudio.PlayMusicaBoss(1)
					Log("BOSS SPAWNEADO! Burn Dinorex inicializado en Arena X=" & (xInicioArena + anchoPantalla * 0.70))
				End If
				VerificarSpawnBoss

				' Retorno al juego activo
				CambiarEstado(ST_JUGANDO)
				Log("Esclusa completada: Fase 6 finalizada. Boss activo. ST_JUGANDO restaurado en Arena del Jefe.")
			End If
	End Select

	Renderizar
	If subFasePuerta = 3 Then
		render.DibujarModalMejoras(modalOferta, anchoPantalla, _
		                           PantallaJuego.Height, Starter.nivelActual, _
		                           gestorMejoras, modalTick)
	If gamepad.IsInitialized And gamepad.GetMandoActivo Then
		render.DibujarFocoCarta(focusCartaIndex, modalTick)
	End If
	End If
	PantallaJuego.Invalidate
End Sub

Private Sub ProcesarTickJugando
	' Nivel completado → pasar a Victoria o Mejoras
	If nivelCompleto Then
		Starter.MarcarJefeDerrotado(Starter.nivelActual)
		If Starter.nivelActual = 9 Then
			puntuacion = puntuacion + 5000   ' Bonificación de victoria
			Starter.MiDB.GuardarProgreso(Starter.usuarioActual, 9, puntuacion, jugador.vidaX)
			vicTickCounter = 0
			nivelCompleto = False
			joyX = 0 : joyDrawX = 0 : joyDrawY = 0
			presSalto = False : presDisparo = False : presDash = False
			CambiarEstado(ST_VICTORIA)
			Return
		Else
			gestorMejoras.Initialize
			Dim mapSectorOferta As Map = gestorMejoras.GenerarOfertaSector(Starter.nivelActual, seccionesPorNivel - 1)
			modalOferta = mapSectorOferta.Get("cartas")
			modalMejorasActivo = True
			modalTick = 0
			nivelCompleto = False
			joyX = 0 : joyDrawX = 0 : joyDrawY = 0
			presSalto = False : presDisparo = False : presDash = False
			GestorAudio.DuckingMusica(True)
			CambiarEstado(ST_MEJORAS)
			Return
		End If
	End If

	ActualizarLogica
	ActualizarCamara
	ActualizarRegen
	puntuacion = puntuacion + gestorEnemigos.ConsumirPuntosGanados

	render.ActualizarParticulas
	Renderizar
	render.DibujarParticulas(camX)
	PantallaJuego.Invalidate
End Sub

' ─────────────────────────────────────────────────────────────
'  INICIALIZACIÓN (una sola vez cuando el panel está listo)
' ─────────────────────────────────────────────────────────────
Sub InicializarJuego
	
	If PantallaJuego.Width = 0 Then Return

	anchoPantalla     = PantallaJuego.Width
	SUELO_Y           = PantallaJuego.Height * 0.80
	seccionesPorNivel = GetSeccionesPorNivel(Starter.nivelActual)
	xFinNivelRegular  = (seccionesPorNivel - 1) * anchoPantalla
	xTunelInicio      = xFinNivelRegular - 200dip
	enArenaBoss       = False
	xLimiteIzquierdo  = 0
	sectorMinX        = 0
	sectorMaxX        = xFinNivelRegular
	nivelCompleto     = False
	' Configurar topología, esclusas y calcular mundoAncho = xFinArena ANTES de inicializar el jugador
	If Starter.modoTutorialCuphead = False Then
		ConfigurarEsclusas(anchoPantalla, SUELO_Y)
	End If

	' Inicio directo de gameplay canónico (Nivel 0 Intro Stage / Autopista Central)
	CambiarEstado(ST_JUGANDO)

	If plataformasCuphead.IsInitialized = False Then plataformasCuphead.Initialize Else plataformasCuphead.Clear

	If Starter.modoTutorialCuphead Then
		seccionesPorNivel = 1
		mundoAncho        = 4150dip
		xLimiteIzquierdo  = 0
		sectorMinX        = 0
		sectorMaxX        = mundoAncho
		nivelCompleto     = False
		barreraBusterDestruida = False
		barreraGigaDestruida   = False
		monedaTutorialRecogida = False

		' ── CÁMARA 1: SALTO BÁSICO (CUBO 3D DE ALTURA MODERADA) ──
		Dim cubo As Map : cubo.Initialize
		cubo.Put("x", 480dip)
		cubo.Put("y", SUELO_Y - 46dip)
		cubo.Put("w", 85dip)
		cubo.Put("h", 46dip)
		cubo.Put("tipo", "CUBO")
		plataformasCuphead.Add(cubo)

		' ── CÁMARA 2 & 3: COLUMNA WALL KICK & FOSO DASH JUMP ──
		Dim cil As Map : cil.Initialize
		cil.Put("x", 1050dip)
		cil.Put("y", SUELO_Y - 220dip)
		cil.Put("w", 120dip)
		cil.Put("h", 220dip)
		cil.Put("tipo", "CILINDRO")
		plataformasCuphead.Add(cil)

		' Podio receptor de aterrizaje elevado (escalable por si cae al foso)
		Dim cubo2 As Map : cubo2.Initialize
		cubo2.Put("x", 1500dip)
		cubo2.Put("y", SUELO_Y - 110dip)
		cubo2.Put("w", 140dip)
		cubo2.Put("h", 110dip)
		cubo2.Put("tipo", "CUBO")
		cubo2.Put("subtipo", "ATERRIZAJE")
		cubo2.Put("escalable", True)
		plataformasCuphead.Add(cubo2)

		' ── CÁMARA 4: BARRICADA DESTRUIBLE BUSTER (BLOQUEO FÍSICO HASTA DESTRUIR) ──
		Dim bBuster As Map : bBuster.Initialize
		bBuster.Put("x", 2250dip)
		bBuster.Put("y", SUELO_Y - 150dip)
		bBuster.Put("w", 70dip)
		bBuster.Put("h", 150dip)
		bBuster.Put("tipo", "BARRERA_BUSTER")
		plataformasCuphead.Add(bBuster)

		' ── CÁMARA 5: BARRERA ENERGÉTICA GIGA ATTACK ──
		Dim bGiga As Map : bGiga.Initialize
		bGiga.Put("x", 3380dip)
		bGiga.Put("y", SUELO_Y - 160dip)
		bGiga.Put("w", 40dip)
		bGiga.Put("h", 160dip)
		bGiga.Put("tipo", "BARRERA_GIGA")
		plataformasCuphead.Add(bGiga)

		jugador.Initialize(SUELO_Y, mundoAncho)
		jugador.SetPlataformas(plataformasCuphead)
		gestorEnemigos.Initialize
		gestorEnemigos.ConfigurarTutorialCuphead(SUELO_Y)
		Starter.energiaGiga = Starter.energiaGigaMax
	Else
		jugador.Initialize(SUELO_Y, mundoAncho)
		If Starter.nivelActual = 1 Then
			ConfigurarTopologiaNivel1(anchoPantalla, SUELO_Y)
			jugador.SetPlataformas(plataformasNivel1)
			jugador.SetFosasSuelo(pozasLavaNivel1)
		Else
			jugador.LimpiarPlataformas
			jugador.LimpiarFosasSuelo
		End If
		gestorEnemigos.Initialize
		gestorEnemigos.SetNivel(Starter.nivelActual, seccionesPorNivel)
	End If
	render.Initialize(PantallaJuego)
	render.SetJugador(jugador)

	If estadoActual = ST_JUGANDO Then
		enemigosActivados = False
		jugador.IniciarAparicion
		render.ReiniciarAparicion
		SetControlesVisibles(False)
		gestorEnemigos.SetEsperaAparicion(True)
	End If

	' Aplicar mejoras del run actual al jugador
	AplicarMejorasAlJugador

	' Crear botón táctil de Giga Attack si no está creado
	If PanelGiga.IsInitialized = False Then
		PanelGiga.Initialize("PanelGiga")
		Dim gigaSize As Int = 55dip
		Dim gX As Int = BotonSalto.Left - 68dip
		Dim gY As Int = BotonSalto.Top - 35dip
		Activity.AddView(PanelGiga, gX, gY, gigaSize, gigaSize)
	End If

	joyCentroX = PanelJoystick.Width  / 2
	joyCentroY = PanelJoystick.Height / 2
	joyRadio   = PanelJoystick.Width  / 3


	cvsListo = True
	boss.Initialize(0, SUELO_Y, BOSS_CRUSHER, anchoPantalla, 0)
	boss.activo = False
	boss.vivo = False
	bossActivo = False
	derrotoBossEnEsteNivel = False
	timerVictoriaBoss = 0
	celebrandoVictoriaBoss = False
	gestorMejoras.Initialize   ' preparar el pool de mejoras
	modalMejorasActivo = False
	modalOferta.Initialize     ' Fix bug 3: inicializar antes del primer uso
	modalTick = 0

	' Inicializar sistema de diálogo
	If colaDialogos.IsInitialized = False Then colaDialogos.Initialize Else colaDialogos.Clear
	If dialogoSeccionesVistas.IsInitialized = False Then dialogoSeccionesVistas.Initialize Else dialogoSeccionesVistas.Clear
	dialogoActivo = False
	dialogoJefeSpawneado = False
	VerificarDialogosPorSeccion(0)

	Log("Nivel " & Starter.nivelActual & " inicializado — " & seccionesPorNivel & " secciones")
End Sub
' Aplica todos los efectos acumulados en Starter al jugador
' Se llama en InicializarJuego al arrancar cada nivel
Private Sub AplicarMejorasAlJugador
	' Vida máxima con bonus de run y perks permanentes
	Dim vidaMax As Int = 20 + Starter.vidaMaxBonus + Starter.permBonusHP

	If Starter.vidaFullPendiente Then
		' La mejora RESTORE ENERGY sana al máximo al inicio del nivel
		jugador.vidaX = vidaMax
		Starter.vidaFullPendiente = False
	Else
		' Limitar la vida al nuevo máximo si subió
		jugador.vidaX = Min(jugador.vidaX, vidaMax)
	End If

	' Las demás mejoras (multDano, tieneDoble, etc.) las leerá
	' ClaseJugador directamente desde Starter.multDano, Starter.tieneDoble, etc.
	' cuando genere los proyectiles
	If Starter.vidaFullGrande Then
		jugador.vidaX = 20 + Starter.vidaMaxBonus + Starter.permBonusHP
		Starter.vidaFullGrande = False
	End If

	Log("Mejoras aplicadas: dano x" & Starter.multDano & " | vidaMax=" & vidaMax)
End Sub
' Cuántas secciones tiene cada nivel: 4 fases de combate (0..3) + 1 arena de boss (sección 4)
Private Sub GetSeccionesPorNivel(nivel As Int) As Int
	Return 5
End Sub

' Asignación de jefes: Colossus (Nv 0 Tutorial), Crusher (Nv 1), Phantom (Nv 2), Titan (Nv 3), Sigma (Nv 4)
Private Sub ObtenerTipoBoss(nivel As Int) As Int
	If Starter.nivelActual = 1 Then Return BOSS_DINOREX
	Select Case nivel
		Case 0    : Return BOSS_TUTORIAL
		Case 1    : Return BOSS_DINOREX
		Case 2    : Return BOSS_CRUSHER
		Case 3    : Return BOSS_TITAN
		Case 4    : Return BOSS_PHANTOM
		Case Else : Return BOSS_SIGMA
	End Select
End Sub

' ─────────────────────────────────────────────────────────────
'  LÓGICA
' ─────────────────────────────────────────────────────────────
Sub ActualizarLogica
	' Actualizar límites de pared actuales para Wall Slide & Wall Climb (escalada)
	Dim limDerActivo As Float = mundoAncho
	Dim limIzqActivo As Float = xLimiteIzquierdo
	If Starter.modoTutorialCuphead = False Then
		If enArenaBoss Then
			limIzqActivo = xInicioArena + 12dip
			limDerActivo = xFinArena - 12dip
		Else If bossActivo And boss.activo Then
			limDerActivo = camX + anchoPantalla - 12dip
		Else If esclusa2.completada = False And estadoActual <> ST_TRANSICION_PUERTA Then
			' Puerta A de la esclusa bloquea físicamente el avance mientras esté cerrada
			limDerActivo = esclusa2.xPuertaA
		End If
	End If
	jugador.SetLimitesPared(limIzqActivo, limDerActivo)

	If Starter.modoTutorialCuphead Then
		jugador.vidaX = 20

		' 1. Chequeo de barricada de Buster destruida
		If barreraBusterDestruida = False Then
			Dim torretaViva As Boolean = False
			Dim kEn As Int
			For kEn = 0 To gestorEnemigos.enemigos.Size - 1
				Dim mapEn As Map = gestorEnemigos.enemigos.Get(kEn)
				If mapEn.Get("tipo") = gestorEnemigos.TIPO_TUTORIAL_TORRETA Then
					torretaViva = True
					Exit
				End If
			Next
			If torretaViva = False Then
				barreraBusterDestruida = True
				Dim pIdx As Int
				For pIdx = plataformasCuphead.Size - 1 To 0 Step -1
					Dim pTemp As Map = plataformasCuphead.Get(pIdx)
					If pTemp.Get("tipo") = "BARRERA_BUSTER" Then
						plataformasCuphead.RemoveAt(pIdx)
					End If
				Next
				jugador.SetPlataformas(plataformasCuphead)
				render.MostrarBannerLogro("¡BARRICADA DESTRUIDA! CAMINO DESPEJADO")
			End If
		End If

		' 2. Chequeo de drones de Giga Attack destruidos
		If barreraGigaDestruida = False Then
			Dim dronVivo As Boolean = False
			Dim kDron As Int
			For kDron = 0 To gestorEnemigos.enemigos.Size - 1
				Dim mapDron As Map = gestorEnemigos.enemigos.Get(kDron)
				If mapDron.Get("tipo") = gestorEnemigos.TIPO_TUTORIAL_DRON Then
					dronVivo = True
					Exit
				End If
			Next
			If dronVivo = False Then
				barreraGigaDestruida = True
				Dim gIdx As Int
				For gIdx = plataformasCuphead.Size - 1 To 0 Step -1
					Dim pGTemp As Map = plataformasCuphead.Get(gIdx)
					If pGTemp.Get("tipo") = "BARRERA_GIGA" Then
						plataformasCuphead.RemoveAt(gIdx)
					End If
				Next
				jugador.SetPlataformas(plataformasCuphead)
				render.MostrarBannerLogro("¡CAMPO DE ENERGÍA DISUELTO!")
			End If
		End If

		' 3. Moneda / Fichas de Recompensa
		If monedaTutorialRecogida = False Then
			If jugador.pX >= 3620dip And jugador.pX <= 3740dip Then
				monedaTutorialRecogida = True
				Starter.chipsRun = Starter.chipsRun + 100
				Starter.chipsTotales = Starter.chipsTotales + 100
				Starter.MiDB.AgregarChips(Starter.usuarioActual, 100)
				render.MostrarBannerLogro("¡RECOMPENSA OBTENIDA! +100 FICHAS")
			End If
		End If

		' 4. Salida por la compuerta dorada
		If jugador.pX >= 3870dip Then
			Starter.modoTutorialCuphead = False
			Starter.nivelActual = 0
			jugador.LimpiarPlataformas
			InicializarSiguienteNivel
			CambiarEstado(ST_MAPA)
			mapaTick = 0
			mapaRecorrido = 1.0
			SetControlesVisibles(False)
			Return
		End If
	End If

	' Actualizar física y estados de esclusas de puertas dobles
	ActualizarEsclusas

	' Detección de contacto con esclusa de transición (solo en modo campaña y con sector despejado)
	If Starter.modoTutorialCuphead = False And gestorEnemigos.HayEnemigos = False And bossActivo = False Then
		Dim idPuertaContacto As Int = HayContactoPuerta(jugador.pX, jugador.pY)
		If idPuertaContacto > 0 Then
			IniciarTransicionEsclusa(idPuertaContacto)
			Return
		End If
	End If

	Dim moveXActual As Float = joyX
	Dim dashActual As Boolean = presDash
	Dim saltoActual As Boolean = presSalto
	Dim disparoActual As Boolean = presDisparo

	If Starter.modoControl = "MANDO" And gamepad.IsInitialized Then
		moveXActual = gamepad.GetMoveX
		dashActual = gamepad.IsDash
		saltoActual = gamepad.IsJump
		disparoActual = gamepad.IsShoot

		If gamepad.JustPressedGiga Then
			Dim lanzoGiga As Boolean = jugador.IniciarGigaAttack(gestorEnemigos, boss, render)
			If lanzoGiga Then
				ChequearLogro("SOBRECARGA_GIGA", "SOBRECARGA: Giga Attack Activado", 250)
				Log("GIGA ATTACK ACTIVADO DESDE MANDO!")
			End If
		End If
	End If

	jugador.Mover(moveXActual, dashActual)

	' Confinamiento estricto en la Arena del Jefe
	If enArenaBoss Then
		Dim xMinArena As Float = xInicioArena + 12dip
		Dim xMaxArena As Float = xFinArena - jugador.PW - 12dip
		If jugador.pX < xMinArena Then jugador.pX = xMinArena
		If jugador.pX > xMaxArena Then jugador.pX = xMaxArena
	End If

	jugador.AplicarFisica(saltoActual)

	' Detección de daño térmico continuo y rebote en pozas de lava (Nivel 1)
	If Starter.nivelActual = 1 Then
		VerificarColisionLava(jugador, SUELO_Y)
	End If
	jugador.GestionarDisparo(disparoActual)
	jugador.ActualizarProyectiles(camX, anchoPantalla)
	If jugador.GetIsAparicion Then
		jugador.LimpiarProyectiles
		gestorEnemigos.LimpiarProyectiles
	Else
		If enemigosActivados = False Then
			enemigosActivados = True
			If Starter.modoTutorialCuphead Then
				gestorEnemigos.SetEsperaAparicion(False)
			Else
				gestorEnemigos.ActivarEnemigosMundo(anchoPantalla, SUELO_Y)
			End If
			SetControlesVisibles(True)
		End If
		gestorEnemigos.Actualizar(jugador, camX, anchoPantalla, SUELO_Y, render)
	End If

	' Evaluación de logros dinámicos
	If puntuacion > 0 Then
		ChequearLogro("PRIMERA_SANGRE", "PRIMERA SANGRE: Enemigo Abatido", 100)
	End If
	If jugador.GetIsWallSliding Then
		ChequearLogro("ESCALADOR_EXPERTO", "ESCALADOR: Wall Kick Dominado", 150)
	End If

	' Actualizar drops de salud y magnetismo hacia Mega Man
	Dim vidaCurada As Int = render.ActualizarDrops(jugador.pX, jugador.pY, jugador.PW, jugador.PH, SUELO_Y)
	If vidaCurada > 0 Then
		Dim vMax As Int = 20 + Starter.vidaMaxBonus + Starter.permBonusHP
		jugador.vidaX = Min(vMax, jugador.vidaX + vidaCurada)
	End If

	' Actualizar animación ascendente de textos de daño flotantes
	render.ActualizarTextosFlotantes

	' Temporizador de permanencia en sección limpia
	If gestorEnemigos.HayEnemigos = False And bossActivo = False Then
		timerSeccionLimpia = timerSeccionLimpia + 1
	Else
		timerSeccionLimpia = 0
	End If

	VerificarSpawnBoss   ' comprueba si hay que spawnear el boss
	If bossActivo Then ActualizarBoss
End Sub

' ─────────────────────────────────────────────────────────────
'  CÁMARA CONTINUA ESTILO MEGA MAN X (DEADZONE HORIZONTAL Y LÍMITES)
' ─────────────────────────────────────────────────────────────
Sub ActualizarCamara
	If Starter.modoTutorialCuphead Then
		Dim targetCamXC As Float = jugador.pX - anchoPantalla * 0.35
		If targetCamXC < sectorMinX Then targetCamXC = sectorMinX
		Dim maxCamXC As Float = sectorMaxX - anchoPantalla
		If maxCamXC < sectorMinX Then maxCamXC = sectorMinX
		If targetCamXC > maxCamXC Then targetCamXC = maxCamXC
		camX = camX + (targetCamXC - camX) * 0.15
		Return
	End If

	' • ARENA DE JEFE: CÁMARA CONGELADA Y CONFINAMIENTO ABSOLUTO (1 PANTALLA) •
	If enArenaBoss Then
		camX = xInicioArena
		Dim limiteArenaIzq As Float = xInicioArena + 12dip
		Dim limiteArenaDer As Float = xFinArena - jugador.PW - 12dip
		If jugador.pX < limiteArenaIzq Then jugador.pX = limiteArenaIzq
		If jugador.pX > limiteArenaDer Then jugador.pX = limiteArenaDer

		gestorEnemigos.VerificarSeccion(seccionesPorNivel - 1, anchoPantalla, SUELO_Y)
		VerificarDialogosPorSeccion(seccionesPorNivel - 1)

		If derrotoBossEnEsteNivel And nivelCompleto = False Then
			nivelCompleto = True
		End If
		Return
	End If

	' ── SECCIÓN ACTIVA (Mantiene compatibilidad con oleadas y diálogos) ──
	Dim seccion As Int = Floor(jugador.pX / anchoPantalla)
	If seccion >= seccionesPorNivel Then seccion = seccionesPorNivel - 1
	If seccion < 0 Then seccion = 0

	' ── Detección de paso a siguiente sección / subnivel ─────
	If seccion <> seccionPrevia Then
		seccionPrevia = seccion
		timerSeccionLimpia = 0
	End If

	' ── RESTRICCIÓN DE RETROCESO (ESCLUSA / SECTOR) ─────────
	Dim limIzqEfectivo As Float = Max(xLimiteIzquierdo, sectorMinX)
	If jugador.pX < limIzqEfectivo Then
		jugador.pX = limIzqEfectivo
		seccion    = Floor(jugador.pX / anchoPantalla)
		If seccion >= seccionesPorNivel Then seccion = seccionesPorNivel - 1
		If seccion < 0 Then seccion = 0
	End If

	' ── CÁMARA CONTINUA CON DEADZONE HORIZONTAL (MEGA MAN X) ──
	' Margen izquierdo de seguimiento: 35% del ancho de pantalla
	' Margen derecho de seguimiento: 50% del ancho de pantalla
	Dim deadzoneIzq As Float = anchoPantalla * 0.35
	Dim deadzoneDer As Float = anchoPantalla * 0.50
	Dim pantallaX As Float = jugador.pX - camX
	Dim targetCamX As Float = camX

	If pantallaX > deadzoneDer Then
		' Jugador supera el margen derecho -> interpolar cámara hacia adelante
		targetCamX = jugador.pX - deadzoneDer
	Else If pantallaX < deadzoneIzq Then
		' Jugador supera el margen izquierdo -> interpolar cámara hacia atrás
		targetCamX = jugador.pX - deadzoneIzq
	End If

	' Acotar estrictamente (Clamped) entre sectorMinX y (sectorMaxX - anchoPantalla)
	Dim maxCamX As Float = sectorMaxX - anchoPantalla
	If maxCamX < sectorMinX Then maxCamX = sectorMinX

	If targetCamX < sectorMinX Then
		targetCamX = sectorMinX
	Else If targetCamX > maxCamX Then
		targetCamX = maxCamX
	End If

	' Suavizado Lerp (factor 0.18) hacia la posición objetivo cuando el jugador supera la deadzone
	If Abs(camX - targetCamX) > 1.0 Then
		camX = camX + (targetCamX - camX) * 0.18
	Else
		camX = targetCamX
	End If

	' Clamping estricto de camX como garantía
	If camX < sectorMinX Then camX = sectorMinX
	If camX > maxCamX Then camX = maxCamX

	' Notificar al gestor qué sección está activa ahora
	gestorEnemigos.VerificarSeccion(seccion, anchoPantalla, SUELO_Y)
	VerificarDialogosPorSeccion(seccion)

	' • LÍMITE DERECHO DE AVANCE (CLAMPEADO EN PUERTA A DURANTE EXPLORACIÓN) •
	Dim esArena As Boolean = (seccion >= seccionesPorNivel - 1)

	If sectorMaxX > 0 Then
		Dim limiteSectorDer As Float = sectorMaxX - jugador.PW
		If jugador.pX > limiteSectorDer Then jugador.pX = limiteSectorDer
	Else If mundoAncho > 0 Then
		Dim limiteMundoDer As Float = mundoAncho - jugador.PW
		If jugador.pX > limiteMundoDer Then jugador.pX = limiteMundoDer
	End If

	If esArena And gestorEnemigos.HayEnemigos = False And nivelCompleto = False Then
		' En la arena del jefe, el nivel SOLO se completa cuando el Boss haya sido abatido
		If derrotoBossEnEsteNivel Then
			nivelCompleto = True
		End If
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  Fija los límites del sector activo para acotar la cámara
' ─────────────────────────────────────────────────────────────
Public Sub FijarLimitesSector(minX As Float, maxX As Float)
	sectorMinX = minX
	sectorMaxX = maxX
	If xLimiteIzquierdo < minX Then xLimiteIzquierdo = minX

	Dim maxCamX As Float = sectorMaxX - anchoPantalla
	If maxCamX < sectorMinX Then maxCamX = sectorMinX

	If camX < sectorMinX Then camX = sectorMinX
	If camX > maxCamX Then camX = maxCamX
End Sub

' ─────────────────────────────────────────────────────────────
'  Desplazamiento forzado de cámara para transiciones cinemáticas
'  Retorna True cuando alcanza el objetivo dentro de un umbral de 2 pixels
' ─────────────────────────────────────────────────────────────
Public Sub DesplazarCamaraHacia(targetX As Float, velocidad As Float) As Boolean
	Dim maxCamX As Float = sectorMaxX - anchoPantalla
	If maxCamX < sectorMinX Then maxCamX = sectorMinX

	Dim clampedTarget As Float = targetX
	If clampedTarget < sectorMinX Then clampedTarget = sectorMinX
	If clampedTarget > maxCamX Then clampedTarget = maxCamX

	Dim diff As Float = clampedTarget - camX
	If Abs(diff) <= 2.0 Then
		camX = clampedTarget
		Return True
	End If

	Dim vel As Float = velocidad
	If vel <= 0 Then vel = 0.18

	If vel < 1.0 Then
		camX = camX + diff * vel
	Else
		Dim paso As Float = Min(Abs(diff), vel)
		If diff > 0 Then
			camX = camX + paso
		Else
			camX = camX - paso
		End If
	End If

	If Abs(clampedTarget - camX) <= 2.0 Then
		camX = clampedTarget
		Return True
	End If

	Return False
End Sub

' •
'  FIJAR ARENA DEL JEFE (CÁMARA CONGELADA Y LÍMITES ESTRICTOS)
' •
Public Sub FijarArenaBoss(xInicio As Float, xFin As Float)
	enArenaBoss = True
	xInicioArena = xInicio
	xFinArena = xFin
	sectorMinX = xInicio
	sectorMaxX = xFin
	xLimiteIzquierdo = xInicio + 12dip
	camX = xInicio
	mundoAncho = xFin
	If jugador.IsInitialized Then
		jugador.SetMundoW(xFin)
		jugador.SetLimitesPared(xInicio + 12dip, xFin - 12dip)
	End If
	Log("Arena Boss fijada estrictamente entre X=" & (xInicio + 12dip) & " y X=" & (xFin - 12dip))
End Sub

' ─────────────────────────────────────────────────────────────
'  RENDERIZADO — aplica Screen Shake, Drops, Popups de Daño y HUD
' ─────────────────────────────────────────────────────────────
Sub Renderizar
	If Starter.modoTutorialCuphead Then
		Dim camXRenderT As Float = camX + render.GetShakeOffsetX
		render.DibujarTutorialCuphead(jugador, camXRenderT, anchoPantalla, PantallaJuego.Height, SUELO_Y, tickRender, plataformasCuphead, 3900dip)
		render.DibujarEnemigos(gestorEnemigos.enemigos, camXRenderT, anchoPantalla)
		render.DibujarProyectilesJugador(jugador.proyectiles, camXRenderT)
		render.DibujarProyectilesEnemigos(gestorEnemigos.proyectilesEnemigos, camXRenderT)
		render.DibujarExplosiones(gestorEnemigos.explosiones, camXRenderT)
		render.DibujarJugador(jugador, camXRenderT)
		render.DibujarParticulas(camXRenderT)
		render.DibujarEfectosGiga(camXRenderT, anchoPantalla, PantallaJuego.Height)
		render.DibujarHUD(jugador.vidaX, puntuacion, PanelJoystick, joyCentroX, joyCentroY, joyRadio, joyDrawX, joyDrawY, anchoPantalla, 1, 1, False)
		If PanelJoystick.IsInitialized Then
			If PanelJoystick.Visible Then
				render.DibujarControles(BotonSalto, PanelDisparo, PanelDash, PanelGiga)
			End If
		End If
		render.DibujarBannerLogro(anchoPantalla)
		Return
	End If
	' Sacudida de pantalla si está activa
	Dim camXRender As Float = camX + render.GetShakeOffsetX

	render.DibujarFondo(SUELO_Y, PantallaJuego.Height, anchoPantalla, gestorEnemigos.HayEnemigos, camXRender)

	' Topología de Nivel 1 (plataformas, pozas de lava, túnel techado y arena de jefe)
	If Starter.nivelActual = 1 Then
	render.DibujarTopologiaNivel1(camXRender, anchoPantalla, PantallaJuego.Height, SUELO_Y, tickRender, pozasLavaNivel1, plataformasNivel1, xTunelInicio, xFinNivelRegular, enArenaBoss, xInicioArena, xFinArena)
	End If
	render.DibujarDrops(camXRender, tickRender)
	render.DibujarEnemigos(gestorEnemigos.enemigos, camXRender, anchoPantalla)
	render.DibujarProyectilesJugador(jugador.proyectiles, camXRender)
	render.DibujarProyectilesEnemigos(gestorEnemigos.proyectilesEnemigos, camXRender)
	render.DibujarExplosiones(gestorEnemigos.explosiones, camXRender)

	' Boss y sus proyectiles (encima de los enemigos normales)
	If bossActivo And boss.activo Then
		render.DibujarBoss(boss, camXRender, tickRender)
		render.DibujarProyectilesBoss(boss.proyectilesBoss, camXRender)

	End If

	' Camara interior / pared de fondo de la esclusa pre-boss (detras de Mega Man)
	Dim dibujarCallejonEsclusa As Boolean = False
	If esclusa2.progresoA > 0.0 Or esclusa2.progresoB > 0.0 Or estadoActual = ST_TRANSICION_PUERTA Or enArenaBoss Then
		dibujarCallejonEsclusa = True
	Else If jugador.IsInitialized Then
		If jugador.pX >= esclusa2.xPuertaA - 8dip Then dibujarCallejonEsclusa = True
	End If
	If dibujarCallejonEsclusa Then
		render.DibujarEsclusaFondo(esclusa2, camXRender, SUELO_Y)
	End If

	render.DibujarJugador(jugador, camXRender)

	' Compuertas blindadas, marcos frontales y balizas LED de la esclusa (delante de Mega Man)
	render.DibujarEsclusa(esclusa2, camXRender, SUELO_Y, tickRender, gestorEnemigos.HayEnemigos)

	' Descarga luminosa del Giga Attack
	render.DibujarEfectosGiga(camXRender, anchoPantalla, PantallaJuego.Height)

	' Textos flotantes de combate (números de daño)
	render.DibujarTextosFlotantes(camXRender)

	Dim radHUD As Float = joyRadio
	If PanelJoystick.IsInitialized Then
		If PanelJoystick.Visible = False Then radHUD = 0
	End If

	If modalMejorasActivo = False And gameOverActivo = False And modalPausaActivo = False And victoriaActiva = False Then
		If estadoActual = ST_TRANSICION_PUERTA Then
			If subFasePuerta <> 3 Then
				Dim seccionActProg As Int = Floor(jugador.pX / anchoPantalla) + 1
				Dim esArenaHUD As Boolean = (bossActivo Or seccionActProg >= seccionesPorNivel)
				render.DibujarHUD(jugador.vidaX, puntuacion, PanelJoystick, joyCentroX, joyCentroY, radHUD, joyDrawX, joyDrawY, anchoPantalla, seccionActProg, seccionesPorNivel, esArenaHUD)
			End If
		Else
			Dim seccionActProg As Int = Floor(jugador.pX / anchoPantalla) + 1
			Dim esArenaHUD As Boolean = (bossActivo Or seccionActProg >= seccionesPorNivel)
			render.DibujarHUD(jugador.vidaX, puntuacion, PanelJoystick, joyCentroX, joyCentroY, radHUD, joyDrawX, joyDrawY, anchoPantalla, seccionActProg, seccionesPorNivel, esArenaHUD)
			If PanelJoystick.IsInitialized Then
				If PanelJoystick.Visible Then
					render.DibujarControles(BotonSalto, PanelDisparo, PanelDash, PanelGiga)
				End If
			End If
		End If
	End If

	' Banner flotante de logros desbloqueados
	render.DibujarBannerLogro(anchoPantalla)
End Sub

' ============================================================
' ChequearLogro — evalúa y otorga logros no repetibles en BD
' ============================================================
Public Sub ChequearLogro(idLogro As String, nombreVisual As String, puntosBonus As Int)
	If Starter.usuarioActual = "" Then Return
	If Starter.MiDB.IsInitialized = False Then Return
	If Starter.MiDB.DesbloquearLogro(Starter.usuarioActual, idLogro) Then
		render.MostrarBannerLogro(nombreVisual)
		puntuacion = puntuacion + puntosBonus
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  REINICIAR el nivel desde cero (botón REINTENTAR)
' ─────────────────────────────────────────────────────────────
Private Sub ReiniciarJuego
	' En roguelite, morir = perder TODAS las mejoras y empezar desde nivel 1
	Starter.ResetearRun
	modalMejorasActivo = False
	modalTick = 0
	modalPausaActivo   = False
	modalPausaTick     = 0
	victoriaActiva     = False
	vicTickCounter     = 0
	nivelCompleto = False
	gameOverActivo     = False
	goTickCounter      = 0
	bossActivo         = False
	derrotoBossEnEsteNivel = False
	timerVictoriaBoss = 0
	celebrandoVictoriaBoss = False
	regenTimer = 0
	joyX              = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto         = False : presDisparo = False : presDash = False
	camX              = 0 : xLimiteIzquierdo = 0
	enArenaBoss       = False
	ConfigurarEsclusas(anchoPantalla, SUELO_Y)
	subFasePuerta     = 0 : puertaAnimTimer = 0 : puertaTransicionId = 0
	puntuacion        = 0 : contadorAutoguardado = 0 : tickRender = 0
	seccionPrevia     = 0 : timerSeccionLimpia = 0
	
	render.ReiniciarEstadoMuerte
	jugador.ReiniciarPosicion(SUELO_Y, mundoAncho)
	jugador.Reiniciar
	jugador.vidaX = 20 + Starter.permBonusHP
	If Starter.nivelActual = 1 Then
		ConfigurarTopologiaNivel1(anchoPantalla, SUELO_Y)
		jugador.SetPlataformas(plataformasNivel1)
		jugador.SetFosasSuelo(pozasLavaNivel1)
	Else
		jugador.LimpiarPlataformas
		jugador.LimpiarFosasSuelo
	End If
	gestorEnemigos.Initialize
	gestorEnemigos.SetNivel(Starter.nivelActual, seccionesPorNivel)
	boss.Initialize(0, SUELO_Y, BOSS_CRUSHER, anchoPantalla, 0)
	boss.activo = False
	boss.vivo = False
	bossActivo = False
	SetControlesVisibles(False)

	' Reiniciar diálogos para el nuevo run
	If colaDialogos.IsInitialized = False Then colaDialogos.Initialize Else colaDialogos.Clear
	If dialogoSeccionesVistas.IsInitialized = False Then dialogoSeccionesVistas.Initialize Else dialogoSeccionesVistas.Clear
	dialogoActivo = False
	dialogoJefeSpawneado = False
	VerificarDialogosPorSeccion(0)

	enemigosActivados = False
	gestorEnemigos.SetEsperaAparicion(True)
	Log("Run reiniciado desde nivel " & Starter.nivelActual & " sin mejoras")
	CambiarEstado(ST_JUGANDO)

	' Al reiniciar el juego: mostrar el mapa durante 2 segundos con el token en el Sector 0
	If Starter.nivelActual = 0 Then
		CambiarEstado(ST_MAPA)
		mapaTick = 0
		mapaRecorrido = 1.0
		SetControlesVisibles(False)
	Else
		jugador.IniciarAparicion
		render.ReiniciarAparicion
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  HELPER — verificar si el toque cayó en el botón de la Pantalla de Victoria
' ─────────────────────────────────────────────────────────────
Private Sub VerificarTouchVictoria(absX As Float, absY As Float)
	If absX >= render.GetBtnVicContinuarL And absX <= render.GetBtnVicContinuarR And _
       absY >= render.GetBtnVicContinuarT And absY <= render.GetBtnVicContinuarB Then
		Starter.ResetearRun
		StartActivity(ActRanking)
		Activity.Finish
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  HELPER — verificar si el toque cayó en un botón del Game Over
'  absX/absY son coordenadas absolutas de pantalla (no relativas al panel)
' ─────────────────────────────────────────────────────────────
Private Sub VerificarTouchGameOver(absX As Float, absY As Float)
	' ¿Tocó REINTENTAR?
	If absX >= render.GetGOReinL  And absX <= render.GetGOReinR And _
       absY >= render.GetGOReinT  And absY <= render.GetGOReinB Then
		ReiniciarJuego
		Return
	End If
	' ¿Tocó SALIR?
	If absX >= render.GetGOSalirL And absX <= render.GetGOSalirR And _
       absY >= render.GetGOSalirT And absY <= render.GetGOSalirB Then
		Starter.ResetearRun
		StartActivity(Main)
		Activity.Finish
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  CONTROL DEL MODAL DE PAUSA
' ─────────────────────────────────────────────────────────────
Public Sub AbrirPausa
	If estadoActual = ST_MEJORAS Or estadoActual = ST_GAMEOVER Or estadoActual = ST_TRANSICION_PUERTA Or jugador.GetMuerto Then Return
	modalPausaTick   = 0
	modalPausaResumen = gestorMejoras.ObtenerResumenMejorasActivas
	joyX = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto = False : presDisparo = False : presDash = False
	CambiarEstado(ST_PAUSA)
End Sub

Public Sub CerrarPausa
	modalPausaTick   = 0
	joyX = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto = False : presDisparo = False : presDash = False
	CambiarEstado(ST_JUGANDO)
End Sub

Public Sub SeleccionarOpcionPausaPorIndice(idx As Int)
	Select idx
		Case 0: ' REANUDAR
			focusPausaIndex = 0
		CerrarPausa
		Case 1: ' REINICIAR
			modalPausaActivo = False
			ReiniciarJuego
		Case 2: ' SALIR AL MENÚ
			modalPausaActivo = False
			Starter.ResetearRun
			StartActivity(Main)
			Activity.Finish
	End Select
End Sub

Public Sub SeleccionarCartaPorIndice(idx As Int)
	If modalOferta.IsInitialized = False Or modalOferta.Size = 0 Then Return
	If idx < 0 Or idx >= modalOferta.Size Then Return

	Dim mapOferta As Map = modalOferta.Get(idx)
	Dim idElegido As Int = mapOferta.Get("id")

	AplicarMejoraSector("" & idElegido)
	modalMejorasActivo = False
	modalTick = 0

	joyX = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto = False : presDisparo = False : presDash = False
	If gamepad.IsInitialized Then gamepad.ResetearInputs

	AplicarMejorasAlJugador
	GestorAudio.DuckingMusica(False)

	If estadoActual = ST_TRANSICION_PUERTA Then
		subFasePuerta = 4
		puertaAnimTimer = 0
		AbrirPuertaB(puertaTransicionId)
		PlaySfxPuertaAbrir
		panCamaraObjetivo = xInicioArena
		Log("Esclusa Fase 4: Carta de mejora aplicada (" & idElegido & "). Abriendo Puerta B y paneo hacia la Arena.")
		Return
	End If

	' Avanzar al siguiente nivel (post-boss regular)
	Starter.MarcarJefeDerrotado(Starter.nivelActual)

	If Starter.nivelActual = 9 Then
		puntuacion = puntuacion + 5000
		Starter.MiDB.GuardarProgreso(Starter.usuarioActual, 9, puntuacion, jugador.vidaX)
		vicTickCounter = 0
		CambiarEstado(ST_VICTORIA)
	Else
		mapaTick = 0
		mapaRecorrido = 0.0
		CambiarEstado(ST_MAPA)
		If Starter.nivelActual = 1 Then
			Starter.MarcarJefeDerrotado(1)
			Starter.elementoActivo = "FUEGO"
			If Starter.elementosDesbloqueados.IsInitialized = False Then Starter.elementosDesbloqueados.Initialize
			If Starter.elementosDesbloqueados.IndexOf("FUEGO") = -1 Then
				Starter.elementosDesbloqueados.Add("FUEGO")
			End If
		End If
		Log("Nivel de Jefe " & Starter.nivelActual & " completado. Regresando a ST_MAPA (Stage Select).")
	End If
End Sub

Private Sub RegistrarEntradaTactil
	If Starter.modoControl = "MANDO" Then Return
	If gamepad.IsInitialized Then
		If gamepad.GetMandoActivo Then
			gamepad.NotificarToquePantalla
		End If
	End If
	If controlesVisiblesActuales = False And estadoActual = ST_JUGANDO Then
		controlesVisiblesActuales = True
		SetControlesVisibles(True)
	End If
End Sub

Private Sub VerificarTouchModalPausa(absX As Float, absY As Float)
	' 1. ¿Tocó REANUDAR?
	If absX >= render.GetBtnPausaReanudarL And absX <= render.GetBtnPausaReanudarR And _
       absY >= render.GetBtnPausaReanudarT And absY <= render.GetBtnPausaReanudarB Then
		focusPausaIndex = 0
		CerrarPausa
		Return
	End If

	' 2. ¿Tocó REINICIAR?
	If absX >= render.GetBtnPausaReiniciarL And absX <= render.GetBtnPausaReiniciarR And _
       absY >= render.GetBtnPausaReiniciarT And absY <= render.GetBtnPausaReiniciarB Then
		modalPausaActivo = False
		ReiniciarJuego
		Return
	End If

	' 3. ¿Tocó SALIR AL MENÚ?
	If absX >= render.GetBtnPausaSalirL And absX <= render.GetBtnPausaSalirR And _
       absY >= render.GetBtnPausaSalirT And absY <= render.GetBtnPausaSalirB Then
		modalPausaActivo = False
		Starter.ResetearRun
		StartActivity(Main)
		Activity.Finish
	End If
End Sub

' ═════════════════════════════════════════════════════════════
'  EVENTOS TÁCTILES
' ═════════════════════════════════════════════════════════════

' Habilita Touch en Designer → PantallaJuego → Events → Touch ✅
' Cubre las zonas de modales no alcanzadas por los otros paneles
' ============================================================
'  STAGE SELECT: MÁQUINA DE ESTADOS Y DETECCIÓN TÁCTIL (MEGA MAN X)
' ============================================================
Private Sub DetectarCasillaStageSelect(touchX As Float, touchY As Float) As Int
	Return render.DetectarCasillaStageSelect(touchX, touchY)
End Sub

Private Sub EsToqueBotonIniciar(touchX As Float, touchY As Float) As Boolean
	If render.GetBtnMapaIniciarR > 0 Then
		If touchX >= render.GetBtnMapaIniciarL And touchX <= render.GetBtnMapaIniciarR And _
		   touchY >= render.GetBtnMapaIniciarT And touchY <= render.GetBtnMapaIniciarB Then
			Return True
		End If
	End If
	Return False
End Sub

Private Sub EsToqueMonitorCentral(touchX As Float, touchY As Float) As Boolean
	Dim rMon As Rect = render.GetRectMonitorCentral
	If touchX >= rMon.Left And touchX <= rMon.Right And touchY >= rMon.Top And touchY <= rMon.Bottom Then Return True
	Return False
End Sub

Private Sub ProcesarTouchStageSelect(touchX As Float, touchY As Float)
	Dim idTocado As Int = DetectarCasillaStageSelect(touchX, touchY)
	Dim esBoton As Boolean = EsToqueBotonIniciar(touchX, touchY)
	Dim esMonitor As Boolean = (idTocado = 0 Or EsToqueMonitorCentral(touchX, touchY))

	' 1. Al tocar el botón central "INICIAR MISIÓN":
	If esBoton Then
		If Starter.TodosJefesDerrotados Or jefeCursorActual = 9 Then
			Starter.nivelActual = 9
		Else
			Starter.nivelActual = jefeCursorActual
		End If
		PlaySfxStageStart
		CambiarEstado(ST_JUGANDO)
		InicializarSiguienteNivel
		Return
	End If

	' 2. Acceso Libre al Nivel 9 (Fortaleza de Sigma):
	' Permitir ingresar al Nivel 9 si se toca el monitor central o si se selecciona el nivel 9
	If jefeCursorActual = 9 Or (esMonitor And esBoton = False) Then
		Starter.nivelActual = 9   ' Nivel Final de Sigma
		PlaySfxStageStart
		CambiarEstado(ST_JUGANDO)
		InicializarSiguienteNivel
		Return
	End If

	' 3. Si toca alguna de las 8 casillas de jefes (1 a 8):
	If idTocado >= 1 And idTocado <= 8 Then
		If idTocado = jefeCursorActual Then
			' Al confirmar la casilla del jefe seleccionado: iniciar nivel directamente (acceso libre y repetido)
			Starter.nivelActual = jefeCursorActual
			PlaySfxStageStart
			CambiarEstado(ST_JUGANDO)
			InicializarSiguienteNivel
		Else
			' Toca una casilla diferente: mover cursor a la casilla tocada
			jefeCursorActual = idTocado
			PlaySfxCursor
		End If
		Return
	End If
End Sub

Public Sub PlaySfxCursor
	GestorAudio.PlaySfx("sfx_cursor")
	Starter.Vibrar(12)
End Sub

Public Sub PlaySfxStageStart
	GestorAudio.PlaySfx("sfx_stagestart")
	Starter.Vibrar(35)
End Sub

Sub PantallaJuego_Touch(Action As Int, X As Float, Y As Float)
	If Action = 0 Then RegistrarEntradaTactil
	If estadoActual = ST_TRANSICION_PUERTA Then
		If subFasePuerta = 3 And Action = 0 And modalTick >= 20 Then
			VerificarTouchModal(X, Y)
		End If
		Return
	End If
	If estadoActual = ST_MAPA Or mapaActivo Then
		If Action = 0 Then ProcesarTouchStageSelect(X, Y)
		Return
	End If
	If dialogoActivo Then
		If Action = 0 Then AvanzarDialogo
		Return
	End If
	If victoriaActiva Then
		If Action = 0 Then VerificarTouchVictoria(X, Y)
		Return
	End If
	If modalPausaActivo Then
		If Action = 0 Then VerificarTouchModalPausa(X, Y)
		Return
	End If
	If modalMejorasActivo Then
		If Action = 0 And modalTick >= 45 Then VerificarTouchModal(X, Y)
		Return
	End If
	If gameOverActivo Then
		If Action = 0 Then VerificarTouchGameOver(X, Y)
		Return
	End If
	
	' ¿Tocó el botón de pausa del HUD?
	If Action = 0 Then
		If jugador.IsInitialized Then
			If jugador.GetIsAparicion Then Return
		End If
		If X >= render.GetBtnPausaL And X <= render.GetBtnPausaR And _
           Y >= render.GetBtnPausaT And Y <= render.GetBtnPausaB Then
			AbrirPausa
			Return
		End If
	End If
End Sub

Sub PanelJoystick_Touch(Action As Int, X As Float, Y As Float)
	If Action = 0 Then RegistrarEntradaTactil
	If estadoActual = ST_TRANSICION_PUERTA Then
		If subFasePuerta = 3 And Action = 0 And modalTick >= 20 Then
			VerificarTouchModal(PanelJoystick.Left + X, PanelJoystick.Top + Y)
		End If
		Return
	End If
	If estadoActual = ST_MAPA Or mapaActivo Then
		If Action = 0 Then ProcesarTouchStageSelect(PanelJoystick.Left + X, PanelJoystick.Top + Y)
		Return
	End If
	If dialogoActivo Then
		If Action = 0 Then AvanzarDialogo
		Return
	End If
	If victoriaActiva Then
		If Action = 0 Then VerificarTouchVictoria(PanelJoystick.Left + X, PanelJoystick.Top + Y)
		Return
	End If
	If modalPausaActivo Then
		If Action = 0 Then VerificarTouchModalPausa(PanelJoystick.Left + X, PanelJoystick.Top + Y)
		Return
	End If
	If modalMejorasActivo Then
		If Action = 0 And modalTick >= 45 Then VerificarTouchModal(PanelJoystick.Left + X, PanelJoystick.Top + Y)
		Return
	End If
	If gameOverActivo Then
		If Action = 0 Then VerificarTouchGameOver(PanelJoystick.Left + X, PanelJoystick.Top + Y)
		Return
	End If
	If Action = 0 Or Action = 2 Then
		Dim dx   As Float = X - joyCentroX
		Dim dy   As Float = Y - joyCentroY
		Dim dist As Float = Sqrt(dx * dx + dy * dy)
		If dist > joyRadio Then
			dx = dx / dist * joyRadio
			dy = dy / dist * joyRadio
		End If
		joyX     = dx / joyRadio
		joyDrawX = dx
		joyDrawY = dy
	Else
		joyX     = 0
		joyDrawX = 0
		joyDrawY = 0
	End If
End Sub

Sub BotonSalto_Touch(Action As Int, X As Float, Y As Float)
	If Action = 0 Then RegistrarEntradaTactil
	If estadoActual = ST_TRANSICION_PUERTA Then
		If subFasePuerta = 3 And Action = 0 And modalTick >= 20 Then
			VerificarTouchModal(BotonSalto.Left + X, BotonSalto.Top + Y)
		End If
		Return
	End If
	If estadoActual = ST_MAPA Or mapaActivo Then
		If Action = 0 Then ProcesarTouchStageSelect(BotonSalto.Left + X, BotonSalto.Top + Y)
		Return
	End If
	If dialogoActivo Then
		If Action = 0 Then AvanzarDialogo
		Return
	End If
	If victoriaActiva Then
		If Action = 0 Then VerificarTouchVictoria(BotonSalto.Left + X, BotonSalto.Top + Y)
		Return
	End If
	If modalPausaActivo Then
		If Action = 0 Then VerificarTouchModalPausa(BotonSalto.Left + X, BotonSalto.Top + Y)
		Return
	End If
	If modalMejorasActivo Then
		If Action = 0 And modalTick >= 45 Then VerificarTouchModal(BotonSalto.Left + X, BotonSalto.Top + Y)
		Return
	End If
	If gameOverActivo Then
		If Action = 0 Then VerificarTouchGameOver(BotonSalto.Left + X, BotonSalto.Top + Y)
		Return
	End If
	If Action = 0 Then
		presSalto = True
	Else If Action = 2 Then
		If X < -20dip Or X > BotonSalto.Width + 20dip Or Y < -20dip Or Y > BotonSalto.Height + 20dip Then
			presSalto = False
		End If
	Else
		presSalto = False
	End If
End Sub

Sub PanelDisparo_Touch(Action As Int, X As Float, Y As Float)
	If Action = 0 Then RegistrarEntradaTactil
	If estadoActual = ST_TRANSICION_PUERTA Then
		If subFasePuerta = 3 And Action = 0 And modalTick >= 20 Then
			VerificarTouchModal(PanelDisparo.Left + X, PanelDisparo.Top + Y)
		End If
		Return
	End If
	If estadoActual = ST_MAPA Or mapaActivo Then
		If Action = 0 Then ProcesarTouchStageSelect(PanelDisparo.Left + X, PanelDisparo.Top + Y)
		Return
	End If
	If dialogoActivo Then
		If Action = 0 Then AvanzarDialogo
		Return
	End If
	If victoriaActiva Then
		If Action = 0 Then VerificarTouchVictoria(PanelDisparo.Left + X, PanelDisparo.Top + Y)
		Return
	End If
	If modalPausaActivo Then
		If Action = 0 Then VerificarTouchModalPausa(PanelDisparo.Left + X, PanelDisparo.Top + Y)
		Return
	End If
	If modalMejorasActivo Then
		If Action = 0 And modalTick >= 45 Then VerificarTouchModal(PanelDisparo.Left + X, PanelDisparo.Top + Y)
		Return
	End If
	If gameOverActivo Then
		If Action = 0 Then VerificarTouchGameOver(PanelDisparo.Left + X, PanelDisparo.Top + Y)
		Return
	End If
	If Action = 0 Then
		presDisparo = True
	Else If Action = 2 Then
		If X < -20dip Or X > PanelDisparo.Width + 20dip Or Y < -20dip Or Y > PanelDisparo.Height + 20dip Then
			presDisparo = False
		End If
	Else
		presDisparo = False
	End If
End Sub

Sub PanelDash_Touch(Action As Int, X As Float, Y As Float)
	If Action = 0 Then RegistrarEntradaTactil
	If estadoActual = ST_TRANSICION_PUERTA Then
		If subFasePuerta = 3 And Action = 0 And modalTick >= 20 Then
			VerificarTouchModal(PanelDash.Left + X, PanelDash.Top + Y)
		End If
		Return
	End If
	If estadoActual = ST_MAPA Or mapaActivo Then
		If Action = 0 Then ProcesarTouchStageSelect(PanelDash.Left + X, PanelDash.Top + Y)
		Return
	End If
	If dialogoActivo Then
		If Action = 0 Then AvanzarDialogo
		Return
	End If
	If victoriaActiva Then
		If Action = 0 Then VerificarTouchVictoria(PanelDash.Left + X, PanelDash.Top + Y)
		Return
	End If
	If modalPausaActivo Then
		If Action = 0 Then VerificarTouchModalPausa(PanelDash.Left + X, PanelDash.Top + Y)
		Return
	End If
	If modalMejorasActivo Then
		If Action = 0 And modalTick >= 45 Then VerificarTouchModal(PanelDash.Left + X, PanelDash.Top + Y)
		Return
	End If
	If gameOverActivo Then
		If Action = 0 Then VerificarTouchGameOver(PanelDash.Left + X, PanelDash.Top + Y)
		Return
	End If
	If Action = 0 Then
		presDash = True
	Else If Action = 2 Then
		If X < -20dip Or X > PanelDash.Width + 20dip Or Y < -20dip Or Y > PanelDash.Height + 20dip Then
			presDash = False
		End If
	Else
		presDash = False
	End If
End Sub

Sub PanelGiga_Touch(Action As Int, X As Float, Y As Float)
	If Action = 0 Then RegistrarEntradaTactil
	If estadoActual = ST_TRANSICION_PUERTA Then
		If subFasePuerta = 3 And Action = 0 And modalTick >= 20 Then
			VerificarTouchModal(PanelGiga.Left + X, PanelGiga.Top + Y)
		End If
		Return
	End If
	If estadoActual = ST_MAPA Or mapaActivo Then
		If Action = 0 Then ProcesarTouchStageSelect(PanelGiga.Left + X, PanelGiga.Top + Y)
		Return
	End If
	If dialogoActivo Then
		If Action = 0 Then AvanzarDialogo
		Return
	End If
	If victoriaActiva Then
		If Action = 0 Then VerificarTouchVictoria(PanelGiga.Left + X, PanelGiga.Top + Y)
		Return
	End If
	If modalPausaActivo Then
		If Action = 0 Then VerificarTouchModalPausa(PanelGiga.Left + X, PanelGiga.Top + Y)
		Return
	End If
	If modalMejorasActivo Then
		If Action = 0 And modalTick >= 45 Then VerificarTouchModal(PanelGiga.Left + X, PanelGiga.Top + Y)
		Return
	End If
	If gameOverActivo Then
		If Action = 0 Then VerificarTouchGameOver(PanelGiga.Left + X, PanelGiga.Top + Y)
		Return
	End If

	If Action = 0 Then
		Dim lanzo As Boolean = jugador.IniciarGigaAttack(gestorEnemigos, boss, render)
		If lanzo Then
			ChequearLogro("SOBRECARGA_GIGA", "SOBRECARGA: Giga Attack Activado", 250)
			Log("GIGA ATTACK ACTIVADO!")
		End If
	End If
End Sub
' ─────────────────────────────────────────────────────────────
'  Spawn del boss cuando el jugador llega a la última sección (arena tras 5 fases)
' ─────────────────────────────────────────────────────────────
Private Sub VerificarSpawnBoss
	If Starter.modoTutorialCuphead Then Return
	If bossActivo Or nivelCompleto Then Return

	' Spawn cuando Mega Man ha ingresado a la Arena del Jefe independiente
	If enArenaBoss And gestorEnemigos.HayEnemigos = False Then
		If jugador.pX >= xInicioArena + 25dip Then
			' Garantizar cámara y límites congelados en la arena
			FijarArenaBoss(xInicioArena, xFinArena)
			Dim bossX As Float = xInicioArena + (anchoPantalla * 0.70)
			Dim tipoBoss As Int = ObtenerTipoBoss(Starter.nivelActual)
			' Coordenada de spawn exacta desde map_nivel1_volcan.json para Burn Dinorex
			If tipoBoss = BOSS_DINOREX Then
				bossX = xInicioArena + (anchoPantalla * 0.72)
			End If
			boss.Initialize(bossX, SUELO_Y, tipoBoss, anchoPantalla, xInicioArena)
			bossActivo = True
			render.AplicarShake(6.0dip, 14)
			Starter.Vibrar(40)
			If tipoBoss = BOSS_DINOREX Then
				GestorAudio.PlaySfxDinorexRoar
			End If
			Log("BOSS SPAWNEADO! Tipo=" & tipoBoss & " en X=" & bossX & " ArenaX=" & xInicioArena)

			' Diálogos cinemáticos de entrada de Boss
			If tipoBoss = BOSS_TUTORIAL And dialogoJefeSpawneado = False Then
				dialogoJefeSpawneado = True
				IniciarDialogo("ALIA // ALERTA ROJA", "¡ADVERTENCIA! Bloqueo térmico masivo. Un mecanoide titánico de asalto 'COLOSSUS-V0' custodia la compuerta.", Colors.RGB(255, 60, 60))
				EncolarDialogo("COLOSSUS-V0 // PROTOTIPO", "AMENAZA IDENTIFICADA... PROTOCOLO DE PURGA URBANA ACTIVADO. INICIANDO SECUENCIA DE ANIQUILACIÓN.", Colors.RGB(255, 120, 20))
			Else If tipoBoss = BOSS_DINOREX And dialogoJefeSpawneado = False Then
				dialogoJefeSpawneado = True
				IniciarDialogo("ALIA // ALERTA TÉRMICA", "¡ADVERTENCIA X! Bloqueo térmico crítico en el núcleo. Burn Dinorex custodia los propulsores de magma.", Colors.RGB(255, 60, 60))
				EncolarDialogo("BURN DINOREX // MAVERICK", "¡RROOOAAARR! ¡Insolente Reploid! ¡Tu frío acero se derretirá ante el poder de mis llamas terrestres!", Colors.RGB(255, 120, 20))
			Else If tipoBoss = BOSS_SIGMA And dialogoJefeSpawneado = False Then
				dialogoJefeSpawneado = True
				IniciarDialogo("SIGMA // LÍDER MAVERICK", "¡Ja, ja, ja! Sigues creyendo en la coexistencia, ingenuo X. Este mundo necesita renacer de las cenizas. ¡Presencia la verdadera evolución Reploid!", Colors.RGB(255, 215, 0))
			End If
		End If
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  Lógica de combate con el boss cada tick
' ─────────────────────────────────────────────────────────────
Private Sub ActualizarBoss
	' 1. Si el boss ya terminó su animación de muerte → SECUENCIA DE CELEBRACIÓN DE VICTORIA EN LA ARENA
	If boss.activo = False Then
		If celebrandoVictoriaBoss = False Then
			celebrandoVictoriaBoss = True
			timerVictoriaBoss = 0
			jugador.SetVictoria(True)
			' Limpiar proyectiles para dejar la arena completamente limpia
			jugador.LimpiarProyectiles
			gestorEnemigos.proyectilesEnemigos.Clear
			boss.proyectilesBoss.Clear
			joyX = 0 : joyDrawX = 0 : joyDrawY = 0
			presSalto = False : presDisparo = False : presDash = False
			SetControlesVisibles(False)
		End If

		timerVictoriaBoss = timerVictoriaBoss + 1

		' Mantener a Mega Man celebrando con su halo y puño en alto durante 150 ticks (~2.5 segundos)
		If timerVictoriaBoss < 150 Then
			Return
		End If

		' Tras los 2.5 segundos de celebración, se completan los hitos y se avanza
		If nivelCompleto = False Then
			puntuacion = puntuacion + 500 * Max(1, Starter.nivelActual)
			Starter.chipsRun = Starter.chipsRun + 25
			Starter.MiDB.AgregarChips(Starter.usuarioActual, 25)
			If boss.tipo = BOSS_TUTORIAL Then
				ChequearLogro("PROLOGO_COMPLETADO", "PRÓLOGO: Autopista Asegurada", 300)
				IniciarDialogo("ALIA // CONTROL HQ", "¡COLOSSUS-V0 ha sido neutralizado! Sus restos abrieron la compuerta a los 4 bastiones Maverick. Elige una mejora táctica antes de partir.", Colors.Cyan)
			End If
			If boss.tipo = BOSS_DINOREX Then
				ChequearLogro("EXTINTOR_DINOREX", "EXTINCIÓN: Burn Dinorex Neutralizado", 500)
				Starter.MarcarJefeDerrotado(1)
				Starter.elementoActivo = "FUEGO"
				If Starter.elementosDesbloqueados.IsInitialized = False Then Starter.elementosDesbloqueados.Initialize
				If Starter.elementosDesbloqueados.IndexOf("FUEGO") = -1 Then
					Starter.elementosDesbloqueados.Add("FUEGO")
				End If
				Log("Recompensa Boss Dinorex: elemento FUEGO activado y desbloqueado en Starter.")
				IniciarDialogo("ALIA // CONTROL HQ", "¡Burn Dinorex ha sido neutralizado! Las corrientes de lava se han estabilizado. Elige una mejora táctica antes de partir.", Colors.Cyan)
			End If
			If boss.tipo = BOSS_CRUSHER Then
				ChequearLogro("DESTRUCTOR_CRUSHER", "DESTRUCTOR: Crusher Derrotado", 500)
				IniciarDialogo("ALIA // CONTROL HQ", "¡Crusher fuera de combate! Los hornos han cesado. Prepárate para la Fortaleza de Titan.", Colors.Cyan)
			End If
			If boss.tipo = BOSS_TITAN Then
				IniciarDialogo("ALIA // CONTROL HQ", "¡El coloso blindado ha cedido! Prepárate para infiltrar la Matriz Cuántica de Phantom.", Colors.Cyan)
			End If
			If boss.tipo = BOSS_PHANTOM Then
				IniciarDialogo("ALIA // CONTROL HQ", "¡Matriz restaurada! Has purgado a Phantom de la red cuántica. ¡La fortaleza central de Sigma está a la vista!", Colors.Cyan)
			End If
			If boss.tipo = BOSS_SIGMA Then
				ChequearLogro("CAZADOR_SIGMA", "LEYENDA S: Sigma Erradicado", 1000)
				IniciarDialogo("ZERO // COMUNICADOR", "Buen trabajo, X... Sigma ha sido eliminado. Regresemos a la base. La paz finalmente ha vuelto al mundo.", Colors.RGB(255, 60, 60))
			End If
			derrotoBossEnEsteNivel = True
			nivelCompleto = True
			Starter.MarcarJefeDerrotado(Starter.nivelActual)
		End If
		Return
	End If

	' 2. Secuencia cinemática de muerte del jefe: explosiones sucesivas, shake y congelación de inputs
	If boss.vivo = False Then
		Dim tMuerte As Int = boss.GetTimerMuerte
		If (tMuerte Mod 9) = 0 Then
			Dim expX As Float = boss.mundoX + Rnd(20dip, Max(21dip, boss.BW - 20dip))
			Dim expY As Float = boss.mundoY + Rnd(20dip, Max(21dip, boss.BH - 20dip))
			gestorEnemigos.CrearExplosion(expX, expY)
			render.AplicarShake(3.5dip, 6)
			Starter.Vibrar(24)
		End If
		boss.Update(jugador.pX, jugador.pY, jugador.PW, jugador.PH)
		' Congelar controles del jugador mientras el boss explota
		joyX = 0 : joyDrawX = 0 : joyDrawY = 0
		presSalto = False : presDisparo = False : presDash = False
		SetControlesVisibles(False)
		Return
	End If

	' 3. FSM del boss — devuelve daño de contacto
	Dim danoBoss As Int = boss.Update(jugador.pX, jugador.pY, jugador.PW, jugador.PH)
	If danoBoss > 0 Then jugador.AplicarDano(danoBoss)

	' Efectos sonoros y estados de combate de Burn Dinorex
	If boss.tipo = BOSS_DINOREX Then
		If boss.estadoActual <> estadoBossPrevio Then
			estadoBossPrevio = boss.estadoActual
			Select estadoBossPrevio
				Case 9 ' S_ROCKET_RUSH
					GestorAudio.PlaySfxRocketRush
				Case 11 ' S_OVERDRIVE
					GestorAudio.PlaySfxDinorexRoar
			End Select
		End If

		If boss.estadoActual = 8 Then ' S_LANZALLAMAS
			GestorAudio.PlaySfxFlamethrower
		End If
	End If

	' 4. Proyectiles del boss vs jugador
	Dim i As Int
	If boss.pedirShake Then
		boss.pedirShake = False
		If boss.tipo = BOSS_DINOREX Then
			' Diferenciar entre choque demoledor contra la pared y aterrizaje de pisotón
			If boss.mundoX <= xInicioArena + 25dip Or boss.mundoX + boss.BW >= xFinArena - 25dip Then
				' Choque demoledor contra la pared en Rocket Rush
				render.AplicarShake(7.0dip, 12)
				Starter.Vibrar(45)
				GestorAudio.PlaySfxWallSmash
			Else
				' Aterrizaje pesado de salto pisotón
				render.AplicarShake(3.5dip, 5)
				Starter.Vibrar(20)
				GestorAudio.PlaySfxDinorexStomp
			End If
		Else
			render.AplicarShake(7.0dip, 12)
			Starter.Vibrar(35)
		End If
	End If

	For i = boss.proyectilesBoss.Size - 1 To 0 Step -1
		Dim p  As Map   = boss.proyectilesBoss.Get(i)
		Dim px As Float = p.Get("x") + p.Get("velX")
		Dim py As Float = p.Get("y") + p.Get("velY")
		If p.ContainsKey("magma") Then
			If p.Get("magma") = True Then
				Dim vyMagma As Float = p.Get("velY") + 0.55
				p.Put("velY", vyMagma)
				If py >= SUELO_Y - 14 Then
					Dim rebMagma As Int = 0
					If p.ContainsKey("rebote") Then rebMagma = p.Get("rebote")
					If rebMagma > 0 Then
						py = SUELO_Y - 14
						p.Put("velY", -Abs(vyMagma) * 0.70)
						p.Put("rebote", rebMagma - 1)
					Else
						boss.proyectilesBoss.RemoveAt(i)
						Continue
					End If
				End If
			End If
		End If
		p.Put("x", px) : p.Put("y", py)

		If px > jugador.GetHurtboxL And px < jugador.GetHurtboxR And _
		   py > jugador.GetHurtboxT And py < jugador.GetHurtboxB Then
			jugador.AplicarDano(p.Get("dano"))
			boss.proyectilesBoss.RemoveAt(i)
			Continue
		End If
		If py > SUELO_Y Or px < camX - 100 Or px > camX + anchoPantalla + 100 Then
			boss.proyectilesBoss.RemoveAt(i)
		End If
	Next

	' ── 5. Proyectiles del jugador vs boss (DETECCIÓN DE IMPACTO Y DAÑO) ──
	For i = jugador.proyectiles.Size - 1 To 0 Step -1
		Dim bala As Map   = jugador.proyectiles.Get(i)
		Dim bx   As Float = bala.Get("x")
		Dim by   As Float = bala.Get("y")

		Dim bBossL As Float = boss.mundoX + boss.BW * 0.15
		Dim bBossR As Float = boss.mundoX + boss.BW * 0.85
		Dim bBossT As Float = boss.mundoY + boss.BH * 0.10
		Dim bBossB As Float = boss.mundoY + boss.BH * 0.96

		If bx > bBossL And bx < bBossR And by > bBossT And by < bBossB Then

			Dim puedeGolpear As Boolean = True

			' TITAN: escudo bloquea el lado frontal
			If boss.tipo = BOSS_TITAN And boss.escudoActivo Then
				Dim centro As Float = boss.mundoX + boss.BW / 2
				Dim balaDerechaDelBoss As Boolean = (bx > centro)
				' Si el escudo está en el mismo lado desde donde viene la bala → bloqueado
				If balaDerechaDelBoss = boss.miraDerecha Then
					puedeGolpear = False
				End If
			End If

			If puedeGolpear Then
				Dim baNivel As Int  = bala.Get("nivel")
				Dim danoBase As Int = 1 + baNivel * 2

				' NOVA BUSTER
				If Starter.superBuster And baNivel = 2 Then danoBase = danoBase * 3

				' Multiplicador global + crítico
				Dim danoDisp As Int = Round(danoBase * Starter.multDano)
				Dim esCritBoss As Boolean = False
				If bala.ContainsKey("critico") Then esCritBoss = bala.Get("critico")
				If esCritBoss Then danoDisp = danoDisp * 2

				' Ventana de vulnerabilidad
				If boss.vulnerable Then danoDisp = danoDisp * 2

				' Bonus elemental contra el boss
				Dim elemBoss As String = "NINGUNO"
				If bala.ContainsKey("elemento") Then elemBoss = bala.Get("elemento")
				If elemBoss = "FUEGO" Or elemBoss = "RAYO" Or elemBoss = "VAPOR_TERMICO" Or elemBoss = "PLASMA_NOVA" Then
					danoDisp = danoDisp + 2   ' Quemadura/Sobrecarga extra al jefe
				End If

				Dim colTxtBoss As Int = Colors.White
				If esCritBoss Then
					colTxtBoss = Colors.RGB(255, 215, 0)
					render.AplicarShake(5.0dip, 6)
				Else
					Select Case elemBoss
					Case "HIELO"          : colTxtBoss = Colors.RGB(60, 220, 255)
					Case "FUEGO"          : colTxtBoss = Colors.RGB(255, 90, 20)
					Case "RAYO"           : colTxtBoss = Colors.RGB(255, 235, 40)
					Case "VAPOR_TERMICO"  : colTxtBoss = Colors.RGB(210, 110, 255)
					Case "PLASMA_NOVA"    : colTxtBoss = Colors.RGB(255, 150, 0)
					Case "SUPERCONDUCTOR" : colTxtBoss = Colors.RGB(100, 245, 255)
					Case Else             : colTxtBoss = Colors.White
					End Select
				End If

				If Starter.elementoActivo <> "" And Starter.elementoActivo <> "NINGUNO" Then
					elemBoss = Starter.elementoActivo
				End If

				Dim danoAplicado As Int = boss.RecibirDanoElemental(danoDisp, elemBoss)

				If boss.tipo = BOSS_DINOREX And elemBoss = "HIELO" Then
					colTxtBoss = Colors.RGB(60, 220, 255)
					render.AgregarTextoFlotante("¡DEBILIDAD! -" & danoAplicado, bx, by - 12dip, colTxtBoss, True)
					render.AplicarShake(6.0dip, 10)
				Else
					render.AgregarTextoFlotante("-" & danoAplicado, bx, by - 12dip, colTxtBoss, esCritBoss)
				End If
			End If
			jugador.proyectiles.RemoveAt(i)   ' el proyectil desaparece siempre (bloqueado o no)
		End If
	Next
End Sub
' Llamar desde tmr_Tick en el bloque de juego normal
Private Sub ActualizarRegen
	If Starter.regenActiva = False Then Return
	If jugador.GetMuerto Then Return
	
	' Si pasaron más de 10 segundos en zona limpia, suspender poderes temporales
	If timerSeccionLimpia >= 600 Then Return

	Dim vidaMax As Int = 20 + Starter.vidaMaxBonus + Starter.permBonusHP
	If jugador.vidaX >= vidaMax Then Return

	regenTimer = regenTimer + 1
	If regenTimer >= 300 Then    ' 1 HP cada ~5 segundos a 60fps
		regenTimer = 0
		jugador.vidaX = Min(vidaMax, jugador.vidaX + 1)
	End If
End Sub
' ============================================================


' ============================================================
' ============================================================
' AplicarMejoraSector — Aplica inmediatamente la mejora elegida
' al objeto jugador y a Starter SIN reiniciar posición ni nivel
' ============================================================
Public Sub AplicarMejoraSector(idMejora As String)
	gestorMejoras.AplicarMejoraSector(idMejora)

	' Aplicar mejoras de inmediato al jugador (HP, bonus, etc.) en caliente
	Dim vidaMax As Int = 20 + Starter.vidaMaxBonus + Starter.permBonusHP
	If Starter.vidaFullPendiente Then
		jugador.vidaX = vidaMax
		Starter.vidaFullPendiente = False
	Else If Starter.vidaFullGrande Then
		jugador.vidaX = vidaMax
		Starter.vidaFullGrande = False
	Else
		jugador.vidaX = Min(jugador.vidaX, vidaMax)
	End If

	' Cerrar modal y limpiar inputs
	modalMejorasActivo = False
	modalTick = 0
	joyX = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto = False : presDisparo = False : presDash = False

	Log("Mejora aplicada por sector/jefe: " & idMejora & " | HP=" & jugador.vidaX & "/" & vidaMax & " | DanoMult=" & Starter.multDano)
End Sub


' ============================================================
' VerificarTouchModal — detecta cuál tarjeta tocó el jugador
' absX y absY son coordenadas ABSOLUTAS de pantalla
' ============================================================
Private Sub VerificarTouchModal(absX As Float, absY As Float)
	' Cooldown de seguridad: evita que toques involuntarios al terminar el nivel seleccionen mejoras
	If modalTick < 45 Then Return

	Dim idxTocado As Int = -1

	If absX >= render.GetMC1L And absX <= render.GetMC1R And _
	   absY >= render.GetMC1T And absY <= render.GetMC1B Then
		idxTocado = 0
	Else If absX >= render.GetMC2L And absX <= render.GetMC2R And _
	        absY >= render.GetMC2T And absY <= render.GetMC2B Then
		idxTocado = 1
	Else If absX >= render.GetMC3L And absX <= render.GetMC3R And _
	        absY >= render.GetMC3T And absY <= render.GetMC3B Then
		idxTocado = 2
	End If

	If idxTocado = -1 Then Return   ' toque fuera de las tarjetas

	focusCartaIndex = idxTocado
	SeleccionarCartaPorIndice(idxTocado)
End Sub
Private Sub InicializarSiguienteNivel
	CambiarEstado(ST_JUGANDO)
	' Recalcular geometría del nivel nuevo
	seccionesPorNivel = GetSeccionesPorNivel(Starter.nivelActual)
	xFinNivelRegular  = (seccionesPorNivel - 1) * anchoPantalla
	xTunelInicio      = xFinNivelRegular - 200dip
	enArenaBoss       = False

	' Resetear cámara y restricciones
	camX             = 0
	xLimiteIzquierdo = 0
	sectorMinX       = 0
	sectorMaxX       = xFinNivelRegular
	nivelCompleto    = False
	modalMejorasActivo = False
	modalTick        = 0
	boss.Initialize(0, SUELO_Y, BOSS_CRUSHER, anchoPantalla, 0)
	boss.activo      = False
	boss.vivo        = False
	bossActivo       = False
	derrotoBossEnEsteNivel = False
	timerVictoriaBoss = 0
	celebrandoVictoriaBoss = False
	tickRender       = 0
	regenTimer       = 0
	contadorAutoguardado = 0

	' Limpiar entradas de control
	joyX = 0 : joyDrawX = 0 : joyDrawY = 0
	presSalto = False : presDisparo = False : presDash = False

	' Resetear posición y física del jugador SIN tocar la vida
	ConfigurarEsclusas(anchoPantalla, SUELO_Y)
	jugador.ReiniciarPosicion(SUELO_Y, mundoAncho)
	jugador.IniciarAparicion
	render.ReiniciarAparicion
	seccionPrevia      = 0
	timerSeccionLimpia = 0
	jugador.LimpiarProyectiles
	gestorEnemigos.LimpiarProyectiles
	If Starter.nivelActual = 1 Then
		ConfigurarTopologiaNivel1(anchoPantalla, SUELO_Y)
		jugador.SetPlataformas(plataformasNivel1)
		jugador.SetFosasSuelo(pozasLavaNivel1)
	Else
		jugador.LimpiarPlataformas
		jugador.LimpiarFosasSuelo
	End If

	' Reiniciar enemigos y secciones para el nivel nuevo
	gestorEnemigos.Initialize
	gestorEnemigos.SetNivel(Starter.nivelActual, seccionesPorNivel)
	gestorEnemigos.SetEsperaAparicion(True)
	enemigosActivados = False
	SetControlesVisibles(False)

	' Aplicar mejoras (FULL TANK, vida extra, etc.) al jugador
	AplicarMejorasAlJugador

	' Resetear renderizador (partículas, estado de muerte)
	render.ReiniciarEstadoMuerte

	' Guardar progreso al inicio del nuevo nivel
	Starter.MiDB.GuardarProgreso(Starter.usuarioActual, Starter.nivelActual, puntuacion, jugador.vidaX)

	' Visibilidad de controles táctiles y spawner de enemigos se activarán al concluir la aparición
	SetControlesVisibles(False)

	' Reiniciar diálogos para el nuevo nivel
	If colaDialogos.IsInitialized = False Then colaDialogos.Initialize Else colaDialogos.Clear
	If dialogoSeccionesVistas.IsInitialized = False Then dialogoSeccionesVistas.Initialize Else dialogoSeccionesVistas.Clear
	dialogoActivo = False
	dialogoJefeSpawneado = False
	VerificarDialogosPorSeccion(0)

	Log("Nivel " & Starter.nivelActual & " iniciado — " & seccionesPorNivel & " secciones")
End Sub

' ============================================================
' SetControlesVisibles — Oculta/muestra paneles de control
' para evitar que se superpongan en el modal o Game Over
' ============================================================
Private Sub SetControlesVisibles(visible As Boolean)
	If PanelJoystick.IsInitialized Then PanelJoystick.Visible = visible
	If BotonSalto.IsInitialized Then BotonSalto.Visible = visible
	If PanelDisparo.IsInitialized Then PanelDisparo.Visible = visible
	If PanelDash.IsInitialized Then PanelDash.Visible = visible
	If PanelGiga.IsInitialized Then PanelGiga.Visible = visible
End Sub

' ============================================================
' SISTEMA DE TRANSMISIÓN DE DIÁLOGOS TIPO MEGA MAN X
' ============================================================
Public Sub IniciarDialogo(emisor As String, texto As String, colorEmisor As Int)
	' Diálogos desactivados temporalmente a petición del usuario para optimizar el gameplay
	Return
End Sub

Public Sub EncolarDialogo(emisor As String, texto As String, colorEmisor As Int)
	If colaDialogos.IsInitialized = False Then colaDialogos.Initialize
	Dim m As Map : m.Initialize
	m.Put("emisor", emisor)
	m.Put("texto", texto)
	m.Put("color", colorEmisor)
	colaDialogos.Add(m)
End Sub

Private Sub ActualizarDialogo
	dialogoCharTick = dialogoCharTick + 1
	' Avanza 1 carácter por frame para efecto máquina de escribir
	If dialogoCharIndex < dialogoTextoCompleto.Length Then
		dialogoCharIndex = Min(dialogoTextoCompleto.Length, dialogoCharIndex + 1)
		dialogoTextoActual = dialogoTextoCompleto.SubString2(0, dialogoCharIndex)
		dialogoTerminado = (dialogoCharIndex >= dialogoTextoCompleto.Length)
	Else
		dialogoTerminado = True
	End If
End Sub

Public Sub AvanzarDialogo
	If dialogoTerminado = False Then
		' Si aún está escribiendo, revelar todo el texto inmediatamente
		dialogoCharIndex = dialogoTextoCompleto.Length
		dialogoTextoActual = dialogoTextoCompleto
		dialogoTerminado = True
	Else
		' Si ya terminó este diálogo, avanzar al siguiente en la cola
		If colaDialogos.IsInitialized And colaDialogos.Size > 0 Then
			Dim sig As Map = colaDialogos.Get(0)
			colaDialogos.RemoveAt(0)
			dialogoEmisor = sig.Get("emisor")
			dialogoTextoCompleto = sig.Get("texto")
			dialogoColor = sig.Get("color")
			dialogoCharIndex = 0
			dialogoCharTick = 0
			dialogoTextoActual = ""
			dialogoTerminado = False
		Else
			' Fin de la secuencia de diálogo
			dialogoEmisor = ""
			dialogoTextoCompleto = ""
			dialogoTextoActual = ""
			CambiarEstado(ST_JUGANDO)
		End If
	End If
End Sub

Private Sub VerificarDialogosPorSeccion(seccion As Int)
	' Diálogos desactivados temporalmente a petición del usuario para acoplarlos posteriormente al gameplay
	Return
End Sub

' ─────────────────────────────────────────────────────────────
'  ESCLUSA DE PUERTAS DOBLES (DOUBLE SHUTTER DOORS - MEGA MAN X)
' ─────────────────────────────────────────────────────────────
Public Sub ConfigurarEsclusas(anchoP As Float, sueloY As Float)
	If Starter.modoTutorialCuphead Then Return
	Dim anchoPasillo As Float = 340dip
	Dim anchoBatiente As Float = 24dip
	Dim altoBatiente As Float = 90dip

	' Esclusa 1: Desactivada (el nivel cuenta con scroll continuo sin subniveles)
	esclusa1.id = 1
	esclusa1.completada = True
	esclusa1.bloqueadaFisica = False

	' • TOPOLOGÍA PROPORCIONAL: 4 SECTORES DE RECORRIDO + TÚNEL + ESCLUSA + ARENA DE JEFE •
	xFinNivelRegular = (seccionesPorNivel - 1) * anchoP
	xTunelInicio     = xFinNivelRegular - 220dip
	esclusa2.id      = 2
	esclusa2.xPuertaA = xFinNivelRegular
	esclusa2.xPuertaB = xFinNivelRegular + anchoPasillo
	esclusa2.xCentro  = xFinNivelRegular + (anchoPasillo / 2)
	esclusa2.ancho   = anchoBatiente
	esclusa2.alto    = altoBatiente
	xInicioArena     = esclusa2.xPuertaB
	xFinArena        = xInicioArena + anchoP
	mundoAncho       = xFinArena
	esclusa2.estado = ESTADO_CERRADA
	esclusa2.estadoA = ESTADO_CERRADA
	esclusa2.estadoB = ESTADO_CERRADA
	esclusa2.progresoA = 0.0
	esclusa2.progresoB = 0.0
	esclusa2.bloqueadaFisica = False
	esclusa2.xParedFisica = 0
	esclusa2.completada = False
	enArenaBoss = False

	esclusaActivaId = -1
	xCentroEsclusa = esclusa2.xCentro

	' Clamping inicial: la cámara y avance no superan Puerta A durante exploración
	sectorMinX = 0
	sectorMaxX = esclusa2.xPuertaA

	' Sincronizar límites de mundo con el jugador si ya está inicializado
	If jugador.IsInitialized Then
		jugador.SetMundoW(mundoAncho)
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  TOPOLOGÍA Y POZAS DE LAVA — NIVEL 1 (FUNDICIÓN VOLCÁNICA)
' ─────────────────────────────────────────────────────────────
Private Sub ConfigurarTopologiaNivel1(anchoP As Float, sueloY As Float)
	If pozasLavaNivel1.IsInitialized = False Then pozasLavaNivel1.Initialize Else pozasLavaNivel1.Clear
	If plataformasNivel1.IsInitialized = False Then plataformasNivel1.Initialize Else plataformasNivel1.Clear

	' ── 3 FOSAS DE LAVA PROPORCIONALES AL RECORRIDO (4 SECTORES COMPLETOS) ──
	' Fosa 1: Sector 1 (Puente de magma inicial) - Ancho 340dip
	Dim f1_x1 As Float = anchoP + (anchoP * 0.28)
	Dim f1_x2 As Float = f1_x1 + 340dip
	Dim p1 As Map : p1.Initialize
	p1.Put("x1", f1_x1)
	p1.Put("x2", f1_x2)
	p1.Put("w", 340dip)
	pozasLavaNivel1.Add(p1)

	' Fosa 2: Sector 2 (Zona de fundición de alto calor) - Ancho 380dip
	Dim f2_x1 As Float = (2 * anchoP) + (anchoP * 0.22)
	Dim f2_x2 As Float = f2_x1 + 380dip
	Dim p2 As Map : p2.Initialize
	p2.Put("x1", f2_x1)
	p2.Put("x2", f2_x2)
	p2.Put("w", 380dip)
	pozasLavaNivel1.Add(p2)

	' Fosa 3: Sector 3 (Crisol previo al túnel techado) - Ancho 340dip
	Dim f3_x1 As Float = (3 * anchoP) + (anchoP * 0.25)
	Dim f3_x2 As Float = f3_x1 + 340dip
	Dim p3 As Map : p3.Initialize
	p3.Put("x1", f3_x1)
	p3.Put("x2", f3_x2)
	p3.Put("w", 340dip)
	pozasLavaNivel1.Add(p3)

	' ── PLATAFORMAS METÁLICAS SUSPENDIDAS (ONE-WAY) SOBRE LAS FOSAS ──
	' Plat 1 (Fosa 1 Baja): X1 + 60dip, Y = sueloY - 60dip, W = 105dip
	Dim plat1 As Map : plat1.Initialize
	plat1.Put("x", f1_x1 + 60dip)
	plat1.Put("y", sueloY - 60dip)
	plat1.Put("w", 105dip)
	plat1.Put("h", 18dip)
	plat1.Put("tipo", "PLAT_METAL")
	plataformasNivel1.Add(plat1)

	' Plat 2 (Fosa 1 Alta): X1 + 190dip, Y = sueloY - 105dip, W = 100dip
	Dim plat2 As Map : plat2.Initialize
	plat2.Put("x", f1_x1 + 190dip)
	plat2.Put("y", sueloY - 105dip)
	plat2.Put("w", 100dip)
	plat2.Put("h", 18dip)
	plat2.Put("tipo", "PLAT_METAL")
	plataformasNivel1.Add(plat2)

	' Plat 3 (Fosa 2 Baja): X1 + 55dip, Y = sueloY - 55dip, W = 100dip
	Dim plat3 As Map : plat3.Initialize
	plat3.Put("x", f2_x1 + 55dip)
	plat3.Put("y", sueloY - 55dip)
	plat3.Put("w", 100dip)
	plat3.Put("h", 18dip)
	plat3.Put("tipo", "PLAT_METAL")
	plataformasNivel1.Add(plat3)

	' Plat 4 (Fosa 2 Alta): X1 + 195dip, Y = sueloY - 105dip, W = 110dip
	Dim plat4 As Map : plat4.Initialize
	plat4.Put("x", f2_x1 + 195dip)
	plat4.Put("y", sueloY - 105dip)
	plat4.Put("w", 110dip)
	plat4.Put("h", 18dip)
	plat4.Put("tipo", "PLAT_METAL")
	plataformasNivel1.Add(plat4)

	' Plat 5 (Fosa 3): X1 + 115dip, Y = sueloY - 75dip, W = 120dip
	Dim plat5 As Map : plat5.Initialize
	plat5.Put("x", f3_x1 + 115dip)
	plat5.Put("y", sueloY - 75dip)
	plat5.Put("w", 120dip)
	plat5.Put("h", 18dip)
	plat5.Put("tipo", "PLAT_METAL")
	plataformasNivel1.Add(plat5)
End Sub

' ─────────────────────────────────────────────────────────────
'  VERIFICAR COLISIÓN CON POZAS DE LAVA (DAÑO TÉRMICO Y REBOTE)
' ─────────────────────────────────────────────────────────────
Private Sub VerificarColisionLava(j As ClaseJugador, sueloY As Float)
	If pozasLavaNivel1.IsInitialized = False Or pozasLavaNivel1.Size = 0 Then Return
	If j.GetMuerto Then Return
	If (j.pY + j.PH) < (sueloY - 4dip) Then Return

	Dim centroX As Float = j.pX + j.PW * 0.5
	Dim kLava As Int
	For kLava = 0 To pozasLavaNivel1.Size - 1
		Dim pz As Map = pozasLavaNivel1.Get(kLava)
		Dim pzX1 As Float = pz.Get("x1")
		Dim pzX2 As Float = pz.Get("x2")
		If centroX >= pzX1 And centroX <= pzX2 Then
			' Daño térmico continuo (4 HP)
			j.AplicarDano(4)
			' Impulso vertical de rebote (-15.0) para permitir escapar
			j.AplicarImpulsoVertical(-15.0)
			' Salpicaduras de fuego, vibración y sacudida de pantalla
			render.CrearImpacto(centroX, sueloY, Colors.RGB(255, 120, 20))
			render.AplicarShake(3.5dip, 6)
			Starter.Vibrar(35)
			Exit
		End If
	Next
End Sub

' Retorna el ID de la puerta (1 o 2) que el jugador está tocando, o -1 si no hay contacto
Public Sub HayContactoPuerta(jugadorX As Float, jugadorY As Float) As Int
	If Starter.modoTutorialCuphead Then Return -1
	If gestorEnemigos.HayEnemigos Then Return -1

	Dim jPW As Float = jugador.PW
	Dim jPH As Float = jugador.PH

	' Sensor Esclusa Pre-Boss (Puerta A) — Única del nivel
	If esclusa2.completada = False And esclusa2.bloqueadaFisica = False Then
		Dim s2L As Float = esclusa2.xPuertaA - 20dip
		Dim s2R As Float = esclusa2.xPuertaA + 10dip
		Dim s2T As Float = SUELO_Y - 90dip
		Dim s2B As Float = SUELO_Y

		If (jugadorX + jPW >= s2L) And (jugadorX <= s2R) And (jugadorY + jPH >= s2T) And (jugadorY <= s2B) Then
			esclusaActivaId = 2
			xCentroEsclusa = esclusa2.xCentro
			Log("Sensor Esclusa 2: Contacto con Puerta A en X = " & jugadorX)
			Return 2
		End If
	End If

	Return -1
End Sub

' Cambia el estado de la esclusa y suspende/reanuda los enemigos según corresponda
Public Sub SetEstadoPuerta(idPuerta As Int, nuevoEstado As Int)
	Dim enTransicion As Boolean = False

	If idPuerta = 1 Then
		esclusa1.estado = nuevoEstado
		If nuevoEstado = ESTADO_ABIERTA Then
			esclusa1.progresoA = 1.0
			esclusa1.progresoB = 1.0
		Else If nuevoEstado = ESTADO_CERRADA Then
			esclusa1.progresoA = 0.0
			esclusa1.progresoB = 0.0
		End If
		enTransicion = (nuevoEstado = ESTADO_ABRIENDO Or nuevoEstado = ESTADO_CERRANDO)
	Else If idPuerta = 2 Then
		esclusa2.estado = nuevoEstado
		If nuevoEstado = ESTADO_ABIERTA Then
			esclusa2.progresoA = 1.0
			esclusa2.progresoB = 1.0
		Else If nuevoEstado = ESTADO_CERRADA Then
			esclusa2.progresoA = 0.0
			esclusa2.progresoB = 0.0
		End If
		enTransicion = (nuevoEstado = ESTADO_ABRIENDO Or nuevoEstado = ESTADO_CERRANDO)
	End If

	' Suspender o reanudar IA y proyectiles de enemigos durante la transición
	gestorEnemigos.SetPausaTransicion(enTransicion)
	Log("SetEstadoPuerta " & idPuerta & " -> " & nuevoEstado & " (PausaEnemigos=" & enTransicion & ")")
End Sub

' Barrera física Box2D sólida: una vez cerrada la puerta, bloquea permanentemente el retroceso al sector anterior
Public Sub BloquearRetrocesoFisico(xPared As Float)
	xLimiteIzquierdo = Max(xLimiteIzquierdo, xPared)
	If jugador.pX < xLimiteIzquierdo Then
		jugador.pX = xLimiteIzquierdo
	End If

	Dim limDerActivo As Float = mundoAncho
	If Abs(xPared - esclusa2.xPuertaB) < 10dip Or enArenaBoss Then
		' Al sellarse Puerta B: barrera física izquierda en esclusa2.xPuertaB y derecha en esclusa2.xPuertaB + anchoPantalla
		xLimiteIzquierdo = esclusa2.xPuertaB + 12dip
		limDerActivo = esclusa2.xPuertaB + anchoPantalla - 12dip
		If jugador.IsInitialized Then
			jugador.SetMundoW(esclusa2.xPuertaB + anchoPantalla)
		End If
	Else If gestorEnemigos.HayEnemigos Then
		limDerActivo = camX + anchoPantalla - 10dip
	Else If esclusa2.completada = False And estadoActual <> ST_TRANSICION_PUERTA Then
		limDerActivo = esclusa2.xPuertaA
	End If
	jugador.SetLimitesPared(xLimiteIzquierdo, limDerActivo)

	If esclusaActivaId = 1 Or Abs(xPared - esclusa1.xPuertaA) < 50dip Or Abs(xPared - esclusa1.xPuertaB) < 50dip Then
		esclusa1.bloqueadaFisica = True
		esclusa1.xParedFisica = xPared
		esclusa1.completada = True
	Else If esclusaActivaId = 2 Or Abs(xPared - esclusa2.xPuertaA) < 50dip Or Abs(xPared - esclusa2.xPuertaB) < 50dip Then
		esclusa2.bloqueadaFisica = True
		esclusa2.xParedFisica = xPared
		esclusa2.completada = True
	End If
	Log("Barrera física Box2D sólida indestructible activada en X = " & xPared)
End Sub

Public Sub GetXCentroEsclusa(idPuerta As Int) As Float
	If idPuerta = 1 Then Return esclusa1.xCentro
	If idPuerta = 2 Then Return esclusa2.xCentro
	Return xCentroEsclusa
End Sub

Public Sub AbrirPuertaA(idPuerta As Int)
	If idPuerta = 1 Then
		esclusa1.estadoA = ESTADO_ABRIENDO
	Else If idPuerta = 2 Then
		esclusa2.estadoA = ESTADO_ABRIENDO
	End If
	gestorEnemigos.SetPausaTransicion(True)
End Sub

Public Sub CerrarPuertaA(idPuerta As Int)
	If idPuerta = 1 Then
		esclusa1.estadoA = ESTADO_CERRANDO
	Else If idPuerta = 2 Then
		esclusa2.estadoA = ESTADO_CERRANDO
	End If
End Sub

Public Sub AbrirPuertaB(idPuerta As Int)
	If idPuerta = 1 Then
		esclusa1.estadoB = ESTADO_ABRIENDO
	Else If idPuerta = 2 Then
		esclusa2.estadoB = ESTADO_ABRIENDO
	End If
	gestorEnemigos.SetPausaTransicion(True)
End Sub

Public Sub CerrarPuertaB(idPuerta As Int)
	If idPuerta = 1 Then
		esclusa1.estadoB = ESTADO_CERRANDO
	Else If idPuerta = 2 Then
		esclusa2.estadoB = ESTADO_CERRANDO
	End If
End Sub

' ============================================================
' CONTRATO PÚBLICO: AUDIO Y GAME FEEL DE LA ESCLUSA
' ============================================================
Public Sub PlaySfxPuertaAbrir
	GestorAudio.PlaySfxPuertaAbrir
End Sub

Public Sub PlaySfxPuertaCerrar
	GestorAudio.PlaySfxPuertaCerrar
End Sub

Public Sub AplicarImpactoPuertaShake
	' Micro Screen Shake sutil de 2 a 3 frames al sellarse la compuerta de golpe
	render.AplicarShake(2.5dip, 3)
	Starter.Vibrar(20)
End Sub

Public Sub GetSubFasePuerta As Int
	Return subFasePuerta
End Sub

Public Sub GetEsclusaActivaId As Int
	Return esclusaActivaId
End Sub

Public Sub GetPuertaAApertura(idPuerta As Int) As Float
	If idPuerta = 1 Then Return esclusa1.progresoA
	If idPuerta = 2 Then Return esclusa2.progresoA
	Return 0.0
End Sub

Public Sub GetPuertaBApertura(idPuerta As Int) As Float
	If idPuerta = 1 Then Return esclusa1.progresoB
	If idPuerta = 2 Then Return esclusa2.progresoB
	Return 0.0
End Sub

Private Sub ActualizarEsclusas
	If Starter.modoTutorialCuphead Then Return

	' Animación individual para batientes de Esclusa 1
	If esclusa1.estadoA = ESTADO_ABRIENDO Then
		esclusa1.progresoA = Min(1.0, esclusa1.progresoA + 0.05)
		If esclusa1.progresoA >= 1.0 Then
			esclusa1.progresoA = 1.0
			esclusa1.estadoA = ESTADO_ABIERTA
		End If
	Else If esclusa1.estadoA = ESTADO_CERRANDO Then
		esclusa1.progresoA = Max(0.0, esclusa1.progresoA - 0.05)
		If esclusa1.progresoA <= 0.0 Then
			esclusa1.progresoA = 0.0
			esclusa1.estadoA = ESTADO_CERRADA
		End If
	End If

	If esclusa1.estadoB = ESTADO_ABRIENDO Then
		esclusa1.progresoB = Min(1.0, esclusa1.progresoB + 0.05)
		If esclusa1.progresoB >= 1.0 Then
			esclusa1.progresoB = 1.0
			esclusa1.estadoB = ESTADO_ABIERTA
		End If
	Else If esclusa1.estadoB = ESTADO_CERRANDO Then
		esclusa1.progresoB = Max(0.0, esclusa1.progresoB - 0.05)
		If esclusa1.progresoB <= 0.0 Then
			esclusa1.progresoB = 0.0
			esclusa1.estadoB = ESTADO_CERRADA
			PlaySfxPuertaCerrar
			AplicarImpactoPuertaShake
		End If
	End If

	' Animación individual para batientes de Esclusa 2
	If esclusa2.estadoA = ESTADO_ABRIENDO Then
		esclusa2.progresoA = Min(1.0, esclusa2.progresoA + 0.05)
		If esclusa2.progresoA >= 1.0 Then
			esclusa2.progresoA = 1.0
			esclusa2.estadoA = ESTADO_ABIERTA
		End If
	Else If esclusa2.estadoA = ESTADO_CERRANDO Then
		esclusa2.progresoA = Max(0.0, esclusa2.progresoA - 0.05)
		If esclusa2.progresoA <= 0.0 Then
			esclusa2.progresoA = 0.0
			esclusa2.estadoA = ESTADO_CERRADA
		End If
	End If

	If esclusa2.estadoB = ESTADO_ABRIENDO Then
		esclusa2.progresoB = Min(1.0, esclusa2.progresoB + 0.05)
		If esclusa2.progresoB >= 1.0 Then
			esclusa2.progresoB = 1.0
			esclusa2.estadoB = ESTADO_ABIERTA
		End If
	Else If esclusa2.estadoB = ESTADO_CERRANDO Then
		esclusa2.progresoB = Max(0.0, esclusa2.progresoB - 0.05)
		If esclusa2.progresoB <= 0.0 Then
			esclusa2.progresoB = 0.0
			esclusa2.estadoB = ESTADO_CERRADA
			PlaySfxPuertaCerrar
			AplicarImpactoPuertaShake
		End If
	End If

	' ── FÍSICA Y COLISIÓN DE LOS BATIENTES (Box2D / Barreras Estáticas) ──
	' Bloqueo estático desactivado para permitir el scroll y avance continuo libre por el mapa.
End Sub
