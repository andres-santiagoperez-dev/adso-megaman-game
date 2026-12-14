B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ============================================================
' ClaseParticulas.bas
' Responsabilidad ÚNICA: efectos visuales de partículas
' Estrellas de 4 puntas estilo Mega Man X clásico (8-bit/16-bit)
' ============================================================

Sub Class_Globals
	Private particulas As List   ' lista de Maps con cada partícula
End Sub

Public Sub Initialize
	particulas.Initialize
End Sub

' ============================================================
' EXPLOSIÓN DE MUERTE — estilo Mega Man X original:
'   1) Flash blanco instantáneo (el "pop" de luz)
'   2) Primer anillo de 10 estrellas — sale inmediato
'   3) Segundo anillo de 8 estrellas — sale 8 ticks después
'      (el clásico "doble pop" de las explosiones de la saga)
' ============================================================
Public Sub CrearExplosionMuerte(x As Float, y As Float)

	' --- Flash blanco inicial ---
	Dim flash As Map
	flash.Initialize
	flash.Put("tipo", 2)        ' 2 = flash circular que se desvanece
	flash.Put("x", x)
	flash.Put("y", y)
	flash.Put("vida", 8)        ' dura 8 ticks (~0.13 segundos)
	flash.Put("vidaInicial", 8)
	flash.Put("size", 45)
	flash.Put("delay", 0)
	particulas.Add(flash)

	' --- Primer anillo: explota de inmediato ---
	CrearAnilloEstrellas(x, y, 10, 0, 4, 7)

	' --- Segundo anillo: retrasado para el efecto "doble pop" ---
	CrearAnilloEstrellas(x, y, 8, 8, 3, 5)

End Sub

' ============================================================
' Crea un anillo de N estrellas repartidas uniformemente
' en 360 grados, cada una con velocidad ligeramente aleatoria
' ============================================================
Private Sub CrearAnilloEstrellas(x As Float, y As Float, cantidad As Int, _
                                   retraso As Int, velMin As Float, velMax As Float)
	Dim i As Int
	For i = 0 To cantidad - 1

		' Repartir ángulos uniformemente + un poco de ruido natural
		Dim anguloBase As Float = (360.0 / cantidad) * i + Rnd(-10, 10)
		Dim anguloRad  As Float = anguloBase * cPI / 180

		' Velocidad aleatoria dentro del rango (truco para decimales con Rnd)
		Dim vel As Float = Rnd(velMin * 10, velMax * 10) / 10

		Dim p As Map
		p.Initialize
		p.Put("tipo", 1)              ' 1 = estrella de 4 puntas
		p.Put("x", x)
		p.Put("y", y)
		p.Put("velX", Cos(anguloRad) * vel)
		p.Put("velY", Sin(anguloRad) * vel - 1.5)   ' leve impulso hacia arriba
		p.Put("vida", 55)
		p.Put("vidaInicial", 55)
		p.Put("size", Rnd(7, 13))     ' tamaño inicial de la estrella
		p.Put("rot", Rnd(0, 360))     ' rotación inicial aleatoria
		p.Put("rotVel", Rnd(-12, 12)) ' velocidad de giro — efecto brillo
		' Alterna blanco y cyan claro — paleta clásica de X
		p.Put("col", IIf(i Mod 2 = 0, Colors.White, Colors.RGB(150, 230, 255)))
		p.Put("delay", retraso)

		particulas.Add(p)
	Next
End Sub

' ============================================================
' CHISPAS DE IMPACTO — cuando un disparo golpea algo
' Mismo tipo de estrella, ráfaga única, más pequeña y rápida
' ============================================================
Public Sub CrearImpacto(x As Float, y As Float, colorBase As Int)

	Dim cantidad As Int = 5
	Dim i As Int
	For i = 0 To cantidad - 1
		Dim anguloRad As Float = Rnd(0, 360) * cPI / 180
		Dim vel       As Float = Rnd(20, 45) / 10

		Dim p As Map
		p.Initialize
		p.Put("tipo", 1)
		p.Put("x", x)
		p.Put("y", y)
		p.Put("velX", Cos(anguloRad) * vel)
		p.Put("velY", Sin(anguloRad) * vel)
		p.Put("vida", 16)             ' muy corta — chispa rápida
		p.Put("vidaInicial", 16)
		p.Put("size", Rnd(4, 7))
		p.Put("rot", Rnd(0, 360))
		p.Put("rotVel", Rnd(-20, 20))
		p.Put("col", colorBase)
		p.Put("delay", 0)

		particulas.Add(p)
	Next

End Sub

' ============================================================
' CHISPAS DE ESCALADA EN PARED (Wall Slide Sparks)
' ============================================================
Public Sub CrearChispasPared(x As Float, y As Float, dirHaciaDerecha As Boolean)
	Dim p As Map
	p.Initialize
	p.Put("tipo", 1)
	p.Put("x", x + Rnd(-2dip, 2dip))
	p.Put("y", y + Rnd(-2dip, 2dip))
	Dim vx As Float = IIf(dirHaciaDerecha, Rnd(15, 38) / 10.0, -Rnd(15, 38) / 10.0)
	p.Put("velX", vx)
	p.Put("velY", -Rnd(10, 35) / 10.0)   ' chisporroteo hacia arriba
	p.Put("vida", Rnd(8, 14))
	p.Put("vidaInicial", 14)
	p.Put("size", Rnd(4, 8))
	p.Put("rot", Rnd(0, 360))
	p.Put("rotVel", Rnd(-20, 20))
	p.Put("col", Colors.RGB(255, Rnd(180, 240), 40))   ' Chispas doradas/naranjas
	p.Put("delay", 0)
	particulas.Add(p)
End Sub

' ============================================================
' Update — llamar UNA vez por tick desde el game loop principal
' ============================================================
Public Sub Update
	Dim i As Int
	For i = particulas.Size - 1 To 0 Step -1

		Dim p     As Map = particulas.Get(i)
		Dim tipo  As Int = p.Get("tipo")
		Dim delay As Int = p.Get("delay")

		' Si todavía está en espera (segundo anillo), solo contar el retraso
		If delay > 0 Then
			p.Put("delay", delay - 1)
			Continue
		End If

		' Las estrellas se mueven con gravedad leve y rotan
		If tipo = 1 Then
			Dim velX As Float = p.Get("velX")
			Dim velY As Float = p.Get("velY") + 0.15   ' gravedad leve
			Dim x    As Float = p.Get("x") + velX
			Dim y    As Float = p.Get("y") + velY
			Dim rot  As Float = p.Get("rot") + p.Get("rotVel")

			p.Put("velY", velY)
			p.Put("x", x)
			p.Put("y", y)
			p.Put("rot", rot)
		End If
		' El flash (tipo 2) no se mueve — solo se desvanece

		Dim vida As Int = p.Get("vida") - 1
		p.Put("vida", vida)

		If vida <= 0 Then particulas.RemoveAt(i)
	Next
End Sub

' ============================================================
' Draw — dibuja todas las partículas activas
' ============================================================
Public Sub Draw(cvs As Canvas, camX As Float)
	Dim i As Int
	For i = 0 To particulas.Size - 1

		Dim p     As Map = particulas.Get(i)
		Dim delay As Int = p.Get("delay")
		If delay > 0 Then Continue   ' aún no es visible, sigue en espera

		Dim tipo    As Int   = p.Get("tipo")
		Dim x       As Float = p.Get("x") - camX
		Dim y       As Float = p.Get("y")
		Dim vida    As Int   = p.Get("vida")
		Dim vidaIni As Int   = p.Get("vidaInicial")

		If tipo = 1 Then
			' --- Estrella de 4 puntas ---
			Dim sizeBase As Float = p.Get("size")
			' Se va achicando con el tiempo pero nunca desaparece de golpe
			Dim frac       As Float = Max(0.2, vida / vidaIni)
			Dim sizeActual As Float = sizeBase * frac

			Dim colBase As Int = p.Get("col")
			' Parpadeo clásico 8-bit: alterna su color con blanco cada 2 ticks
			Dim colFinal As Int = IIf((vida Mod 4) < 2, colBase, Colors.White)

			DibujarEstrella(cvs, x, y, sizeActual, p.Get("rot"), colFinal)

		Else If tipo = 2 Then
			' --- Flash circular que se desvanece ---
			Dim alpha     As Int   
			alpha = Min(255, Abs(255.0 * vida / vidaIni))
			Dim sizeFlash As Float = p.Get("size")
			cvs.DrawCircle(x, y, sizeFlash, Colors.ARGB(alpha, 255, 255, 255), True, 0)
		End If

	Next
End Sub

' ============================================================
' DibujarEstrella — dibuja una estrella de 4 puntas (8 vértices)
' Es la forma característica de las explosiones de Mega Man X.
' Alterna vértices externos (puntas) e internos (valles).
' ============================================================
Private Sub DibujarEstrella(cvs As Canvas, cx As Float, cy As Float, _
                              radioOuter As Float, rotGrados As Float, col As Int)

	Dim radioInner As Float = radioOuter * 0.4   ' qué tan "afilada" es la estrella

	Dim path As Path
	Dim primeraX As Float
	Dim primeraY As Float

	Dim i As Int
	For i = 0 To 7
		' 8 vértices a 45 grados cada uno — alternando punta y valle
		Dim anguloRad As Float = (rotGrados + i * 45) * cPI / 180
		Dim r As Float = IIf(i Mod 2 = 0, radioOuter, radioInner)

		Dim px As Float = cx + Cos(anguloRad) * r
		Dim py As Float = cy + Sin(anguloRad) * r

		If i = 0 Then
			path.Initialize(px, py)
			primeraX = px
			primeraY = py
		Else
			path.LineTo(px, py)
		End If
	Next

	path.LineTo(primeraX, primeraY)   ' cerrar la figura
	cvs.DrawPath(path, col, True, 0)

End Sub

' ============================================================
' Útil para que Main sepa si ya terminó toda la secuencia visual
' ============================================================
Public Sub HayParticulasActivas As Boolean
	Return particulas.Size > 0
End Sub