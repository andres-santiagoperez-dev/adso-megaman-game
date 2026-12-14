B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	' Estado de muerte estilo Mega Man original
	Public muerto      As Boolean = False
	Public timerMuerte As Int     = 0

	' Variables para Double Dash
	Private segundoDashDisponible As Boolean = False
	Private ventanaSegundoDash    As Int     = 0
	Private VENTANA_DASH          As Int     = 22

	' ── POSICIÓN Y TAMAÑO (Public para que Render y Enemigos los lean) ──
	Public pX  As Float
	Public pY  As Float
	Public SUELO_REFERENCIA As Float = 0   ' para que Render sepa si está en el aire
	Private pXAnterior      As Float = 0   ' para detectar si se está moviendo

	Public PW  As Int = 160   ' Ancho del sprite de X
	Public PH  As Int = 250   ' Alto  del sprite de X

	' ── VIDA E INVULNERABILIDAD ──
	Public vidaX         As Int = 20
	Public cooldownDanoX As Int = 0

	' ── DIRECCIÓN ──
	Public miraderecha As Boolean = True

	Private isVictoria                 As Boolean = False
	Private isAparicion                As Boolean = False
	Private timerAparicion             As Int = 0
	Private Const DELAY_APARICION      As Int = 30
	Private Const DURACION_ANIM_APARICION As Int = 120
	Private Const DURACION_APARICION_TOTAL As Int = 150

	' ── LISTA DE PROYECTILES PROPIOS ──
	Public proyectiles As List

	' ── FÍSICA (privadas) ──
	Private velY         As Float = 0
	Private onGround     As Boolean = False
	Private GRAVEDAD     As Float = 0.95
	Private FUERZA_SALTO As Float = -21.5
	Private SUELO_Y      As Float
	Private mundoW       As Float

	' ── SALTO (privadas) ──
	Private saltoYaAplicado As Boolean = False

	' ── DASH (privadas) ──
	Private isDashing       As Boolean = False
	Private dashTimer       As Int = 0
	Private DASH_DURATION   As Int = 18
	Private DASH_SPEED_MULT As Float = 2.9
	Private dashYaProcesado As Boolean = False

	' ── DASH JUMP (impulso horizontal de salto estilo Mega Man X original) ──
	Private isDashJumping   As Boolean = False
	Private dashJumpDir     As Int     = 1
	Private dashJumpSpeed   As Float   = 0

	' ── DISPARO Y CARGA (privadas) ──
	Private tiempoCarga As Int = 0
	Private cargando    As Boolean = False
	Private cooldown    As Int = 0
	Private VEL_PROY    As Float = 15
	' ── RÁFAGA CONTINUA (BURST FIRE) ──
	Private burstTimer      As Int = 0
	Private burstRestante   As Int = 0
	Private burstNivelCarga As Int = 0

	' ── ESCALADA / WALL SLIDE & WALL JUMP ──
	Public isWallSliding      As Boolean = False
	Public wallSide           As Int = 0      ' -1 = pared izquierda, +1 = pared derecha
	Private wallKickImpulso   As Float = 0    ' inercia horizontal al patear pared
	Private WALL_SLIDE_SPEED  As Float = 3.2  ' velocidad suave de caída al deslizarse por la pared
	Private WALL_JUMP_FORCE_Y As Float = -21.0
	Private WALL_JUMP_FORCE_X As Float = 9.0
	Private xLimiteIzqPared   As Float = 0
	Private xLimiteDerPared   As Float = 0

	' ── GIGA ATTACK DEFINITIVO ──
	Private isGigaAttacking As Boolean = False
	Private gigaAttackTimer As Int     = 0
	Public plataformasTutorial As List
	Public fosasSuelo As List
	Private ultimoJoyX As Float = 0
End Sub
' ─────────────────────────────────────────────────────────────
'  INICIALIZACIÓN  (llamar una sola vez desde Main)
' ─────────────────────────────────────────────────────────────
Public Sub Initialize(sueloY As Float, anchoMundo As Float)
	SUELO_Y = sueloY
	SUELO_REFERENCIA = sueloY
	mundoW  = anchoMundo
	SUELO_REFERENCIA = sueloY
	proyectiles.Initialize
	plataformasTutorial.Initialize
	fosasSuelo.Initialize
	Reiniciar   ' Posición y vida iniciales
End Sub

' ─────────────────────────────────────────────────────────────
'  MOVIMIENTO HORIZONTAL + DASH
'  Llamar cada tick ANTES de AplicarFisica
' ─────────────────────────────────────────────────────────────
' ============================================================
' Mover — aplica:
'   SPEED BOOST   → velocidad de movimiento aumentada
'   HYPER DASH    → dash más rápido y largo
'   PHANTOM DASH  → invulnerable durante el dash
'   DOUBLE DASH   → puede hacer un segundo dash al terminar el primero
' ============================================================
' ============================================================
' Mover — gestiona el movimiento horizontal del jugador
'
' Corrección clave: se usa velocidadFrame (variable LOCAL)
' calculada fresh cada tick. Así, cuando joyX=0 (joystick
' quieto o tocando solo el botón de disparo), la velocidad
' es exactamente 0 y Megaman no se mueve.
'
' Mejoras integradas:
'   SPEED BOOST   → velBase escalada por Starter.velMovBonus
'   HYPER DASH    → velocidadFrame amplificada en el dash
'   PHANTOM DASH  → cooldownDanoX durante el dash
'   DOUBLE DASH   → segunda oportunidad de dash tras el primero
' ============================================================
Public Sub Mover(joyX As Float, presDash As Boolean)
	If muerto Then
		timerMuerte = timerMuerte + 1
		Return
	End If
	If isVictoria Then Return
	If isAparicion Then Return
	ultimoJoyX = joyX
	pXAnterior = pX

	' SPEED BOOST: multiplica la velocidad base
	' Starter.velMovBonus empieza en 0.0 y sube con cada mejora
	Dim velBase As Float = CalcularVelBase

	' ── INICIAR DASH ──────────────────────────────────────────
	' Solo se puede iniciar en el suelo (no hay dash en el aire estilo MMX original).
	' Se activa con PRESS (Action=0), no con HOLD.
	If presDash And dashYaProcesado = False Then
		dashYaProcesado = True
		If isDashing = False And onGround Then
			isDashing       = True
			dashTimer       = 0

			' Consumir el segundo dash si es que estaba disponible
			If segundoDashDisponible Then
				segundoDashDisponible = False
			End If

			' PHANTOM DASH: invulnerabilidad durante todo el dash
			If Starter.invulnDash Then
				cooldownDanoX = DASH_DURATION + 8
			End If
		End If

	Else If presDash = False Then
		' Al soltar el botón, habilitar el siguiente press
		dashYaProcesado = False
	End If

	' ── VELOCIDAD DE ESTE FRAME (variable LOCAL — no persiste) ──
	' Esta es la corrección del bug: velocidadFrame se calcula
	' desde cero cada frame. No queda ningún residuo de frames
	' anteriores. Disparar no toca esta variable.
	Dim velocidadFrame As Float = 0

	If isDashing Then
		' Durante el dash: mover en la dirección que miraba al iniciarlo
		dashTimer = dashTimer + 1
		Dim dashMult As Float = DASH_SPEED_MULT + Starter.dashBonus + Starter.permBonusDash
		velocidadFrame = IIf(miraderecha, velBase * dashMult, -velBase * dashMult)

		' Terminar el dash al agotar su duración
		If dashTimer >= DASH_DURATION Then
			isDashing = False

			' DOUBLE DASH: abrir ventana para un segundo dash inmediato
			If Starter.doubleDash Then
				segundoDashDisponible = True
				ventanaSegundoDash    = VENTANA_DASH
			End If
		End If

	Else If isDashJumping And onGround = False Then
		' DASH JUMP estilo Mega Man X original:
		' Conserva el enorme impulso horizontal del dash por todo el aire
		If (dashJumpDir > 0 And joyX < -0.3) Or (dashJumpDir < 0 And joyX > 0.3) Then
			' Amortiguación aérea controlada si el jugador empuja intencionalmente en sentido contrario
			velocidadFrame = dashJumpDir * (dashJumpSpeed * 0.45)
		Else
			velocidadFrame = dashJumpDir * dashJumpSpeed
		End If

	Else If Abs(wallKickImpulso) > 0.4 Then
		' Momentum residual horizontal tras un Wall Kick
		velocidadFrame  = wallKickImpulso
		wallKickImpulso = wallKickImpulso * 0.84

		' Si el jugador presiona hacia la pared para volver a engancharse y escalar:
		If (wallKickImpulso < 0 And joyX > 0.15) Then
			wallKickImpulso = 0
			velocidadFrame  = joyX * velBase
			miraderecha     = True
		Else If (wallKickImpulso > 0 And joyX < -0.15) Then
			wallKickImpulso = 0
			velocidadFrame  = joyX * velBase
			miraderecha     = False
		End If

	Else
		wallKickImpulso = 0
		' Movimiento normal — DIRECTO del joystick sin estado residual
		velocidadFrame = joyX * velBase
	End If

	' ── CERRAR VENTANA DEL SEGUNDO DASH ───────────────────────
	If segundoDashDisponible Then
		ventanaSegundoDash = ventanaSegundoDash - 1
		If ventanaSegundoDash <= 0 Then
			segundoDashDisponible = False
		End If
	End If

	' ── DIRECCIÓN EN QUE MIRA MEGAMAN ────────────────────────
	' Cambia con joystick siempre que no esté deslizándose en la pared
	If isWallSliding = False And Abs(wallKickImpulso) <= 0.4 Then
		If joyX >  0.1 Then miraderecha = True
		If joyX < -0.1 Then miraderecha = False
	End If

	' ── APLICAR MOVIMIENTO ────────────────────────────────────
	Dim nuevoX As Float = pX + velocidadFrame

	' Colisión horizontal con plataformas didácticas (Cubo y Cilindro no atravesables)
	If plataformasTutorial.IsInitialized And plataformasTutorial.Size > 0 Then
		Dim footY As Float = pY + PH
		Dim iPlatH As Int
		For iPlatH = 0 To plataformasTutorial.Size - 1
			Dim platH As Map = plataformasTutorial.Get(iPlatH)
			Dim plXH As Float = platH.Get("x")
			Dim plYH As Float = platH.Get("y")
			Dim plWH As Float = platH.Get("w")
			Dim plHH As Float = platH.Get("h")

			If footY > plYH + 10dip And pY < plYH + plHH - 4dip Then
				' Chocar desde la izquierda
				If velocidadFrame > 0 And pX + PW <= plXH + 16dip And nuevoX + PW >= plXH Then
					nuevoX = plXH - PW
					isDashing = False
					isDashJumping = False
					dashJumpSpeed = 0
				' Chocar desde la derecha
				Else If velocidadFrame < 0 And pX >= plXH + plWH - 16dip And nuevoX <= plXH + plWH Then
					nuevoX = plXH + plWH
					isDashing = False
					isDashJumping = False
					dashJumpSpeed = 0
				End If
			End If
		Next
	End If

	pX = nuevoX

	' Límites activos de pared (barreras físicas indestructibles)
	If xLimiteIzqPared > 0 And pX < xLimiteIzqPared Then
		pX = xLimiteIzqPared
		isDashing = False
		isDashJumping = False
		dashJumpSpeed = 0
	Else If pX < 0 Then
		pX = 0
		isDashing = False
		isDashJumping = False
		dashJumpSpeed = 0
	End If

	If xLimiteDerPared > 0 And pX + PW > xLimiteDerPared Then
		pX = xLimiteDerPared - PW
		isDashing = False
		isDashJumping = False
		dashJumpSpeed = 0
	Else If pX + PW > mundoW Then
		pX = mundoW - PW
		isDashing = False
		isDashJumping = False
		dashJumpSpeed = 0
	End If

	' Reducir cooldown de invulnerabilidad frame a frame
	If cooldownDanoX > 0 Then cooldownDanoX = cooldownDanoX - 1

	' GIGA ATTACK: actualización de temporizador
	If isGigaAttacking Then
		gigaAttackTimer = gigaAttackTimer - 1
		If gigaAttackTimer <= 0 Then isGigaAttacking = False
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  FÍSICA VERTICAL (gravedad + salto + wall slide en límites)
'  Llamar cada tick DESPUÉS de Mover
' ─────────────────────────────────────────────────────────────
Public Sub AplicarFisica(presSalto As Boolean)
	If isAparicion Then
		timerAparicion = timerAparicion - 1
		If timerAparicion <= 0 Then
			isAparicion = False
		End If
		velY = 0
		onGround = True
		cooldownDanoX = Max(cooldownDanoX, 10)
		Return
	End If

	If isVictoria Then
		velY = 0
		onGround = True
		Return
	End If

	If isVictoria Then

		velY = 0

		onGround = True

		Return

	End If

	' ── 1. DETECCIÓN DE CONTACTO CON PARED (Wall Cling / Slide) ──
	Dim tocaParedIzq As Boolean = False
	Dim tocaParedDer As Boolean = False

	' Limitar enganche a la pared para que no ocurra si el jugador esta en el techo de pantalla
	If onGround = False And pY > 14dip And pY + PH < SUELO_Y - 8dip Then
		' Pared izquierda (borde activo de cámara o pared)
		If pX <= xLimiteIzqPared + 8dip And (miraderecha = False Or ultimoJoyX < -0.05 Or (isWallSliding And wallSide = -1 And ultimoJoyX <= 0.2)) Then
			tocaParedIzq = True
		End If

		' Pared derecha (borde activo de avance o pared)
		If pX + PW >= xLimiteDerPared - 8dip And (miraderecha = True Or ultimoJoyX > 0.05 Or (isWallSliding And wallSide = 1 And ultimoJoyX >= -0.2)) Then
			tocaParedDer = True
		End If

		' Detección de muros de plataformas didácticas (Cilindro Wall Kick)
		If plataformasTutorial.IsInitialized And plataformasTutorial.Size > 0 Then
			Dim footYC As Float = pY + PH
			Dim iPlatW As Int
			For iPlatW = 0 To plataformasTutorial.Size - 1
				Dim pMap As Map = plataformasTutorial.Get(iPlatW)
				Dim tPlat As String = pMap.Get("tipo")
				If tPlat = "CILINDRO" Or pMap.ContainsKey("escalable") Then
					Dim cX As Float = pMap.Get("x")
					Dim cY As Float = pMap.Get("y")
					Dim cW As Float = pMap.Get("w")
					Dim cH As Float = pMap.Get("h")
					If footYC > cY + 12dip And pY < cY + cH Then
						' Cara izquierda del cilindro (Mega Man apoyado contra ella, pared a la derecha)
						Dim enRangoDer As Boolean = (pX + PW >= cX - 10dip And pX + PW <= cX + 16dip)
						If enRangoDer Then
							If isWallSliding And wallSide = 1 Then
								If ultimoJoyX >= -0.25 Then tocaParedDer = True
							Else
								If miraderecha Or ultimoJoyX > 0.05 Then tocaParedDer = True
							End If
						End If

						' Cara derecha del cilindro (Mega Man apoyado contra ella, pared a la izquierda)
						Dim enRangoIzq As Boolean = (pX >= cX + cW - 16dip And pX <= cX + cW + 10dip)
						If enRangoIzq Then
							If isWallSliding And wallSide = -1 Then
								If ultimoJoyX <= 0.25 Then tocaParedIzq = True
							Else
								If miraderecha = False Or ultimoJoyX < -0.05 Then tocaParedIzq = True
							End If
						End If
					End If
				End If
			Next
		End If
	End If

	' Activar o desactivar Wall Slide y sincronizar orientación del sprite
	If tocaParedIzq Then
		isWallSliding   = True
		wallSide        = -1
		wallKickImpulso = 0
		isDashJumping   = False
		dashJumpSpeed   = 0
		miraderecha     = True   ' En pared izquierda, Mega Man mira hacia la derecha (hacia la sala)
	Else If tocaParedDer Then
		isWallSliding   = True
		wallSide        = 1
		wallKickImpulso = 0
		isDashJumping   = False
		dashJumpSpeed   = 0
		miraderecha     = False  ' En pared derecha, Mega Man mira hacia la izquierda (hacia la sala)
	Else
		isWallSliding   = False
		wallSide        = 0
	End If

	' ── 2. SALTO (Desde Suelo O Salto en Pared / Wall Kick) ──
	If presSalto And saltoYaAplicado = False Then
		If onGround Then
			' Salto normal o Dash Jump impulsado desde tierra (estilo Mega Man X)
			If isDashing Then
				isDashJumping = True
				dashJumpDir   = IIf(miraderecha, 1, -1)
				Dim multDJ As Float = DASH_SPEED_MULT + Starter.dashBonus + Starter.permBonusDash
				dashJumpSpeed = CalcularVelBase * multDJ
				isDashing     = False
			Else
				isDashJumping = False
				dashJumpSpeed = 0
			End If

			velY            = FUERZA_SALTO
			onGround        = False
			saltoYaAplicado = True

		Else If isWallSliding Then
			' ── WALL KICK (Patear la pared hacia arriba y afuera) ──
			velY          = WALL_JUMP_FORCE_Y
			isDashJumping = False
			dashJumpSpeed = 0
			If wallSide = -1 Then
				' Desde pared izquierda: salta hacia la derecha
				wallKickImpulso = WALL_JUMP_FORCE_X
				pX              = pX + 8dip
				miraderecha     = True
			Else If wallSide = 1 Then
				' Desde pared derecha: salta hacia la izquierda
				wallKickImpulso = -WALL_JUMP_FORCE_X
				pX              = pX - 8dip
				miraderecha     = False
			End If
			isWallSliding   = False
			wallSide        = 0
			saltoYaAplicado = True
		End If

	Else If presSalto = False Then
		' Al soltar el botón, habilitar el siguiente press (clave para escalar sucesivamente)
		saltoYaAplicado = False
	End If

	' ── 3. SALTO VARIABLE (Amortiguación inmediata al soltar botón) ──
	If presSalto = False And velY < -3.0 Then
		velY = velY * 0.40
	End If

	' ── 4. APLICAR GRAVEDAD / DESLIZAMIENTO EN PARED ──
	If isWallSliding Then
		' Al deslizarse por la pared, frena su caída a velocidad constante suave
		If velY > 0 Then
			velY = Min(velY + 0.30, WALL_SLIDE_SPEED)
		Else
			velY = velY + GRAVEDAD
		End If
	Else
		velY = velY + GRAVEDAD
	End If

	pY = pY + velY

	' --- DELIMITACION SUPERIOR DE PANTALLA (TECHO) ---
	' Impide que Mega Man supere el marco visible superior o escale al infinito
	Dim techoLimiteY As Float = 10dip
	If pY < techoLimiteY Then
		pY = techoLimiteY
		If velY < 0 Then velY = 0
		isWallSliding = False
		wallSide = 0
	End If

	' ── 5. COLISIÓN CON SUELO PRINCIPAL Y PLATAFORMAS TUTORIAL ──
	Dim sobrePlataforma As Boolean = False
	If plataformasTutorial.IsInitialized And plataformasTutorial.Size > 0 Then
		Dim footL As Float = pX + PW * 0.22
		Dim footR As Float = pX + PW * 0.78
		Dim footY As Float = pY + PH
		Dim iPlatT As Int
		For iPlatT = 0 To plataformasTutorial.Size - 1
			Dim plat As Map = plataformasTutorial.Get(iPlatT)
			Dim plX As Float = plat.Get("x")
			Dim plY As Float = plat.Get("y")
			Dim plW As Float = plat.Get("w")
			Dim plH As Float = plat.Get("h")
			' Si cae encima de la plataforma (dentro de su ancho horizontal)
			If footR >= plX + 6dip And footL <= plX + plW - 6dip Then
				Dim tolPlat As Float = Max(18dip, velY + 4dip)
				If footY >= plY And footY <= plY + tolPlat And velY >= 0 Then
					pY              = plY - PH
					velY            = 0
					onGround        = True
					isDashJumping   = False
					dashJumpSpeed   = 0
					isWallSliding   = False
					wallSide        = 0
					wallKickImpulso = 0
					saltoYaAplicado = False
					sobrePlataforma = True
					Exit
				End If
			End If
		Next
	End If

	If sobrePlataforma = False Then
		Dim sueloValido As Boolean = True
		If fosasSuelo.IsInitialized And fosasSuelo.Size > 0 Then
			Dim footMidX As Float = pX + PW * 0.5
			Dim iFosa As Int
			For iFosa = 0 To fosasSuelo.Size - 1
				Dim fMap As Map = fosasSuelo.Get(iFosa)
				Dim fx1 As Float = fMap.Get("x1")
				Dim fx2 As Float = fMap.Get("x2")
				If footMidX >= fx1 + 8dip And footMidX <= fx2 - 8dip Then
					sueloValido = False
					Exit
				End If
			Next
		End If

		If sueloValido Then
			If pY + PH >= SUELO_Y Then
				pY              = SUELO_Y - PH
				velY            = 0
				onGround        = True
				isDashJumping   = False
			dashJumpSpeed   = 0
			isWallSliding   = False
			wallSide        = 0
			wallKickImpulso = 0
			saltoYaAplicado = False
			Else
				onGround  = False
				isDashing = False
			End If
		Else
			' Sobre fosa abierta de lava: cae a través de SUELO_Y para recibir daño y rebote
			onGround  = False
			isDashing = False
		End If
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  GESTIÓN DE DISPARO Y CARGA
'  Llamar cada tick
' ─────────────────────────────────────────────────────────────

' ─────────────────────────────────────────────────────────────
'  CREAR PROYECTIL  (privada, llamada desde GestionarDisparo)
' ─────────────────────────────────────────────────────────────
' ============================================================
' GestionarDisparo — integra TODAS las mejoras de disparo:
'   QUICK CHARGE   → umbrales de carga reducidos
'   AUTO SHOOT     → dispara solo al llegar al máximo
'   RAPID FIRE     → cooldown entre disparos reducido
'   DOUBLE SHOT    → 2 proyectiles paralelos
'   SPREAD SHOT    → 3 proyectiles en abanico (prioridad sobre double)
'   PIERCE BUSTER  → proyectiles no se eliminan al impactar
'   MEGA SIZE      → proyectiles más grandes
'   SONIC BUSTER   → proyectiles más veloces
'   CRITICAL HIT   → 25% de probabilidad de x2 daño
'   NOVA BUSTER    → disparo nivel 2 hace x3 daño
' ============================================================
Public Sub GestionarDisparo(presDisparo As Boolean)
    If muerto Then Return
    If isAparicion Then Return

    ' RÁFAGA CONTINUA (BURST FIRE): emite los siguientes disparos secuenciales
    If burstRestante > 0 Then
        burstTimer = burstTimer - 1
        If burstTimer <= 0 Then
            LanzarGrupoProyectiles(burstNivelCarga)
            burstRestante = burstRestante - 1
            burstTimer = 5   ' 5 ticks entre cada proyectil de la ráfaga
        End If
    End If

    If presDisparo Then
        cargando    = True
        tiempoCarga = tiempoCarga + 1
        If tiempoCarga > 80 Then tiempoCarga = 80

        ' AUTO SHOOT: dispara automáticamente al llegar al máximo de carga
        If Starter.autoShoot And tiempoCarga >= 80 And cooldown = 0 Then
            LanzarDisparos(2)
            tiempoCarga = 0
            cargando    = False
        End If
    Else
        If cargando Then
            ' QUICK CHARGE: reduce los umbrales de nivel de carga
            Dim factor      As Float = Max(0.3, 1.0 - Starter.cargaReduccion)
            Dim umbral1     As Int   = Round(20 * factor)
            Dim umbral2     As Int   = Round(60 * factor)
            Dim nivel       As Int

            If tiempoCarga < umbral1 Then
                nivel = 0
            Else If tiempoCarga < umbral2 Then
                nivel = 1
            Else
                nivel = 2
            End If

            If cooldown = 0 Then LanzarDisparos(nivel)

            tiempoCarga = 0
            cargando    = False
        End If
    End If

    If cooldown > 0 Then cooldown = cooldown - 1
End Sub

' ============================================================
' LanzarDisparos — dispara y programa ráfagas si BURST FIRE está activo
' ============================================================
Private Sub LanzarDisparos(nivel As Int)
    LanzarGrupoProyectiles(nivel)

    ' Programar disparos de ráfaga continua si tiene la mejora
    If Starter.burstFire > 0 Then
        burstRestante   = Starter.burstFire
        burstNivelCarga = nivel
        burstTimer      = 5
    End If

    ' RAPID FIRE: reduce el cooldown entre disparos (mínimo 2 ticks)
    Dim cdBase As Int = 12
    cooldown = Max(2, Round(cdBase * (1.0 - Starter.cooldownReduccion)))
End Sub

' ============================================================
' LanzarGrupoProyectiles — emite según abanico, doble o estándar
' ============================================================
Private Sub LanzarGrupoProyectiles(nivel As Int)
    If proyectiles.Size >= 6 Then Return

    If Starter.tieneAbanico Then
        ' SPREAD SHOT: 3 proyectiles en abanico (prioridad sobre double)
        CrearProyectil(nivel, 0,    0)       ' central, recto
        CrearProyectil(nivel, 2.5, -5.5)     ' arriba-adelante
        CrearProyectil(nivel, 2.5,  5.5)     ' abajo-adelante
    Else If Starter.tieneDoble Then
        ' DOUBLE SHOT: 2 proyectiles paralelos con offset vertical
        CrearProyectilOffset(nivel, -14)     ' arriba
        CrearProyectilOffset(nivel,  14)     ' abajo
    Else
        ' Disparo individual estándar
        CrearProyectil(nivel, 0, 0)
    End If
End Sub

' ============================================================
' CrearProyectil — proyectil principal con velY adicional y elemento
' ============================================================
Private Sub CrearProyectil(nivel As Int, velXExtra As Float, velYExtra As Float)
    If proyectiles.IsInitialized = False Then proyectiles.Initialize
    If proyectiles.Size >= 12 Then Return   ' Límite de seguridad contra saturación de proyectiles

    ' SONIC BUSTER: velocidad base + bonus
    Dim velBase   As Float   = VEL_PROY + Starter.velProyBonus
    Dim dir       As Float   = IIf(miraderecha, 1, -1)
    Dim vx        As Float   = (velBase + velXExtra) * dir
    Dim vy        As Float   = velYExtra

    ' CRITICAL HIT: probabilidad acumulada (25%, 50%, 75%) + perk permanente
    Dim probCrit As Float = Starter.criticoChance + Starter.permBonusCrit
    If probCrit <= 0 And Starter.critico Then probCrit = 0.25
    Dim esCritico As Boolean = False
    If probCrit > 0 Then
        Dim roll As Int = Rnd(1, 101)
        If roll <= Round(probCrit * 100) Then esCritico = True
    End If

    ' MEGA SIZE: tamaño visual del proyectil (se usa en ClaseRenderizado)
    Dim tamano As Float = 1.0 + Starter.proyTamanoBonus

    ' Elemento activo (prioriza FUSIÓN si existe)
    Dim elemProy As String = Starter.elementoActivo
    If Starter.fusionActiva <> "NINGUNO" Then elemProy = Starter.fusionActiva

    Dim p As Map : p.Initialize
    p.Put("x",          pX + PW / 2)
    p.Put("y",          pY + PH / 2)
    p.Put("vel",        vx)
    p.Put("velY",       vy)
    p.Put("nivel",      nivel)
    p.Put("perforante", Starter.tienePerforante)
    p.Put("tamano",     tamano)
    p.Put("critico",    esCritico)
    p.Put("elemento",   elemProy)
    proyectiles.Add(p)
End Sub

' ============================================================
' CrearProyectilOffset — para Double Shot con separación en Y y elemento
' ============================================================
Private Sub CrearProyectilOffset(nivel As Int, offsetY As Float)
    If proyectiles.IsInitialized = False Then proyectiles.Initialize
    If proyectiles.Size >= 12 Then Return   ' Límite de seguridad contra saturación de proyectiles

    Dim velBase   As Float   = VEL_PROY + Starter.velProyBonus
    Dim dir       As Float   = IIf(miraderecha, 1, -1)

    Dim probCrit As Float = Starter.criticoChance + Starter.permBonusCrit
    If probCrit <= 0 And Starter.critico Then probCrit = 0.25
    Dim esCritico As Boolean = False
    If probCrit > 0 Then
        Dim roll As Int = Rnd(1, 101)
        If roll <= Round(probCrit * 100) Then esCritico = True
    End If

    Dim tamano As Float = 1.0 + Starter.proyTamanoBonus

    Dim elemProy As String = Starter.elementoActivo
    If Starter.fusionActiva <> "NINGUNO" Then elemProy = Starter.fusionActiva

    Dim p As Map : p.Initialize
    p.Put("x",          pX + PW / 2)
    p.Put("y",          pY + PH / 2 + offsetY)
    p.Put("vel",        velBase * dir)
    p.Put("velY",       0.0)
    p.Put("nivel",      nivel)
    p.Put("perforante", Starter.tienePerforante)
    p.Put("tamano",     tamano)
    p.Put("critico",    esCritico)
    p.Put("elemento",   elemProy)
    proyectiles.Add(p)
End Sub
Private Sub Disparar(nivel As Int)
	If cooldown > 0 And nivel = 0 Then Return   ' Cadencia para disparo rápido

	' Disparo buster normal con gestión de ráfagas
	LanzarDisparos(nivel)
End Sub

Private Sub CrearProyectilEspecial(nivel As Int)
	Dim p As Map : p.Initialize
	p.Put("x",      IIf(miraderecha, pX + PW, pX))
	p.Put("y",      pY + PH / 2)
	p.Put("vel",    IIf(miraderecha, VEL_PROY, -VEL_PROY))
	p.Put("nivel",  nivel)
	proyectiles.Add(p)
	
	cooldown = 4
End Sub

' ─────────────────────────────────────────────────────────────
'  MOVER PROYECTILES PROPIOS + LIMPIAR FUERA
' ─────────────────────────────────────────────────────────────
Public Sub ActualizarProyectiles(camX As Float, anchoPantalla As Float)
	Dim i As Int

	For i = proyectiles.Size - 1 To 0 Step -1
		Dim proj   As Map   = proyectiles.Get(i)

		' Posición actual del proyectil
		Dim projX  As Float = proj.Get("x")
		Dim projY  As Float = proj.Get("y")
		Dim velHor As Float = proj.Get("vel")    ' velocidad horizontal

		' Velocidad vertical (abanico/spread shot)
		Dim velVer As Float = 0
		If proj.ContainsKey("velY") Then velVer = proj.Get("velY")

		' Mover el proyectil
		projX = projX + velHor
		projY = projY + velVer

		' Guardar la nueva posición en el Map
		proj.Put("x", projX)
		proj.Put("y", projY)

		' Eliminar únicamente si salió de los límites de pantalla visibles
		If projX > camX + anchoPantalla + 120dip Or projX < camX - 120dip Then
			proyectiles.RemoveAt(i)
		End If
	Next
End Sub

' Limpia todos los proyectiles activos (cambio de sección, subnivel o nivel)
Public Sub LimpiarProyectiles
	proyectiles.Clear
End Sub

' ─────────────────────────────────────────────────────────────
Public Sub AplicarDano(cantidad As Int)
	If cooldownDanoX > 0 Then Return
	If muerto Then Return

	' BARRIER FIELD: absorbe UN golpe completo sin daño
	If Starter.tieneEscudo Then
		Starter.tieneEscudo = False          ' se consume al usarse
		cooldownDanoX = 90                   ' larga invulnerabilidad tras el bloqueo
		Starter.Vibrar(20)
		Log("Golpe absorbido por el Barrier Field")
		Return
	End If

	vidaX         = vidaX - cantidad
	cooldownDanoX = 60
	Starter.Vibrar(40)

	' Gana energía de Giga Attack al recibir daño
	Starter.energiaGiga = Min(Starter.energiaGigaMax, Starter.energiaGiga + 7.0)

	If vidaX <= 0 Then
		vidaX       = 0
		muerto      = True
		timerMuerte = 0
		Starter.Vibrar(90)
	End If
End Sub

' ─────────────────────────────────────────────────────────────
'  ACTIVAR GIGA ATTACK DEFINITIVO
' ─────────────────────────────────────────────────────────────
Public Sub IniciarGigaAttack(enemigos As ClaseEnemigos, boss As ClaseBoss, render As ClaseRenderizado) As Boolean
	If Starter.energiaGiga < Starter.energiaGigaMax Then Return False
	Starter.energiaGiga = 0.0
	isGigaAttacking     = True
	gigaAttackTimer     = 55
	cooldownDanoX       = 70
	velY                = -2.5
	Starter.Vibrar(85)

	' Destello celestial y partículas de haz expansivo
	render.ActivarFlashGiga(pX + PW / 2, pY + PH / 2)

	' Limpia proyectiles hostiles en pantalla
	enemigos.LimpiarProyectiles

	' Daño masivo a todos los enemigos y al Boss
	enemigos.DanoMasivoGiga(35, render)
	If boss <> Null And boss.IsInitialized And boss.activo Then
		boss.RecibirDano(55)
	End If
	Return True
End Sub

Public Sub GetIsGigaAttacking As Boolean
	Return isGigaAttacking
End Sub

' ─────────────────────────────────────────────────────────────
'  REINICIAR JUGADOR  (se llama al morir o al empezar nivel)
' ─────────────────────────────────────────────────────────────
Public Sub Reiniciar
	' Resetear variables del double dash
	segundoDashDisponible = False
	ventanaSegundoDash    = 0
	muerto            = False
	timerMuerte       = 0
	vidaX             = 20 + Starter.permBonusHP
	pX                = 100
	pY                = SUELO_Y - PH
	pXAnterior        = 100
	cooldownDanoX     = 0
	miraderecha       = True
	' física vertical
	velY              = 0
	onGround          = True
	saltoYaAplicado   = False
	' dash y dash jump
	isDashing         = False
	isDashJumping     = False
	dashJumpSpeed     = 0
	dashTimer         = 0
	dashYaProcesado   = False
	' disparo y carga
	tiempoCarga       = 0
	cargando          = False
	cooldown          = 0
	burstRestante     = 0
	burstTimer        = 0
	' proyectiles
	proyectiles.Clear
	Log("Jugador reiniciado en posición inicial")
End Sub

' ─────────────────────────────────────────────────────────────
'  GETTERS  (Render necesita leer estado interno sin exponerlo)
' ─────────────────────────────────────────────────────────────
Public Sub SetLimitesPared(limIzq As Float, limDer As Float)
	xLimiteIzqPared = limIzq
	xLimiteDerPared = limDer
End Sub

Public Sub SetMundoW(nuevoMundoW As Float)
	mundoW = nuevoMundoW
End Sub

Public Sub AplicarImpulsoVertical(impulso As Float)
	velY = impulso
	onGround = False
End Sub

Public Sub GetIsWallSliding As Boolean
	Return isWallSliding
End Sub

Public Sub GetWallSide As Int
	Return wallSide
End Sub

Public Sub GetIsDashing As Boolean
	Return isDashing
End Sub

Public Sub GetIsDashJumping As Boolean
	Return isDashJumping
End Sub

Private Sub CalcularVelBase As Float
	Return 6.5 * (1.0 + Starter.velMovBonus)
End Sub

Public Sub GetTiempoCarga As Int
	Return tiempoCarga
End Sub
Public Sub GetPXAnterior As Float
	Return pXAnterior
End Sub
Public Sub GetIsDisparando As Boolean
    Return cargando   ' True mientras el botón está presionado
End Sub
' Expone onGround para que ClaseRenderizado detecte el salto correctamente
Public Sub GetOnGround As Boolean
	Return onGround
End Sub
Public Sub GetMuerto As Boolean
	
	Return muerto
End Sub

Public Sub GetTimerMuerte As Int
	Return timerMuerte
End Sub

Public Sub SetVictoria(v As Boolean)
	isVictoria = v
	If v Then
		pY = SUELO_Y - PH
		velY = 0
		onGround = True
		isDashing = False
		isDashJumping = False
		miraderecha = True
		cargando = False
		tiempoCarga = 0
	End If
End Sub

Public Sub GetIsVictoria As Boolean
	Return isVictoria
End Sub

Public Sub GetIsAparicion As Boolean
	Return isAparicion
End Sub

Public Sub GetIsEnEsperaAparicion As Boolean
	' Retorna True durante los primeros 0.5s de buffer para carga del nivel
	Return (isAparicion And timerAparicion > DURACION_ANIM_APARICION)
End Sub

Public Sub GetDuracionAnimAparicion As Int
	Return DURACION_ANIM_APARICION
End Sub

Public Sub GetDuracionAparicionTotal As Int
	Return DURACION_APARICION_TOTAL
End Sub

Public Sub GetTimerAparicion As Int
	Return timerAparicion
End Sub

Public Sub IniciarAparicion
	isAparicion    = True
	timerAparicion = DURACION_APARICION_TOTAL
	velY           = 0
	onGround       = True
	isDashing      = False
	cooldownDanoX  = Max(cooldownDanoX, DURACION_APARICION_TOTAL + 15)
End Sub

' ── Hurtbox ajustada interiormente (evita colisiones con aire en bordes del sprite) ──
Public Sub GetHurtboxL As Float
	Return pX + PW * 0.22
End Sub

Public Sub GetHurtboxR As Float
	Return pX + PW * 0.78
End Sub

Public Sub GetHurtboxT As Float
	If isDashing Then
		Return pY + PH * 0.42
	Else
		Return pY + PH * 0.12
	End If
End Sub

Public Sub GetHurtboxB As Float
	Return pY + PH * 0.96
End Sub
' ============================================================
' ReiniciarPosicion — resetea física y posición al pasar de
' nivel, SIN tocar la vida ni el estado de muerte.
' Diferencia con Reiniciar: preserva vidaX y cooldownDanoX.
' ============================================================
Public Sub ReiniciarPosicion(sueloYNuevo As Float, mundoWNuevo As Float)
	SUELO_Y     = sueloYNuevo
	mundoW      = mundoWNuevo
	pX          = 100
	pY          = SUELO_Y - PH
	pXAnterior  = 100
	velY        = 0
	onGround    = True

	' Resetear estados de movimiento
	saltoYaAplicado   = False
	isDashing         = False
	isDashJumping     = False
	dashJumpSpeed     = 0
	dashTimer         = 0
	dashYaProcesado   = False
	segundoDashDisponible = False
	ventanaSegundoDash    = 0

	' Resetear disparo
	tiempoCarga   = 0
	cargando      = False
	cooldown      = 0
	burstRestante = 0
	burstTimer    = 0
	proyectiles.Clear

	' NO se toca: vidaX, muerto, cooldownDanoX, miraDerecha
End Sub
Public Sub SetPlataformas(lista As List)
	If plataformasTutorial.IsInitialized = False Then
		plataformasTutorial.Initialize
	Else
		plataformasTutorial.Clear
	End If
	If lista.IsInitialized Then
		For i = 0 To lista.Size - 1
			plataformasTutorial.Add(lista.Get(i))
		Next
	End If
End Sub

Public Sub LimpiarPlataformas
	If plataformasTutorial.IsInitialized Then plataformasTutorial.Clear
End Sub

Public Sub SetFosasSuelo(lista As List)
	If fosasSuelo.IsInitialized = False Then
		fosasSuelo.Initialize
	Else
		fosasSuelo.Clear
	End If
	If lista.IsInitialized Then
		For i = 0 To lista.Size - 1
			fosasSuelo.Add(lista.Get(i))
		Next
	End If
End Sub

Public Sub LimpiarFosasSuelo
	If fosasSuelo.IsInitialized Then fosasSuelo.Clear
End Sub
