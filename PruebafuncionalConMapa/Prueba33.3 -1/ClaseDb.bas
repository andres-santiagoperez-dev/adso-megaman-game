B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ============================================================
' ClaseDB.bas
' Responsabilidad ÚNICA: todas las operaciones de SQLite
' Registro, login y guardado de progreso del jugador.
' ============================================================

Sub Class_Globals
	Private SQL1     As SQL
	Private NombreDB As String = "megamanx.db"
End Sub

' ============================================================
' Initialize — crea el archivo .db si no existe, y las tablas
' File.DirInternal es almacenamiento privado de la app,
' no requiere permisos especiales de Android
' ============================================================
Public Sub Initialize
	' El 3er parámetro True = crear el archivo si no existe
	SQL1.Initialize(File.DirInternal, NombreDB, True)
	CrearTablas
End Sub

' ============================================================
' Estructura de la base de datos:
'   usuarios → credenciales de cada cuenta
'   progreso → nivel, puntaje, vida y jefes derrotados
'   perks    → chips acumulados y mejoras permanentes del cazador
'   logros   → estado de los logros por usuario
' ============================================================
Private Sub CrearTablas
	SQL1.ExecNonQuery( _
        "CREATE TABLE IF NOT EXISTS usuarios (" & _
        "id INTEGER PRIMARY KEY AUTOINCREMENT, " & _
        "usuario TEXT UNIQUE NOT NULL, " & _
        "password TEXT NOT NULL, " & _
        "fecha_registro TEXT)")

	SQL1.ExecNonQuery( _
        "CREATE TABLE IF NOT EXISTS progreso (" & _
        "usuario TEXT PRIMARY KEY, " & _
        "nivel INTEGER, " & _
        "puntaje INTEGER, " & _
        "vida INTEGER, " & _
        "jefes_derrotados TEXT DEFAULT '')")

	SQL1.ExecNonQuery( _
        "CREATE TABLE IF NOT EXISTS perks (" & _
        "usuario TEXT PRIMARY KEY, " & _
        "chips INTEGER DEFAULT 0, " & _
        "upgrade_hp INTEGER DEFAULT 0, " & _
        "upgrade_crit INTEGER DEFAULT 0, " & _
        "upgrade_dash INTEGER DEFAULT 0)")

	SQL1.ExecNonQuery( _
        "CREATE TABLE IF NOT EXISTS logros (" & _
        "usuario TEXT, " & _
        "id_logro TEXT, " & _
        "desbloqueado INTEGER DEFAULT 0, " & _
        "PRIMARY KEY (usuario, id_logro))")

	' --- Migración defensiva para bases de datos existentes ---
	Try
		SQL1.ExecNonQuery("ALTER TABLE progreso ADD COLUMN jefes_derrotados TEXT DEFAULT ''")
	Catch
		' Ya existe la columna o la tabla es de creación nueva
	End Try
End Sub

' ============================================================
' Registrar — crea una cuenta nueva
' Devuelve "" si todo salió bien, o un mensaje de error
' ============================================================
Public Sub Registrar(usuario As String, password As String) As String

	usuario = usuario.Trim

	' --- Validaciones básicas ---
	If usuario = "" Or password = "" Then
		Return "Usuario y contraseña son obligatorios"
	End If
	If usuario.Length < 3 Then
		Return "El usuario debe tener al menos 3 caracteres"
	End If
	If password.Length < 4 Then
		Return "La contraseña debe tener al menos 4 caracteres"
	End If

	' --- Verificar que el usuario no exista ya ---
	Dim cur As Cursor
	cur = SQL1.ExecQuery2("SELECT id FROM usuarios WHERE usuario = ?", Array As String(usuario))
	Dim existe As Boolean = (cur.RowCount > 0)
	cur.Close
	If existe Then
		Return "Ese nombre de usuario ya existe"
	End If

	' --- Guardar con contraseña hasheada (nunca en texto plano) ---
	Dim hashPass As String = HashPassword(password)

	SQL1.ExecNonQuery2( _
        "INSERT INTO usuarios (usuario, password, fecha_registro) VALUES (?, ?, ?)", _
        Array As Object(usuario, hashPass, DateTime.Date(DateTime.Now)))

	' --- Crear su registro de progreso inicial ---
	SQL1.ExecNonQuery2( _
        "INSERT INTO progreso (usuario, nivel, puntaje, vida, jefes_derrotados) VALUES (?, ?, ?, ?, ?)", _
        Array As Object(usuario, 0, 0, 20, ""))

	Return ""   ' cadena vacía = éxito
End Sub

' ============================================================
' ValidarLogin — compara usuario + hash de contraseña
' ============================================================
Public Sub ValidarLogin(usuario As String, password As String) As Boolean
	Dim hashPass As String = HashPassword(password)

	Dim cur As Cursor
	cur = SQL1.ExecQuery2( _
        "SELECT id FROM usuarios WHERE usuario = ? AND password = ?", _
        Array As String(usuario.Trim, hashPass))

	Dim esValido As Boolean = (cur.RowCount > 0)
	cur.Close
	Return esValido
End Sub

' ============================================================
' GuardarProgreso — llamar al perder, pausar o cerrar el juego
' Sincroniza nivel, puntaje, vida y la lista de jefes derrotados
' ============================================================
Public Sub GuardarProgreso(usuario As String, nivel As Int, puntaje As Int, vida As Int)
	If usuario = "" Then Return
	Dim strJefes As String = ""
	If Starter.jefesDerrotados.IsInitialized Then
		strJefes = SerializarListaJefes(Starter.jefesDerrotados)
	End If
	SQL1.ExecNonQuery2( _
        "UPDATE progreso SET nivel = ?, puntaje = ?, vida = ?, jefes_derrotados = ? WHERE usuario = ?", _
        Array As Object(nivel, puntaje, vida, strJefes, usuario))
End Sub

' ============================================================
' GuardarJefesDerrotados — persistencia inmediata exclusiva para la lista
' ============================================================
Public Sub GuardarJefesDerrotados(usuario As String, listaJefes As List)
	If usuario = "" Then Return
	Dim strJefes As String = SerializarListaJefes(listaJefes)
	SQL1.ExecNonQuery2( _
        "UPDATE progreso SET jefes_derrotados = ? WHERE usuario = ?", _
        Array As Object(strJefes, usuario))
End Sub

' ============================================================
' Serializar / Deserializar jefes derrotados (delimitado por coma)
' ============================================================
Public Sub SerializarListaJefes(lista As List) As String
	If lista.IsInitialized = False Or lista.Size = 0 Then Return ""
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To lista.Size - 1
		If i > 0 Then sb.Append(",")
		sb.Append(lista.Get(i))
	Next
	Return sb.ToString
End Sub

Public Sub DeserializarListaJefes(cadena As String) As List
	Dim res As List
	res.Initialize
	If cadena = Null Then Return res
	cadena = cadena.Trim
	If cadena = "" Then Return res
	Dim partes() As String = Regex.Split(",", cadena)
	For Each p As String In partes
		p = p.Trim
		If IsNumber(p) Then
			Dim idJ As Int = p
			If res.IndexOf(idJ) = -1 Then
				res.Add(idJ)
			End If
		End If
	Next
	Return res
End Sub

' ============================================================
' ObtenerProgreso — leer el progreso guardado al cargar el juego
' ============================================================
Public Sub ObtenerProgreso(usuario As String) As Map
	Dim resultado As Map
	resultado.Initialize

	Dim cur As Cursor
	cur = SQL1.ExecQuery2( _
        "SELECT nivel, puntaje, vida, jefes_derrotados FROM progreso WHERE usuario = ?", _
        Array As String(usuario))

	If cur.RowCount > 0 Then
		cur.Position = 0
		resultado.Put("nivel",   cur.GetInt("nivel"))
		resultado.Put("puntaje", cur.GetInt("puntaje"))
		resultado.Put("vida",    cur.GetInt("vida"))
		Dim rawJefes As String = ""
		Try
			rawJefes = cur.GetString("jefes_derrotados")
		Catch
			rawJefes = ""
		End Try
		If rawJefes = Null Then rawJefes = ""
		resultado.Put("jefes_derrotados_str", rawJefes)
		resultado.Put("jefes_derrotados", DeserializarListaJefes(rawJefes))
	Else
		' Valores por defecto si por alguna razón no hay registro
		resultado.Put("nivel", 1)
		resultado.Put("puntaje", 0)
		resultado.Put("vida", 20)
		resultado.Put("jefes_derrotados_str", "")
		resultado.Put("jefes_derrotados", DeserializarListaJefes(""))
	End If

	cur.Close
	Return resultado
End Sub

' ============================================================
' HashPassword — SHA-256 vía JavaObject
' Nunca guardamos contraseñas en texto plano en la base de datos
' ============================================================
Private Sub HashPassword(texto As String) As String

	' Obtener la clase MessageDigest de Java
	Dim claseMD As JavaObject
	claseMD.InitializeStatic("java.security.MessageDigest")

	' Crear una instancia configurada para SHA-256
	Dim instanciaMD As JavaObject
	instanciaMD = claseMD.RunMethod("getInstance", Array("SHA-256"))

	' Convertir el texto a bytes y calcular el hash
	Dim bytesTexto() As Byte = texto.GetBytes("UTF8")
	Dim bytesHash() As Byte = instanciaMD.RunMethod("digest", Array(bytesTexto))

	' Convertir cada byte del hash a su representación hexadecimal
	Dim sb As StringBuilder
	sb.Initialize
	For Each b As Byte In bytesHash
		Dim valorPositivo As Int = Bit.And(b, 0xFF)
		Dim hex As String = Bit.ToHexString(valorPositivo)
		If hex.Length = 1 Then hex = "0" & hex   ' rellenar con 0 si queda de 1 char
		sb.Append(hex)
	Next

	Return sb.ToString
End Sub

' ============================================================
' Close — cerrar la conexión, llamar en Activity_Pause(True) del juego
' ============================================================
Public Sub Close
	If SQL1.IsInitialized Then SQL1.Close
End Sub

' ============================================================
' ObtenerRanking — lista de TODOS los usuarios ordenados por
' puntaje descendente. Usado por la pantalla de Ranking.
' ============================================================
Public Sub ObtenerRanking As List
	Dim resultado As List
	resultado.Initialize

	Dim cur As Cursor
	cur = SQL1.ExecQuery( _
        "SELECT usuario, puntaje FROM progreso ORDER BY puntaje DESC LIMIT 20")

	Dim i As Int
	For i = 0 To cur.RowCount - 1
		cur.Position = i
		Dim fila As Map
		fila.Initialize
		fila.Put("usuario", cur.GetString("usuario"))
		fila.Put("puntaje", cur.GetInt("puntaje"))
		resultado.Add(fila)
	Next

	cur.Close
	Return resultado
End Sub

' ============================================================
' META-PROGRESIÓN: GESTIÓN DE CHIPS (CORE SCRAPS) Y PERKS
' ============================================================
Public Sub AgregarChips(usuario As String, cantidad As Int)
	If usuario = "" Or cantidad <= 0 Then Return
	SQL1.ExecNonQuery2("INSERT OR IGNORE INTO perks (usuario, chips, upgrade_hp, upgrade_crit, upgrade_dash) VALUES (?, 0, 0, 0, 0)", Array As Object(usuario))
	SQL1.ExecNonQuery2("UPDATE perks SET chips = chips + ? WHERE usuario = ?", Array As Object(cantidad, usuario))
End Sub

Public Sub ObtenerPerks(usuario As String) As Map
	Dim m As Map : m.Initialize
	m.Put("chips", 0)
	m.Put("upgrade_hp", 0)
	m.Put("upgrade_crit", 0)
	m.Put("upgrade_dash", 0)
	If usuario = "" Then Return m

	Dim cur As Cursor
	cur = SQL1.ExecQuery2("SELECT chips, upgrade_hp, upgrade_crit, upgrade_dash FROM perks WHERE usuario = ?", Array As String(usuario))
	If cur.RowCount > 0 Then
		cur.Position = 0
		m.Put("chips", cur.GetInt("chips"))
		m.Put("upgrade_hp", cur.GetInt("upgrade_hp"))
		m.Put("upgrade_crit", cur.GetInt("upgrade_crit"))
		m.Put("upgrade_dash", cur.GetInt("upgrade_dash"))
	Else
		SQL1.ExecNonQuery2("INSERT OR IGNORE INTO perks (usuario, chips, upgrade_hp, upgrade_crit, upgrade_dash) VALUES (?, 0, 0, 0, 0)", Array As Object(usuario))
	End If
	cur.Close
	Return m
End Sub

Public Sub ComprarUpgrade(usuario As String, tipoUpgrade As String, costo As Int) As Boolean
	If usuario = "" Then Return False
	Dim m As Map = ObtenerPerks(usuario)
	Dim chipsAct As Int = m.Get("chips")
	If chipsAct < costo Then Return False

	Dim col As String = "upgrade_" & tipoUpgrade
	SQL1.ExecNonQuery2("UPDATE perks SET chips = chips - ?, " & col & " = " & col & " + 1 WHERE usuario = ?", Array As Object(costo, usuario))
	Return True
End Sub

' ============================================================
' LOGROS Y MISIONES PERMANENTES
' ============================================================
Public Sub DesbloquearLogro(usuario As String, idLogro As String) As Boolean
	If usuario = "" Or idLogro = "" Then Return False
	Dim cur As Cursor
	cur = SQL1.ExecQuery2("SELECT desbloqueado FROM logros WHERE usuario = ? AND id_logro = ?", Array As String(usuario, idLogro))
	Dim yaDesbloqueado As Boolean = (cur.RowCount > 0)
	cur.Close
	If yaDesbloqueado Then Return False
	SQL1.ExecNonQuery2("INSERT OR IGNORE INTO logros (usuario, id_logro, desbloqueado) VALUES (?, ?, 1)", Array As Object(usuario, idLogro))
	Return True   ' Desbloqueado por primera vez
End Sub

Public Sub ObtenerLogrosDesbloqueados(usuario As String) As List
	Dim res As List : res.Initialize
	If usuario = "" Then Return res
	Dim cur As Cursor
	cur = SQL1.ExecQuery2("SELECT id_logro FROM logros WHERE usuario = ? AND desbloqueado = 1", Array As String(usuario))
	Dim i As Int
	For i = 0 To cur.RowCount - 1
		cur.Position = i
		res.Add(cur.GetString("id_logro"))
	Next
	cur.Close
	Return res
End Sub
