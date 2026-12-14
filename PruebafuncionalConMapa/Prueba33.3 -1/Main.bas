B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=13.4
@EndOfDesignText@
#Region  Project Attributes 
	#ApplicationLabel: MegaManX
	#VersionCode: 1
	#VersionName: 1.0
	#SupportedOrientations: landscape
	#CanInstallToExternalStorage: False
#End Region

#Region  Activity Attributes 
	#FullScreen: True
	#IncludeTitle: False
#End Region

Sub Process_Globals
	Private xui As XUI
End Sub

Sub Globals
	Private txtUsuario    As EditText
	Private txtPassword   As EditText
	Private btnLogin      As Button
	Private btnRegistrar  As Button
	Private lblMensaje    As Label
	Private lvRanking     As B4XView
	Private btnVerRanking As Button

	' --- Modal In-App del Tutorial (Estilo Cuphead) ---
	Private pnlModalTutorial   As Panel
	Private btnElegirTutorial  As Button
	Private btnSaltarTutorial  As Button
	Private lblModoEnModal     As Label
	Private btnConfig          As Button
End Sub

Sub Activity_Create(FirstTime As Boolean)
	Activity.LoadLayout("login")
	btnLogin.Color = Colors.Transparent
	btnRegistrar.Color = Colors.Transparent
	btnVerRanking.Color = Colors.Transparent

	CrearControlesPreLogin
	CrearModalTutorialInApp
	btnConfig.BringToFront
End Sub

Private Sub CrearControlesPreLogin
	btnConfig.Initialize("btnConfig")
	btnConfig.Text = "⚙"
	btnConfig.TextSize = 22
	btnConfig.Gravity = Gravity.CENTER
	btnConfig.Typeface = Typeface.DEFAULT_BOLD

	' Posición exacta en la esquina superior derecha:
	Dim tamanoBtn As Int = 44dip
	Dim margenX As Int = 100%x - tamanoBtn - 14dip
	Dim margenY As Int = 14dip
	Activity.AddView(btnConfig, margenX, margenY, tamanoBtn, tamanoBtn)
	btnConfig.BringToFront

	ActualizarEstiloBotonConfig
End Sub

Sub ActualizarEstiloBotonConfig
	Dim cd As ColorDrawable
	If Starter.modoControl = "MANDO" Then
		' Verde neón estilo terminal cuando el gamepad está activo
		cd.Initialize2(Colors.RGB(15, 60, 30), 10dip, 2dip, Colors.RGB(50, 255, 120))
		btnConfig.TextColor = Colors.RGB(50, 255, 120)
	Else
		' Azul ciberespacio cuando los controles táctiles están activos
		cd.Initialize2(Colors.RGB(15, 35, 75), 10dip, 2dip, Colors.RGB(0, 220, 255))
		btnConfig.TextColor = Colors.RGB(0, 220, 255)
	End If
	btnConfig.Background = cd
End Sub

Sub btnConfig_Click
	If Starter.modoControl = "MANDO" Then
		Starter.modoControl = "TACTIL"
		ToastMessageShow("Modo de control: TÁCTIL (Botones virtuales en pantalla)", False)
	Else
		Starter.modoControl = "MANDO"
		ToastMessageShow("Modo de control: MANDO (Gamepad Bluetooth / USB activo)", False)
	End If
	ActualizarEstiloBotonConfig
End Sub

Sub btnLogin_Click
	Dim usuario  As String = txtUsuario.Text.Trim
	Dim password As String = txtPassword.Text

	If usuario = "" Or password = "" Then
		lblMensaje.Text = "Completa usuario y contraseña"
		Return
	End If

	If Starter.MiDB.ValidarLogin(usuario, password) Then
		Starter.usuarioActual = usuario
		Starter.CargarPerksUsuario(usuario)
		lblMensaje.TextColor = Colors.Green
		lblMensaje.Text = "¡Bienvenido!"
		MostrarModalTutorialInApp
	Else
		lblMensaje.TextColor = Colors.Red
		lblMensaje.Text = "Usuario o contraseña incorrectos"
	End If
End Sub

Sub btnRegistrar_Click
	Dim usuario  As String = txtUsuario.Text.Trim
	Dim password As String = txtPassword.Text

	Dim errorMsg As String = Starter.MiDB.Registrar(usuario, password)

	If errorMsg = "" Then
		Starter.usuarioActual = usuario
		Starter.CargarPerksUsuario(usuario)
		lblMensaje.TextColor = Colors.Green
		lblMensaje.Text = "Cuenta creada. ¡Bienvenido!"
		MostrarModalTutorialInApp
	Else
		lblMensaje.TextColor = Colors.Red
		lblMensaje.Text = errorMsg
	End If
End Sub

Private Sub MostrarModalTutorialInApp
	Dim p As Phone
	p.HideKeyboard(Activity)
	If Starter.modoControl = "MANDO" Then
		lblModoEnModal.Text = "CONTROL ACTIVO: MANDO FISICO (PLAYSTATION)"
		lblModoEnModal.TextColor = Colors.RGB(100, 255, 150)
	Else
		lblModoEnModal.Text = "CONTROL ACTIVO: PANTALLA TACTIL"
		lblModoEnModal.TextColor = Colors.RGB(140, 220, 255)
	End If
	pnlModalTutorial.Visible = True
	pnlModalTutorial.BringToFront
End Sub

Private Sub CrearModalTutorialInApp
	pnlModalTutorial.Initialize("pnlModalTutorial")
	pnlModalTutorial.Color = Colors.ARGB(225, 10, 14, 22)
	pnlModalTutorial.Visible = False
	Activity.AddView(pnlModalTutorial, 0, 0, 100%x, 100%y)

	Dim cardW As Int = Min(520dip, 90%x)
	Dim cardH As Int = Min(260dip, 88%y)
	Dim cardX As Int = (100%x - cardW) / 2
	Dim cardY As Int = (100%y - cardH) / 2

	Dim pnlCard As Panel : pnlCard.Initialize("")
	Dim cdCard As ColorDrawable
	cdCard.Initialize2(Colors.RGB(28, 32, 44), 14dip, 3dip, Colors.RGB(255, 215, 0))
	pnlCard.Background = cdCard
	pnlModalTutorial.AddView(pnlCard, cardX, cardY, cardW, cardH)

	' Titulo
	Dim lblTitulo As Label : lblTitulo.Initialize("")
	lblTitulo.Text = "CENTRO DE ENTRENAMIENTO // MODO CUPHEAD"
	lblTitulo.Typeface = Typeface.DEFAULT_BOLD
	lblTitulo.TextSize = 14.5
	lblTitulo.TextColor = Colors.RGB(255, 215, 0)
	lblTitulo.Gravity = Gravity.CENTER
	pnlCard.AddView(lblTitulo, 10dip, 12dip, cardW - 20dip, 28dip)

	' Linea divisoria
	Dim pnlLine As Panel : pnlLine.Initialize("")
	pnlLine.Color = Colors.RGB(0, 160, 220)
	pnlCard.AddView(pnlLine, 30dip, 42dip, cardW - 60dip, 2dip)

	' Descripcion
	Dim lblDesc As Label : lblDesc.Initialize("")
	lblDesc.Text = "Deseas jugar el tutorial didactico estilo Cuphead para aprender a moverte, saltar sobre cubos, escalar muros cilindricos con Wall Kick, disparar con el Buster y usar el Giga Attack?" & CRLF & CRLF & "Si ya dominas los controles, puedes saltar directamente a la campana oficial (Nivel 0: Autopista Central)."
	lblDesc.Typeface = Typeface.DEFAULT
	lblDesc.TextSize = 11.5
	lblDesc.TextColor = Colors.RGB(215, 225, 240)
	lblDesc.Gravity = Gravity.CENTER_HORIZONTAL + Gravity.TOP
	pnlCard.AddView(lblDesc, 20dip, 48dip, cardW - 40dip, 110dip)

	' Indicador de control activo en el modal
	lblModoEnModal.Initialize("")
	lblModoEnModal.Typeface = Typeface.DEFAULT_BOLD
	lblModoEnModal.TextSize = 10.5
	lblModoEnModal.Gravity = Gravity.CENTER_HORIZONTAL
	pnlCard.AddView(lblModoEnModal, 20dip, 164dip, cardW - 40dip, 22dip)

	' Boton SI JUGAR TUTORIAL
	btnElegirTutorial.Initialize("btnElegirTutorial")
	btnElegirTutorial.Text = "SI, JUGAR TUTORIAL"
	btnElegirTutorial.Typeface = Typeface.DEFAULT_BOLD
	btnElegirTutorial.TextSize = 12.5
	btnElegirTutorial.TextColor = Colors.White
	Dim cdBtnTut As ColorDrawable
	cdBtnTut.Initialize2(Colors.RGB(0, 150, 220), 8dip, 2dip, Colors.White)
	btnElegirTutorial.Background = cdBtnTut

	' Boton NO SALTAR
	btnSaltarTutorial.Initialize("btnSaltarTutorial")
	btnSaltarTutorial.Text = "NO, SALTAR AL NIVEL 0"
	btnSaltarTutorial.Typeface = Typeface.DEFAULT_BOLD
	btnSaltarTutorial.TextSize = 12.5
	btnSaltarTutorial.TextColor = Colors.White
	Dim cdBtnSkip As ColorDrawable
	cdBtnSkip.Initialize2(Colors.RGB(160, 50, 30), 8dip, 2dip, Colors.RGB(220, 100, 80))
	btnSaltarTutorial.Background = cdBtnSkip

	Dim btnW As Int = (cardW - 55dip) / 2
	Dim btnH As Int = 46dip
	Dim btnY As Int = cardH - btnH - 12dip
	pnlCard.AddView(btnElegirTutorial, 20dip, btnY, btnW, btnH)
	pnlCard.AddView(btnSaltarTutorial, cardW - btnW - 20dip, btnY, btnW, btnH)
End Sub

Sub btnElegirTutorial_Click
	pnlModalTutorial.Visible = False
	Starter.modoTutorialCuphead = True
	IrAPantallaDeCarga
End Sub

Sub btnSaltarTutorial_Click
	pnlModalTutorial.Visible = False
	Starter.modoTutorialCuphead = False
	Starter.nivelActual = 0
	IrAPantallaDeCarga
End Sub

Private Sub IrAPantallaDeCarga
	StartActivity(ActCargando)
	Activity.Finish
End Sub

Sub Activity_Resume
	If btnConfig.IsInitialized Then
		ActualizarEstiloBotonConfig
		btnConfig.BringToFront
	End If
End Sub

Sub Activity_Pause (UserClosed As Boolean)
End Sub

Private Sub btnVerRanking_Click
	StartActivity(ActRanking)
	Activity.Finish
End Sub