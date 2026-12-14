B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=13.4
@EndOfDesignText@
' ============================================================
' GestorAudio.bas
' Especialista en Audio, Efectos de Sonido y Game Feel (Juice)
'
' Arquitectura centralizada de sonido:
' 1. SoundPool nativo de Android (baja latencia para SFX)
' 2. MediaPlayer nativo de Android (música en streaming, looping y ducking)
' 3. Control de prioridades y cooldown por sonido para evitar saturación caótica
' 4. Manejo seguro con degradación limpia si un archivo .ogg aún no está en Files/
' ============================================================
Sub Process_Globals
	Private spNative           As JavaObject
	Private mpNative           As JavaObject
	Private assetManager       As JavaObject
	Private sonidosCargados    As Map
	Private cooldownSonidos    As Map
	Private audioInicializado  As Boolean = False
	Private duckingActivo      As Boolean = False

	' Ajustes de volumen
	Public sfxVolumen          As Float   = 1.0
	Public bgmVolumenBase      As Float   = 0.75
	Public bgmVolumenActual    As Float   = 0.75
	Public audioMuted          As Boolean = False

	' Cooldown mínimo entre disparos repetidos del mismo SFX (en milisegundos)
	Private Const COOLDOWN_DEFAULT_MS As Long = 50

	' Constantes de SFX clave
	Public Const SFX_PUERTA_ABRIR  As String = "sfx_puerta_abrir"
	Public Const SFX_PUERTA_CERRAR As String = "sfx_puerta_cerrar"
	Public Const SFX_BUSTER         As String = "sfx_buster"
	Public Const SFX_CHARGED        As String = "sfx_charged"
	Public Const SFX_JUMP           As String = "sfx_jump"
	Public Const SFX_DASH           As String = "sfx_dash"
	Public Const SFX_HURT           As String = "sfx_hurt"
	Public Const SFX_BOSS_EXPLODE   As String = "sfx_boss_explode"
	Public Const SFX_LOW_HEALTH     As String = "sfx_low_health"
	Public Const SFX_DINOREX_ROAR   As String = "sfx_dinorex_roar"
	Public Const SFX_FLAMETHROWER   As String = "sfx_flamethrower"
	Public Const SFX_ROCKET_RUSH    As String = "sfx_rocket_rush"
	Public Const SFX_WALL_SMASH     As String = "sfx_wall_smash"
	Public Const SFX_DINOREX_STOMP  As String = "sfx_dinorex_stomp"
	Public Const SFX_CURSOR         As String = "sfx_cursor"
	Public Const SFX_STAGE_START    As String = "sfx_stage_start"
	Public Const SFX_ERROR          As String = "sfx_error" 

	' Estado de la pista de fondo
	Private musicaActual       As String  = ""
	Private musicaEnPausa      As Boolean = False
End Sub

' ============================================================
' Inicializar — configura SoundPool nativo y precarga los SFX
' ============================================================
Public Sub Inicializar
	If audioInicializado Then Return

	If sonidosCargados.IsInitialized = False Then sonidosCargados.Initialize
	If cooldownSonidos.IsInitialized = False Then cooldownSonidos.Initialize

	Try
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		assetManager = ctxt.RunMethod("getAssets", Null)

		' Crear SoundPool nativo optimizado para juegos con AudioAttributes (API 21+)
		Try
			Dim builder As JavaObject
			builder.InitializeNewInstance("android.media.SoundPool$Builder", Null)
			builder.RunMethod("setMaxStreams", Array(12))

			Dim attrBuilder As JavaObject
			attrBuilder.InitializeNewInstance("android.media.AudioAttributes$Builder", Null)
			attrBuilder.RunMethod("setUsage", Array(14))           ' USAGE_GAME
			attrBuilder.RunMethod("setContentType", Array(4))     ' CONTENT_TYPE_SONIFICATION
			Dim attrs As Object = attrBuilder.RunMethod("build", Null)

			builder.RunMethod("setAudioAttributes", Array(attrs))
			spNative = builder.RunMethod("build", Null)
		Catch
			' Fallback para compatibilidad legacy
			spNative.InitializeNewInstance("android.media.SoundPool", Array(12, 3, 0))
		End Try

		' Precargar banco estándar de SFX
		PrecargarBancoEstandar

		audioInicializado = True
		Log("[GestorAudio] Motor de audio nativo inicializado correctamente")
	Catch
		Log("[GestorAudio] Error inicializando motor de audio: " & LastException.Message)
	End Try
End Sub

' ============================================================
' Precarga del banco básico de efectos de sonido
' ============================================================
Private Sub PrecargarBancoEstandar
	CargarSfx(SFX_PUERTA_ABRIR,  "sfx_puerta_abrir.ogg")
	CargarSfx(SFX_PUERTA_CERRAR, "sfx_puerta_cerrar.ogg")
	CargarSfx(SFX_BUSTER,         "sfx_buster.ogg")
	CargarSfx(SFX_CHARGED,        "sfx_charged.ogg")
	CargarSfx(SFX_JUMP,           "sfx_jump.ogg")
	CargarSfx(SFX_DASH,           "sfx_dash.ogg")
	CargarSfx(SFX_HURT,           "sfx_hurt.ogg")
	CargarSfx(SFX_BOSS_EXPLODE,   "sfx_boss_explode.ogg")
	CargarSfx(SFX_LOW_HEALTH,     "sfx_low_health.ogg")
	CargarSfx(SFX_DINOREX_ROAR,   "sfx_dinorex_roar.ogg")
	CargarSfx(SFX_FLAMETHROWER,   "sfx_flamethrower.ogg")
	CargarSfx(SFX_ROCKET_RUSH,    "sfx_rocket_rush.ogg")
	CargarSfx(SFX_WALL_SMASH,     "sfx_wall_smash.ogg")
	CargarSfx(SFX_DINOREX_STOMP,  "sfx_dinorex_stomp.ogg")
	CargarSfx(SFX_CURSOR,         "sfx_cursor.ogg")
	CargarSfx(SFX_STAGE_START,    "sfx_stage_start.ogg")
	CargarSfx(SFX_ERROR,          "sfx_error.ogg")
End Sub

' ============================================================
' CargarSfx — carga un archivo .ogg de Files/ en SoundPool
' Manejo defensivo: si no existe el archivo, no crashea
' ============================================================
Public Sub CargarSfx(id As String, archivoAsset As String)
	If assetManager.IsInitialized = False Or spNative.IsInitialized = False Then Return

	Try
		Dim afd As JavaObject = assetManager.RunMethod("openFd", Array As Object(archivoAsset))
		If afd.IsInitialized Then
			Dim fd As Object = afd.RunMethod("getFileDescriptor", Null)
			Dim startOffset As Long = afd.RunMethod("getStartOffset", Null)
			Dim length As Long = afd.RunMethod("getLength", Null)
			Dim soundId As Int = spNative.RunMethod("load", Array(fd, startOffset, length, 1))
			afd.RunMethod("close", Null)

			If soundId > 0 Then
				sonidosCargados.Put(id, soundId)
			End If
		End If
	Catch
		' Archivo de audio aún no incorporado a la carpeta Files/
		' Degradación limpia sin interrumpir la ejecución
	End Try
End Sub

' ============================================================
' PlaySfx — reproduce un efecto sonoro de baja latencia con
' control de cooldown y volumen
' ============================================================
Public Sub PlaySfx(id As String)
	If audioMuted Or spNative.IsInitialized = False Then Return
	If sonidosCargados.IsInitialized = False Then Return
	If sonidosCargados.ContainsKey(id) = False Then Return

	' Control de saturación / cooldown
	Dim ahora As Long = DateTime.Now
	If cooldownSonidos.ContainsKey(id) Then
		Dim ultTick As Long = cooldownSonidos.Get(id)
		If ahora - ultTick < COOLDOWN_DEFAULT_MS Then Return
	End If
	cooldownSonidos.Put(id, ahora)

	Try
		Dim soundId As Int = sonidosCargados.Get(id)
		Dim vol As Float = sfxVolumen
		' play(int soundID, float leftVolume, float rightVolume, int priority, int loop, float rate)
		spNative.RunMethod("play", Array(soundId, vol, vol, 1, 0, 1.0f))
	Catch
		' Captura segura ante estados atípicos del pool
	End Try
End Sub

' ============================================================
' Métodos de conveniencia para la Esclusa de Puertas Dobles
' ============================================================
Public Sub PlaySfxPuertaAbrir
	PlaySfx(SFX_PUERTA_ABRIR)
End Sub

Public Sub PlaySfxPuertaCerrar
	PlaySfx(SFX_PUERTA_CERRAR)
End Sub

' ============================================================
' Métodos de conveniencia para Burn Dinorex y Nivel de Fuego
' ============================================================
Public Sub PlaySfxDinorexRoar
	PlaySfx(SFX_DINOREX_ROAR)
End Sub

Public Sub PlaySfxFlamethrower
	PlaySfx(SFX_FLAMETHROWER)
End Sub

Public Sub PlaySfxRocketRush
	PlaySfx(SFX_ROCKET_RUSH)
End Sub

Public Sub PlaySfxWallSmash
	PlaySfx(SFX_WALL_SMASH)
End Sub

Public Sub PlaySfxDinorexStomp
	PlaySfx(SFX_DINOREX_STOMP)
End Sub

Public Sub PlaySfxCursor
	PlaySfx(SFX_CURSOR)
End Sub

Public Sub PlaySfxStageStart
	PlaySfx(SFX_STAGE_START)
End Sub

Public Sub PlaySfxError
	PlaySfx(SFX_ERROR)
End Sub

Public Sub DetenerMusica
	Try
		If mpNative.IsInitialized Then
			mpNative.RunMethod("stop", Null)
			musicaActual = ""
		End If
	Catch
	End Try
End Sub

Public Sub PlayMusicaStageSelect
	PlayMusica("mus_stage_select.ogg", True)
End Sub

Public Sub PlayMusicaBoss(nivel As Int)
	Dim archivoBoss As String = "mus_boss.ogg"
	If nivel = 1 Then
		archivoBoss = "mus_boss_dinorex.ogg"
	Else If nivel = 4 Then
		archivoBoss = "mus_boss_sigma.ogg"
	End If
	PlayMusica(archivoBoss, True)
End Sub

' ============================================================
' Reproducción de Música de Fondo (BGM) en loop
' ============================================================
Public Sub PlayMusica(archivoAsset As String, enLoop As Boolean)
	If archivoAsset = musicaActual And mpNative.IsInitialized Then
		If mpNative.RunMethod("isPlaying", Null) = True Then Return
	End If

	musicaActual = archivoAsset

	Try
		If mpNative.IsInitialized = False Then
			mpNative.InitializeNewInstance("android.media.MediaPlayer", Null)
		Else
			mpNative.RunMethod("reset", Null)
		End If

		If assetManager.IsInitialized = False Then
			Dim ctxt As JavaObject
			ctxt.InitializeContext
			assetManager = ctxt.RunMethod("getAssets", Null)
		End If

		Dim afd As JavaObject = assetManager.RunMethod("openFd", Array As Object(archivoAsset))
		If afd.IsInitialized Then
			Dim fd As Object = afd.RunMethod("getFileDescriptor", Null)
			Dim startOffset As Long = afd.RunMethod("getStartOffset", Null)
			Dim length As Long = afd.RunMethod("getLength", Null)
			mpNative.RunMethod("setDataSource", Array(fd, startOffset, length))
			afd.RunMethod("close", Null)

			mpNative.RunMethod("setLooping", Array(enLoop))

			Dim volFinal As Float = bgmVolumenActual
			If audioMuted Then volFinal = 0.0
			mpNative.RunMethod("setVolume", Array(volFinal, volFinal))

			mpNative.RunMethod("prepare", Null)
			mpNative.RunMethod("start", Null)
			musicaEnPausa = False
		End If
	Catch
		' Archivo de música no presente aún en assets
	End Try
End Sub

' ============================================================
' DuckingMusica — atenúa el volumen musical durante la selección
' de cartas (25% del volumen) y lo restaura al 100% al abrir la
' compuerta hacia el nuevo sector.
' ============================================================
Public Sub DuckingMusica(activar As Boolean)
	duckingActivo = activar
	If activar Then
		bgmVolumenActual = bgmVolumenBase * 0.25
	Else
		bgmVolumenActual = bgmVolumenBase
	End If

	ActualizarVolumenMusica
End Sub

Private Sub ActualizarVolumenMusica
	If mpNative.IsInitialized = False Then Return
	Try
		Dim volFinal As Float = bgmVolumenActual
		If audioMuted Then volFinal = 0.0
		mpNative.RunMethod("setVolume", Array(volFinal, volFinal))
	Catch
	End Try
End Sub

' ============================================================
' Control de Mute y Volumen General
' ============================================================
Public Sub SetMute(mute As Boolean)
	audioMuted = mute
	ActualizarVolumenMusica
End Sub

Public Sub SetBgmVolumen(vol As Float)
	bgmVolumenBase = Max(0.0, Min(1.0, vol))
	If duckingActivo Then
		bgmVolumenActual = bgmVolumenBase * 0.25
	Else
		bgmVolumenActual = bgmVolumenBase
	End If
	ActualizarVolumenMusica
End Sub

Public Sub SetSfxVolumen(vol As Float)
	sfxVolumen = Max(0.0, Min(1.0, vol))
End Sub

' ============================================================
' Ciclo de vida de la Activity (Activity_Pause / Activity_Resume)
' ============================================================
Public Sub PausarAudio
	Try
		If spNative.IsInitialized Then
			spNative.RunMethod("autoPause", Null)
		End If

		If mpNative.IsInitialized Then
			Dim estaSonando As Boolean = mpNative.RunMethod("isPlaying", Null)
			If estaSonando Then
				mpNative.RunMethod("pause", Null)
				musicaEnPausa = True
			End If
		End If
	Catch
	End Try
End Sub

Public Sub ReanudarAudio
	Try
		If spNative.IsInitialized Then
			spNative.RunMethod("autoResume", Null)
		End If

		If mpNative.IsInitialized And musicaEnPausa And audioMuted = False Then
			mpNative.RunMethod("start", Null)
			musicaEnPausa = False
		End If
	Catch
	End Try
End Sub

Public Sub LiberarAudio
	Try
		If spNative.IsInitialized Then
			spNative.RunMethod("release", Null)
		End If
		If mpNative.IsInitialized Then
			mpNative.RunMethod("release", Null)
		End If
		audioInicializado = False
	Catch
	End Try
End Sub
