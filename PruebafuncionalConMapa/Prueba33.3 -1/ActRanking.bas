B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=13.4
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: True
	#IncludeTitle: False
#End Region
' ============================================================
' ActRanking.bas
' Responsabilidad ÚNICA: mostrar la tabla de mejores puntajes
' ============================================================

Sub Process_Globals
End Sub

Sub Globals
	Private lblTituloRanking As Label
	Private lvRanking As ListView
	Private btnVolver As Button
End Sub

Sub Activity_Create(FirstTime As Boolean)
	Activity.LoadLayout("ranking")
	CargarRanking
	btnVolver.Color = Colors.Transparent
	lvRanking.SingleLineLayout.Label.TextColor = Colors.RGB(0, 255, 255)
	lvRanking.SingleLineLayout.Label.TextSize = 18
End Sub

' ============================================================
' Lee el ranking desde la base de datos y lo muestra
' Cada fila: "1. nombreUsuario"  /  "Puntaje: 1500"
' ============================================================
Private Sub CargarRanking
	lvRanking.Clear

	Dim datos As List = Starter.MiDB.ObtenerRanking

	If datos.Size = 0 Then
		lvRanking.AddSingleLine("Todavía no hay puntajes registrados")
		Return
	End If

	Dim i As Int
	For i = 0 To datos.Size - 1
		Dim fila    As Map    = datos.Get(i)
		Dim usuario As String = fila.Get("usuario")
		Dim puntaje As Int    = fila.Get("puntaje")

		Dim posicion   As Int    = i + 1
		Dim lineaTitulo As String = posicion & ".  " & usuario
		Dim lineaSub As String = "Puntaje: " & FormatearScore(puntaje)

		lvRanking.AddTwoLines(lineaTitulo, lineaSub)
	Next
End Sub
Private Sub FormatearScore(score As Int) As String
	Dim s As String = score
	Do While s.Length < 7
		s = "0" & s
	Loop
	Return s
End Sub
Sub btnVolver_Click
	StartActivity(Main)
	Activity.Finish
End Sub

Sub Activity_Resume
End Sub

Sub Activity_Pause (UserClosed As Boolean)
End Sub