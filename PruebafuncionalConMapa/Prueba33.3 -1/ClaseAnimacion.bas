B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ============================================================
' ClaseAnimacion.bas
' Responsabilidad: gestionar un ciclo de animación completo
' para UN estado de UN objeto del juego.
' Realiza volteo horizontal espejo 100% automático en memoria.
' ============================================================

Sub Class_Globals

	' La spritesheet original (frames mirando a la derecha)
	Private sheet         As Bitmap
	' La versión espejo (frames mirando a la izquierda)
	Private sheetFlipped  As Bitmap
	Private flipListo     As Boolean = False

	' Medidas de UN frame dentro de la spritesheet
	Private frameAncho    As Int = 0
	Private frameAlto     As Int = 0
	Private totalFrames   As Int = 1

	' Control de avance de frames
	Private frameActual   As Int = 0    ' qué frame se muestra ahora
	Private contador      As Int = 0    ' ticks acumulados en este frame
	Private ticksPorFrame As Int = 8   ' cada cuántos ticks cambia el frame
	Private rSrc          As Rect
	Private rSrcFlipped   As Rect
	Private esCiclica     As Boolean = True

End Sub

' ============================================================
' Initialize — inicializa la animación y precalcula el espejo
' ============================================================
Public Sub Initialize(imagen As Bitmap, fAncho As Int, fAlto As Int, _
                       numFrames As Int, velocidad As Int)
	sheet         = imagen
	frameAncho    = fAncho
	frameAlto     = fAlto
	totalFrames   = numFrames
	ticksPorFrame = velocidad
	frameActual   = 0
	contador      = 0
	esCiclica     = True

	rSrc.Initialize(0, 0, 0, 0)
	rSrcFlipped.Initialize(0, 0, 0, 0)
	PreCalcularFlip
End Sub

' ============================================================
' PreCalcularFlip — invierte la spritesheet horizontalmente
' usando Matrix con tipos Float explícitos para JavaObject.
' ============================================================
Private Sub PreCalcularFlip
	If sheet = Null Then Return
	If sheet.IsInitialized = False Then Return

	Try
		Dim mat As JavaObject
		mat.InitializeNewInstance("android.graphics.Matrix", Null)

		' Declarar variables de tipo Float explícito para evitar error de reflexión en Android
		Dim sx As Float = -1.0
		Dim sy As Float = 1.0
		Dim dx As Float = sheet.Width
		Dim dy As Float = 0.0

		mat.RunMethod("setScale", Array As Object(sx, sy))
		mat.RunMethod("postTranslate", Array As Object(dx, dy))

		Dim fabrica As JavaObject
		fabrica.InitializeStatic("android.graphics.Bitmap")

		Dim x0 As Int = 0
		Dim y0 As Int = 0
		Dim w  As Int = sheet.Width
		Dim h  As Int = sheet.Height
		Dim filter As Boolean = False

		sheetFlipped = fabrica.RunMethod("createBitmap", _
            Array As Object(sheet, x0, y0, w, h, mat, filter))

		flipListo = True
		Log("Flip precalculado con EXITO para sheet de " & sheet.Width & "x" & sheet.Height)
	Catch
		Log("ERROR en PreCalcularFlip: " & LastException.Message)
		sheetFlipped = sheet
		flipListo    = True
	End Try
End Sub

' ============================================================
' Update — llamar UNA vez por tick en el game loop.
' Avanza el contador y cambia de frame cuando corresponde.
' ============================================================
Public Sub Update
	contador = contador + 1

	If contador >= ticksPorFrame Then
		contador    = 0
		frameActual = frameActual + 1

		' Cuando termina el último frame, reinicia el ciclo o se detiene en el último frame
		If frameActual >= totalFrames Then
			If esCiclica Then
				frameActual = 0
			Else
				frameActual = totalFrames - 1
			End If
		End If
	End If
End Sub

' ============================================================
' Reiniciar — llamar cada vez que cambia el estado del personaje.
' ============================================================
Public Sub Reiniciar
	frameActual = 0
	contador    = 0
End Sub

Public Sub SetLoop(ciclica As Boolean)
	esCiclica = ciclica
End Sub

Public Sub EsFinAnimacion As Boolean
	Return (esCiclica = False And frameActual >= totalFrames - 1)
End Sub

' ============================================================
' Draw — dibuja el frame actual en el canvas.
'
' Parámetros:
'   cvs          → el canvas donde se dibuja
'   destRect     → el Rect de destino en pantalla (posición + tamaño)
'   miraDerecha  → True = sprite normal | False = sprite espejo
' ============================================================
Public Sub Draw(cvs As Canvas, destRect As Rect, miraDerecha As Boolean)
	If sheet = Null Or sheet.IsInitialized = False Then Return

	If miraDerecha Then
		' Mirando a la derecha: recorte estándar (zero-allocations)
		Dim srcX As Int = frameActual * frameAncho
		rSrc.Left = srcX : rSrc.Top = 0 : rSrc.Right = srcX + frameAncho : rSrc.Bottom = frameAlto
		cvs.DrawBitmap(sheet, rSrc, destRect)
	Else
		' Mirando a la izquierda: usar la spritesheet invertida (zero-allocations)
		If sheetFlipped <> Null And sheetFlipped.IsInitialized Then
			Dim srcXFlipped As Int = (totalFrames - 1 - frameActual) * frameAncho
			rSrcFlipped.Left = srcXFlipped : rSrcFlipped.Top = 0 : rSrcFlipped.Right = srcXFlipped + frameAncho : rSrcFlipped.Bottom = frameAlto
			cvs.DrawBitmap(sheetFlipped, rSrcFlipped, destRect)
		Else
			Dim srcXFall As Int = frameActual * frameAncho
			rSrc.Left = srcXFall : rSrc.Top = 0 : rSrc.Right = srcXFall + frameAncho : rSrc.Bottom = frameAlto
			cvs.DrawBitmap(sheet, rSrc, destRect)
		End If
	End If
End Sub

' ============================================================
' Getters — para que el renderizador pueda leer dimensiones
' ============================================================
Public Sub GetFrameAncho As Int 
	 Return frameAncho 
End Sub
Public Sub GetFrameAlto  As Int
	 Return frameAlto
End Sub

Public Sub IsInitialized As Boolean
	If sheet = Null Then Return False
	Return sheet.IsInitialized
End Sub

