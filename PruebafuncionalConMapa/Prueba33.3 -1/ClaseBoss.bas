B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ============================================================
' ClaseBoss.bas — 4 jefes con FSMs independientes
' CRUSHER (nv 3)  PHANTOM (nv 5)  TITAN (nv 7)  SIGMA (nv 10)
' ============================================================

Sub Class_Globals

	' Tipos — coinciden con el nivel donde aparecen
	Public TIPO_TUTORIAL_BOSS As Int = 0
	Public TIPO_DINOREX       As Int = 1
	Public TIPO_CRUSHER       As Int = 3
	Public TIPO_PHANTOM       As Int = 5
	Public TIPO_TITAN         As Int = 7
	Public TIPO_SIGMA         As Int = 10
	Public tipo               As Int = 0

	' Posición en coordenadas de MUNDO
	Public mundoX As Float = 0
	Public mundoY As Float = 0
	Public BW     As Int   = 0
	Public BH     As Int   = 0

	' Vida
	Public HP      As Int     = 0
	Public HP_MAX  As Int     = 0
	Public vivo    As Boolean = False
	Public activo  As Boolean = False

	' Estados FSM (privados — el render usa flags públicos)
	Private S_ENTRADA As Int = 0
	Private S_IDLE    As Int = 1
	Private S_ATQ1    As Int = 2
	Private S_ATQ2    As Int = 3
	Private S_ATQ3    As Int = 4
	Private S_VULN    As Int = 5
	Private S_MUERTO  As Int = 7
	Private S_LANZALLAMAS As Int = 8
	Private S_ROCKET_RUSH As Int = 9
	Private S_SALTO_STOMP As Int = 10
	Private S_OVERDRIVE   As Int = 11
	Public pedirShake     As Boolean = False

	Public  estadoActual As Int = 0
	Private faseActual   As Int = 1
	Private timerEstado  As Int = 0
	Public  timerMuerte  As Int = 0
	Private ANIM_MUERTE  As Int = 120

	' Física
	Private velX      As Float  = 0
	Private velY      As Float  = 0
	Private onGround  As Boolean = True
	Private GRAVEDAD  As Float   = 0.75

	' Referencias
	Private SUELO_Y    As Float = 0
	Private mundoAncho As Float = 0
	Private arenaMinX  As Float = 0
	Private arenaMaxX  As Float = 0
	Private arenaAncho As Float = 0

	' Flags para ClaseRenderizado
	Public miraDerecha  As Boolean = False
	Public atacando     As Boolean = False
	Public vulnerable   As Boolean = False
	Public escudoActivo As Boolean = False   ' TITAN
	Public fase2Activa  As Boolean = False   ' SIGMA
	Public invisible    As Boolean = False   ' PHANTOM al teleportar

	' Lista de proyectiles generados por el boss
	Public proyectilesBoss As List

	Private danoContacto As Int = 0

End Sub

' ============================================================
Public Sub Initialize(x As Float, sueloY As Float, tipoJefe As Int, anchoArena As Float, inicioArenaX As Float)
	tipo       = tipoJefe
	SUELO_Y    = sueloY
	arenaMinX  = inicioArenaX
	arenaAncho = anchoArena
	arenaMaxX  = arenaMinX + arenaAncho
	mundoAncho = arenaMaxX
	mundoX     = Min(arenaMaxX - BW, Max(arenaMinX, x))
	activo     = True
	vivo       = True
	faseActual = 1
	fase2Activa = False
	invisible   = False
	estadoActual = S_ENTRADA
	timerEstado  = 0
	timerMuerte  = 0
	velX = 0 : velY = 0
	proyectilesBoss.Initialize
	
	Dim nEscala As Int = Max(1, Starter.nivelActual)
	Select Case tipo
		Case TIPO_TUTORIAL_BOSS
			HP_MAX = 50 : HP = 50
			BW = 320    : BH = 290
			danoContacto = 3
			mundoY = SUELO_Y - BH
		Case TIPO_DINOREX
			HP_MAX = 32 : HP = 32
			BW = 95dip  : BH = 85dip
			danoContacto = 4
			mundoY = SUELO_Y - BH
		Case TIPO_CRUSHER
			Dim hpBaseC As Int = 55 + (nEscala - 1) * 8
			HP_MAX = hpBaseC : HP = hpBaseC
			BW = 320    : BH = 260
			danoContacto = 5
			mundoY = SUELO_Y - BH
		Case TIPO_PHANTOM
			Dim hpBaseP As Int = 70 + (nEscala - 1) * 9
			HP_MAX = hpBaseP : HP = hpBaseP
			BW = 280     : BH = 240
			danoContacto = 4
			mundoY = SUELO_Y - BH - 25dip
		Case TIPO_TITAN
			Dim hpBaseT As Int = 85 + (nEscala - 1) * 10
			HP_MAX = hpBaseT : HP = hpBaseT
			BW = 340     : BH = 270
			danoContacto = 7
			mundoY = SUELO_Y - BH
			escudoActivo = True
		Case TIPO_SIGMA
			HP_MAX = 180 : HP = 180
			BW = 310     : BH = 260
			danoContacto = 6
			mundoY = SUELO_Y - BH
	End Select
End Sub

' ============================================================
' Update — llamar cada tick desde ActJuego.
' Retorna el daño de contacto (0 si no hay colisión con X).
' ============================================================
Public Sub Update(jugX As Float, jugY As Float, jugW As Int, jugH As Int) As Int
	If Not(activo) Then Return 0

	If estadoActual = S_MUERTO Then
		timerMuerte = timerMuerte + 1
		If timerMuerte >= ANIM_MUERTE Then activo = False
		Return 0
	End If

	' Activar fase 2 cuando la vida baja a la mitad
	If faseActual = 1 And HP <= HP_MAX / 2 Then
		faseActual  = 2
		fase2Activa = True
	End If

	timerEstado = timerEstado + 1

	' Orientarse hacia el jugador (bloqueado durante embestida, lanzallamas y vulnerabilidad)
	If estadoActual <> S_ROCKET_RUSH And estadoActual <> S_LANZALLAMAS And estadoActual <> S_VULN Then
		miraDerecha = (jugX + jugW / 2 > mundoX + BW / 2)
	End If

	' Ejecutar la FSM del tipo concreto
	Select Case tipo
		Case TIPO_TUTORIAL_BOSS : FSM_Colossus(jugX, jugY)
		Case TIPO_DINOREX       : FSM_Dinorex(jugX, jugY)
		Case TIPO_CRUSHER       : FSM_Crusher(jugX, jugY)
		Case TIPO_PHANTOM       : FSM_Phantom(jugX, jugY)
		Case TIPO_TITAN         : FSM_Titan(jugX, jugY)
		Case TIPO_SIGMA         : FSM_Sigma(jugX, jugY)
	End Select
	
	' Gravedad (no aplica a PHANTOM que flota)
	If tipo <> TIPO_PHANTOM Then
		velY = velY + GRAVEDAD
		mundoY = mundoY + velY
		If mundoY + BH >= SUELO_Y Then
			mundoY = SUELO_Y - BH
			velY   = 0
			onGround = True
		Else
			onGround = False
		End If
	End If
	
	' Movimiento horizontal con límites estrictos de la arena
	mundoX = mundoX + velX
	If mundoX < arenaMinX Then mundoX = arenaMinX
	If mundoX + BW > arenaMaxX Then mundoX = arenaMaxX - BW

	' Daño por contacto físico con X
	If vivo And Not(invisible) Then
		If AABB(jugX, jugY, jugW, jugH, mundoX, mundoY, BW, BH) Then
			Return danoContacto
		End If
	End If
	Return 0
End Sub

' ────────────────────────────────────────────────────────────
'  FSM COLOSSUS-V0 (JEFE INDEPENDIENTE DEL TUTORIAL)
' ────────────────────────────────────────────────────────────
' ============================================================
'  FSM BURN DINOREX (MATTREX - JEFE NIVEL 1 / FUEGO)
' ============================================================
Private Sub FSM_Dinorex(jugX As Float, jugY As Float)
	Select Case estadoActual
		Case S_ENTRADA
			' Cae a la arena, ruge al cielo y enciende propulsores
			velX = 0
			atacando = True
			If onGround And timerEstado >= 90 Then
				atacando = False
				CambiarEstado(S_IDLE)
			End If

		Case S_IDLE
			atacando   = False
			vulnerable = False
			velX = 0
			' Espera 0.6s (36 ticks) evaluando distancia al jugador
			If timerEstado >= 36 Then
				' En fase 2 (<50% HP) posibilidad de Overdrive
				If faseActual = 2 And Rnd(0, 3) = 0 Then
					CambiarEstado(S_OVERDRIVE)
				Else
					Dim distX As Float = Abs((jugX + 15dip) - (mundoX + BW / 2))
					If distX > 150dip Then
						If Rnd(0, 2) = 0 Then
							CambiarEstado(S_ROCKET_RUSH)
						Else
							CambiarEstado(S_SALTO_STOMP)
						End If
					Else
						If jugY >= SUELO_Y - 80dip Then
							CambiarEstado(S_LANZALLAMAS)
						Else
							CambiarEstado(S_SALTO_STOMP)
						End If
					End If
				End If
			End If

		Case S_LANZALLAMAS
			' Se inclina y proyecta fuego continuo a ras de suelo durante 1.6s (~96 ticks)
			atacando = True
			velX = 0
			If timerEstado Mod 12 = 0 And timerEstado < 85 Then
				Dim spdF As Float = IIf(miraDerecha, 8.5dip, -8.5dip)
				Dim spawnFX As Float = IIf(miraDerecha, mundoX + BW * 0.9, mundoX + BW * 0.1)
				LanzarP(spawnFX, SUELO_Y - 14, spdF, 0, True, 2)
			End If
			If timerEstado >= 96 Then
				atacando = False
				CambiarEstado(S_IDLE)
			End If

		Case S_ROCKET_RUSH
			' Embestida horizontal veloz en línea recta hacia la pared contraria
			atacando = True
			If timerEstado < 10 Then
				velX = 0   ' Telegrafiado breve: se orienta hacia el jugador
				miraDerecha = (jugX + 15dip > mundoX + BW / 2)
			Else If timerEstado = 10 Then
				' Fija la velocidad y dirección de la embestida una sola vez (no persigue a Mega Man)
				velX = IIf(miraDerecha, 9.5dip, -9.5dip)
			End If

			' Detección de choque violento contra la pared de la arena o límite de tiempo de seguridad
			Dim chocoPared As Boolean = False
			If velX < 0 And mundoX <= arenaMinX + 4dip Then chocoPared = True
			If velX > 0 And mundoX + BW >= arenaMaxX - 4dip Then chocoPared = True
			If timerEstado >= 120 Then chocoPared = True

			If chocoPared Then
				velX = 0
				atacando = False
				pedirShake = True
				' Caen 2 bolas de lava del techo
				LanzarPMagma(arenaMinX + arenaAncho * 0.35, 10dip, 0, 5.0dip, 3, 0)
				LanzarPMagma(arenaMinX + arenaAncho * 0.65, 10dip, 0, 5.0dip, 3, 0)
				' Aturdido 0.8s en la pared (ventana de vulnerabilidad)
				CambiarEstado(S_VULN)
			End If

		Case S_SALTO_STOMP
			' Salto aplastante con ondas de choque laterales
			atacando = True
			If timerEstado = 1 Then
				velY = -18.0
				Dim dirSalto As Float = IIf(miraDerecha, 1.0, -1.0)
				Dim distS As Float = Min(arenaAncho * 0.5, Abs(jugX - mundoX))
				velX = dirSalto * (distS / 22.0)
			End If

			If onGround And timerEstado > 10 Then
				velX = 0
				atacando = False
				pedirShake = True
				' Dos ondas de choque bajas hacia los lados
				LanzarP(mundoX + BW / 2, SUELO_Y - 14, 8.0, 0, True, 3)
				LanzarP(mundoX + BW / 2, SUELO_Y - 14, -8.0, 0, True, 3)
				CambiarEstado(S_VULN)
			End If

		Case S_OVERDRIVE
			' Rugido y 3 proyectiles de magma parabolicos con rebote
			atacando = True
			velX = 0
			If timerEstado = 25 Then
				Dim cxM As Float = mundoX + BW / 2
				Dim cyM As Float = mundoY + BH * 0.3
				Dim dM  As Float = IIf(miraDerecha, 1.0, -1.0)
				LanzarPMagma(cxM, cyM, dM * 5.0, -9.0, 4, 1)
				LanzarPMagma(cxM, cyM, dM * 7.5, -11.0, 4, 1)
				LanzarPMagma(cxM, cyM, dM * 3.0, -7.0, 4, 1)
			End If
			If timerEstado >= 50 Then
				atacando = False
				CambiarEstado(S_IDLE)
			End If

		Case S_VULN
			vulnerable = True
			atacando   = False
			velX = 0
			If timerEstado >= 48 Then   ' 0.8 segundos de vulnerabilidad
				vulnerable = False
				CambiarEstado(S_IDLE)
			End If
	End Select
End Sub

Private Sub FSM_Colossus(jugX As Float, jugY As Float)
	Dim tIdle As Int = IIf(faseActual = 2, 45, 65)

	Select Case estadoActual
		Case S_ENTRADA
			Dim dest As Float = arenaMinX + arenaAncho * 0.70
			If Abs(mundoX - dest) > 8 Then
				velX = IIf(mundoX > dest, -3.0, 3.0)
			Else
				velX = 0 : CambiarEstado(S_IDLE)
			End If
			atacando = False

		Case S_IDLE
			atacando   = False
			vulnerable = False
			velX = 0
			If timerEstado >= tIdle Then
				' Alterna entre disparo de metralla y embestida pesada
				If Rnd(0, 2) = 0 Then
					CambiarEstado(S_ATQ1)   ' Disparo
				Else
					CambiarEstado(S_ATQ2)   ' Embestida
				End If
			End If

		Case S_ATQ1
			' Salva de metralla de plasma frontal
			velX = 0
			atacando = True
			If timerEstado = 20 Or timerEstado = 35 Then
				Dim spd As Float = IIf(miraDerecha, 8.0, -8.0)
				Dim spawnX As Float = IIf(miraDerecha, mundoX + BW, mundoX)
				Dim spawnY As Float = mundoY + BH * 0.35
				LanzarP(spawnX, spawnY, spd, 0, False, 2)
			End If
			' En fase 2, disparo rasante adicional
			If faseActual = 2 And timerEstado = 45 Then
				Dim spd2 As Float = IIf(miraDerecha, 9.5, -9.5)
				Dim spawnX2 As Float = IIf(miraDerecha, mundoX + BW, mundoX)
				LanzarP(spawnX2, SUELO_Y - 30dip, spd2, 0, True, 3)
			End If
			If timerEstado >= 55 Then
				CambiarEstado(S_IDLE)
			End If

		Case S_ATQ2
			' Embestida pesada con ariete
			atacando = True
			If timerEstado < 20 Then
				' Preparando embestida (aviso telegraphed con retroceso)
				velX = IIf(miraDerecha, -1.0, 1.0)
			Else If timerEstado < 55 Then
				' Carga frontal veloz hacia el jugador
				velX = IIf(miraDerecha, 5.5, -5.5)
				If mundoX <= arenaMinX Or mundoX + BW >= arenaMaxX Then
					velX = 0
					CambiarEstado(S_VULN)
				End If
			Else
				' Freno y entrada en estado de sobrecalentamiento / vulnerable
				velX = 0
				CambiarEstado(S_VULN)
			End If

		Case S_VULN
			' Núcleo expuesto — vulnerable a contraataque del jugador
			atacando   = False
			vulnerable = True
			velX       = 0
			If timerEstado >= 50 Then
				vulnerable = False
				CambiarEstado(S_IDLE)
			End If
	End Select
End Sub

' ────────────────────────────────────────────────────────────
'  FSM CRUSHER — salto+aplastamiento / disparo de ráfaga
' ────────────────────────────────────────────────────────────
Private Sub FSM_Crusher(jugX As Float, jugY As Float)
	Dim tIdle As Int = IIf(faseActual = 2, 55, 80)
	Dim tVuln As Int = IIf(faseActual = 2, 38, 55)

	Select Case estadoActual
		Case S_ENTRADA
			Dim dest As Float = arenaMinX + arenaAncho * 0.70
			If Abs(mundoX - dest) > 8 Then
				velX = IIf(mundoX > dest, -3.5, 3.5)
			Else
				velX = 0 : CambiarEstado(S_IDLE)
			End If
			atacando = False
			
		Case S_IDLE
			atacando   = False
			vulnerable = False
			velX = IIf(miraDerecha, 1.2, -1.2)
			If timerEstado >= tIdle Then
				CambiarEstado(IIf(Rnd(0, 2) = 0, S_ATQ1, S_ATQ2))
			End If

		Case S_ATQ1
			' Salto hacia el jugador — al aterrizar crea 2 ondas rastreras
			atacando = True
			If timerEstado = 1 Then
				velY = -18 : velX = IIf(miraDerecha, 4, -4)
			End If
			If onGround And timerEstado > 5 Then
				velX = 0
				LanzarP(mundoX + BW/2, SUELO_Y - 14,  9, 0, True, 4)
				LanzarP(mundoX + BW/2, SUELO_Y - 14, -9, 0, True, 4)
				CambiarEstado(S_VULN)
			End If
			
		Case S_ATQ2
			' Tres disparos en abanico horizontal
			atacando = True : velX = 0
			If timerEstado = 18 Then
				Dim d As Float = IIf(miraDerecha, 1, -1)
				LanzarP(mundoX + BW/2, mundoY + BH*0.4, 9*d, 0, False, 3)
				LanzarP(mundoX + BW/2, mundoY + BH*0.4, 6*d, 2, False, 3)
				LanzarP(mundoX + BW/2, mundoY + BH*0.4, 6*d, -2, False, 3)
				CambiarEstado(S_IDLE)
			End If
			
		Case S_VULN
			vulnerable = True : velX = 0
			If timerEstado >= tVuln Then
				vulnerable = False : CambiarEstado(S_IDLE)
			End If
	End Select
End Sub

' ────────────────────────────────────────────────────────────
'  FSM PHANTOM — teleporte+disparo / ráfaga rápida
' ────────────────────────────────────────────────────────────
Private Sub FSM_Phantom(jugX As Float, jugY As Float)
	' Oscilación vertical suave (flota)
	mundoY = SUELO_Y - 200 + Sin(timerEstado * 0.05) * 20

	Dim tIdle As Int = IIf(faseActual = 2, 42, 62)
	Dim tVuln As Int = IIf(faseActual = 2, 20, 30)

	Select Case estadoActual
		Case S_ENTRADA
			Dim destP As Float = arenaMinX + arenaAncho * 0.70
			velX = IIf(mundoX > destP, -5, 5)
			If Abs(mundoX - destP) <= 8 Then
				velX = 0 : CambiarEstado(S_IDLE)
			End If
			
		Case S_IDLE
			invisible  = False : vulnerable = False : atacando = False : velX = 0
			If timerEstado >= tIdle Then
				CambiarEstado(IIf(Rnd(0, 2) = 0, S_ATQ1, S_ATQ2))
			End If
			
		Case S_ATQ1
			' Teletransporte al lado contrario → abanico de 3
			atacando = True
			If timerEstado < 18 Then
				invisible = True
			Else If timerEstado = 18 Then
				invisible = False
				Dim offset As Float = IIf(jugX < arenaMinX + arenaAncho/2, BW + 70, -(BW + 70))
				mundoX = Max(arenaMinX, Min(arenaMaxX - BW, jugX - offset))
			Else If timerEstado = 23 Then
				Dim v As Float = IIf(faseActual = 2, 9, 7)
				Dim dirP As Float = IIf(miraDerecha, 1, -1)
				LanzarP(mundoX + BW/2, mundoY + BH/2, v*dirP,    0,    False, 3)
				LanzarP(mundoX + BW/2, mundoY + BH/2, v*dirP*0.7, -v*0.45, False, 3)
				LanzarP(mundoX + BW/2, mundoY + BH/2, v*dirP*0.7,  v*0.45, False, 3)
				CambiarEstado(S_VULN)
			End If
			
		Case S_ATQ2
			' Ráfaga de 5 disparos seguidos
			atacando = True : invisible = False
			Dim intervalo As Int = IIf(faseActual = 2, 6, 9)
			If timerEstado Mod intervalo = 0 And timerEstado <= intervalo * 5 Then
				LanzarP(mundoX + BW/2, mundoY + BH*0.4, IIf(miraDerecha, 10, -10), 0, False, 2)
			End If
			If timerEstado >= intervalo * 5 + 5 Then CambiarEstado(S_IDLE)
			
		Case S_VULN
			invisible = False : vulnerable = True : atacando = False
			If timerEstado >= tVuln Then
				vulnerable = False : CambiarEstado(S_IDLE)
			End If
	End Select
End Sub

' ────────────────────────────────────────────────────────────
'  FSM TITAN — escudo activo en IDLE/ATQ2, solo cae en ATQ1/VULN
' ────────────────────────────────────────────────────────────
Private Sub FSM_Titan(jugX As Float, jugY As Float)
	Dim tIdle As Int = IIf(faseActual = 2, 62, 90)
	Dim tVuln As Int = IIf(faseActual = 2, 42, 60)

	Select Case estadoActual
		Case S_ENTRADA
			Dim destT As Float = arenaMinX + arenaAncho * 0.70
			velX = IIf(mundoX > destT, -2.5, 2.5)
			If Abs(mundoX - destT) <= 8 Then
				velX = 0 : escudoActivo = True : CambiarEstado(S_IDLE)
			End If
			
		Case S_IDLE
			escudoActivo = True : vulnerable = False : atacando = False
			velX = IIf(miraDerecha, 1.0, -1.0)
			If timerEstado >= tIdle Then
				CambiarEstado(IIf(Rnd(0, 2) = 0, S_ATQ1, S_ATQ2))
			End If
			
		Case S_ATQ1
			' Carga horizontal — escudo cae → es vulnerable durante la carga
			atacando = True
			If timerEstado = 1 Then
				escudoActivo = False
				velX = IIf(miraDerecha, 14, -14)
			End If
			Dim choca As Boolean = (mundoX <= arenaMinX Or mundoX + BW >= arenaMaxX)
			If choca Or timerEstado >= 50 Then
				velX = 0 : CambiarEstado(S_VULN)
			End If
			
		Case S_ATQ2
			' Disparo lento y poderoso con escudo activo
			escudoActivo = True : atacando = True : velX = 0
			If timerEstado = 25 Then
				LanzarP(mundoX + BW/2, mundoY + BH*0.4, IIf(miraDerecha, 5, -5), 0, False, 6)
				CambiarEstado(S_IDLE)
			End If
			
		Case S_VULN
			escudoActivo = False : vulnerable = True : velX = 0
			If timerEstado >= tVuln Then
				escudoActivo = True : vulnerable = False : CambiarEstado(S_IDLE)
			End If
	End Select
End Sub

' ────────────────────────────────────────────────────────────
'  FSM SIGMA — 3 ataques, fase 2 más agresiva con explosión radial
' ────────────────────────────────────────────────────────────
Private Sub FSM_Sigma(jugX As Float, jugY As Float)
	Dim velMov As Float = IIf(faseActual = 2, 2.5, 1.8)
	Dim tIdle  As Int   = IIf(faseActual = 2, 48, 68)
	Dim tVuln  As Int   = IIf(faseActual = 2, 26, 40)

	Select Case estadoActual
		Case S_ENTRADA
			Dim destS As Float = arenaMinX + arenaAncho * 0.70
			velX = IIf(mundoX > destS, -4, 4)
			If Abs(mundoX - destS) <= 8 Then
				velX = 0 : CambiarEstado(S_IDLE)
			End If
			
		Case S_IDLE
			vulnerable = False : atacando = False
			velX = IIf(miraDerecha, velMov, -velMov)
			If timerEstado >= tIdle Then
				Dim r As Int = Rnd(0, 3)
				If r = 0 Then CambiarEstado(S_ATQ1)
				If r = 1 Then CambiarEstado(S_ATQ2)
				If r = 2 Then CambiarEstado(S_ATQ3)
			End If
			
		Case S_ATQ1
			' Triple disparo en abanico
			atacando = True : velX = 0
			If timerEstado = 15 Then
				Dim v1 As Float = IIf(faseActual = 2, 10, 8)
				Dim d1 As Float = IIf(miraDerecha, 1, -1)
				LanzarP(mundoX + BW/2, mundoY + BH*0.3, v1*d1, 0, False, 3)
				LanzarP(mundoX + BW/2, mundoY + BH*0.3, v1*d1*0.7, -v1*0.5, False, 3)
				LanzarP(mundoX + BW/2, mundoY + BH*0.3, v1*d1*0.7,  v1*0.5, False, 3)
				If faseActual = 2 Then
					LanzarP(mundoX + BW/2, mundoY + BH*0.3, -v1*d1, 0, False, 3)
				End If
			End If
			If timerEstado >= 30 Then CambiarEstado(S_IDLE)
			
		Case S_ATQ2
			' Salto + aplastamiento + ondas rastreras
			atacando = True
			If timerEstado = 1 Then
				velY = -20 : velX = IIf(miraDerecha, 5, -5)
			End If
			If (onGround And timerEstado > 5) Or timerEstado >= 60 Then
				velX = 0
				LanzarP(mundoX + BW/2, SUELO_Y - 14,  10, 0, True, 5)
				LanzarP(mundoX + BW/2, SUELO_Y - 14, -10, 0, True, 5)
				If faseActual = 2 Then
					LanzarP(mundoX + BW/2, SUELO_Y - 14,  7, 0, True, 4)
					LanzarP(mundoX + BW/2, SUELO_Y - 14, -7, 0, True, 4)
				End If
				CambiarEstado(S_VULN)
			End If
			
		Case S_ATQ3
			' Explosión radial (8 proyectiles en fase 1, 12 en fase 2)
			atacando = True : velX = 0
			If timerEstado = 10 Then
				Dim cant As Int   = IIf(faseActual = 2, 12, 8)
				Dim spd  As Float = IIf(faseActual = 2, 8, 6)
				Dim cx   As Float = mundoX + BW / 2
				Dim cy   As Float = mundoY + BH / 2
				Dim k As Int
				For k = 0 To cant - 1
					Dim ang As Float = k * (6.28318 / cant)
					LanzarP(cx, cy, Cos(ang) * spd, Sin(ang) * spd, False, 3)
				Next
			End If
			If timerEstado >= 28 Then CambiarEstado(S_IDLE)
			
		Case S_VULN
			vulnerable = True : velX = 0
			If timerEstado >= tVuln Then
				vulnerable = False : CambiarEstado(S_IDLE)
			End If
	End Select
End Sub

' ────────────────────────────────────────────────────────────
'  HELPERS
' ────────────────────────────────────────────────────────────
Private Sub CambiarEstado(nuevo As Int)
	estadoActual = nuevo
	timerEstado  = 0
End Sub

Private Sub LanzarP(x As Float, y As Float, vx As Float, vy As Float, _
                    rastrero As Boolean, dano As Int)
	Dim p As Map : p.Initialize
	p.Put("x",        x)
	p.Put("y",        IIf(rastrero, SUELO_Y - 14, y))
	p.Put("velX",     vx)
	p.Put("velY",     vy)
	p.Put("rastrero", rastrero)
	p.Put("dano",     dano)
	proyectilesBoss.Add(p)
End Sub

Private Sub LanzarPMagma(x As Float, y As Float, vx As Float, vy As Float, dano As Int, rebotes As Int)
	Dim p As Map : p.Initialize
	p.Put("x",        x)
	p.Put("y",        y)
	p.Put("velX",     vx)
	p.Put("velY",     vy)
	p.Put("rastrero", False)
	p.Put("dano",     dano)
	p.Put("magma",    True)
	p.Put("rebote",   rebotes)
	proyectilesBoss.Add(p)
End Sub

Private Sub AABB(ax As Float, ay As Float, aw As Int, ah As Int, _
                 bx As Float, by As Float, anchoB As Int, altoB As Int) As Boolean
	Dim aL As Float = ax + aw * 0.22
	Dim aR As Float = ax + aw * 0.78
	Dim aT As Float = ay + ah * 0.15
	Dim aB As Float = ay + ah * 0.96

	Dim bL As Float = bx + anchoB * 0.15
	Dim bR As Float = bx + anchoB * 0.85
	Dim bT As Float = by + altoB * 0.10
	Dim bB As Float = by + altoB * 0.96

	If aL > bR Then Return False
	If aR < bL Then Return False
	If aT > bB Then Return False
	If aB < bT Then Return False
	Return True
End Sub

Public Sub RecibirDanoElemental(cantidad As Int, elemento As String) As Int
	If Not(vivo) Or estadoActual = S_MUERTO Then Return 0

	Dim danoFinal As Int = cantidad

	' Debilidad Elemental de Burn Dinorex contra HIELO
	If tipo = TIPO_DINOREX And elemento = "HIELO" Then
		danoFinal = Max(1, Round(cantidad * 1.5))
		' Cancelar ataque en curso y provocar aturdimiento
		If estadoActual = S_LANZALLAMAS Or estadoActual = S_ROCKET_RUSH Or estadoActual = S_SALTO_STOMP Or estadoActual = S_OVERDRIVE Then
			CambiarEstado(S_VULN)
			vulnerable = True
			atacando   = False
			velX = 0
		End If
	End If

	RecibirDano(danoFinal)
	Return danoFinal
End Sub

Public Sub RecibirDano(cantidad As Int)
	If Not(vivo) Or estadoActual = S_MUERTO Then Return
	HP = HP - cantidad
	If HP <= 0 Then
		HP   = 0
		vivo = False
		CambiarEstado(S_MUERTO)
		timerMuerte = 0
	End If
End Sub

Public Sub GetTimerMuerte As Int
	Return timerMuerte
End Sub

Public Sub GetFase As Int
	Return faseActual
End Sub