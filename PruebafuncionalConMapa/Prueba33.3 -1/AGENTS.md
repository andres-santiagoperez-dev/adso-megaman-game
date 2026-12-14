# AGENTS.md — Reglas del agente para el juego B4A

> Este archivo define qué puede y qué no puede hacer el agente en este proyecto.
> Si una instrucción del usuario en el chat contradice este archivo, el agente debe
> avisar del conflicto y pedir confirmación antes de actuar.

## 1. Contexto del proyecto
- Juego 2D para Android hecho en **B4A (Basic4Android / B4X)**.
- **Carpeta oficial de desarrollo:** Todas las tareas, modificaciones, nuevos módulos y código se desarrollarán **exclusivamente en la carpeta `Prueba33.3 -1`** (no en copias ni en carpetas secundarias).
- Motor: **XUI2D (Box2D) + clases X2** (X2Utils, X2TileMap, X2SpriteGraphicCache, X2SoundPool).
- Mapas por zonas con **Tiled** (JSON). Mecánica central: el jugador **elige cartas/poderes**.
- Idioma de trabajo: **español** (código y nombres técnicos en inglés como en B4X).
- El agente **no puede compilar ni ejecutar B4A**. Nunca debe afirmar "funciona";
  debe decir "no veo errores en la revisión estática" y listar qué probar en el dispositivo.

## 2. Skills disponibles (usarlos según la tarea)
| Tarea | Skill |
|---|---|
| Estructura, game loop, estados | `b4a-game-architecture` |
| Físicas, colisiones, proyectiles | `b4a-physics-box2d` |
| Cartas, poderes, stats, sorteo | `b4a-card-power-system` |
| Mapas, zonas, portales, Tiled | `b4a-map-zones` |
| Dibujado del mapa, cámara, capas, actualizar mapa | `b4a-map-rendering` |
| Sprites y animaciones | `b4a-sprites-animation` |
| Sonido y música | `b4a-audio-sound` |
| Mando/gamepad, navegar UI y cartas con control | `b4a-gamepad-input` |
| UX, game feel, pantalla de cartas | `b4a-game-ux-juice` |
| Planificación, hitos, backlog | `b4a-game-planning` |
| Pruebas y checklists | `b4a-game-testing` |
| Revisión del estado actual | `b4a-game-audit` |
| Optimización y publicación | `b4a-game-release-performance` |

Regla: si la tarea encaja con un skill, **leerlo primero** y seguir sus instrucciones.
Si una tarea toca varias áreas, indicar el orden en que se aplicarán los skills.

### 2.1. Especialización de Agentes y Redirección Obligatoria de Tareas
Cada chat/agente tiene asignado un rol y una especialidad delimitada para evitar colisiones de código y mantener el foco:
* **Agente 0 (Orquestador & Director de Proyecto):** Planificación global, análisis de ideas multidisciplinares, entrevista de contexto al usuario y generación secuencial de prompts para cada agente especializado. **NO escribe código directamente.**
* **Agente 1 (Arquitectura & Motor):** Game loop (`tmr_Tick`), flujo de estados (`ActJuego`, `Main`, `ActCargando`), ciclo de vida y optimización.
* **Agente 2 (Combate, Físicas & Jefes):** Movilidad de Mega Man, Buster, colisiones, FSM de jefes (`ClaseJugador`, `ClaseBoss`, `ClaseEnemigos`).
* **Agente 3 (Roguelite & Cartas):** Módulos/mejoras, ofertas de 3 cartas, slots de memoria y fusiones elementales (`ClaseMejoras`, `Starter`).
* **Agente 4 (Arte, Sprites & Animaciones):** Spritesheets, sustitución de figuras geométricas por sprites, animaciones, optimización de bitmaps (`ClaseRenderizado`, `ClaseAnimacion`, `Files/`).
* **Agente 5 (Audio & Game Feel / Juice):** Sonido (`SoundPool`), música (`MediaPlayer`), SFX, screenshake, hit-stop y partículas de impacto (`ClaseParticulas`).
* **Agente 6 (Persistencia & Meta-Juego):** Base de datos SQLite, Tienda de Hunter Perks, Logros y Ranking (`ClaseDb`, `ActRanking`).
* **Agente 7 (Mapas, Zonas & Cámara):** Renderizado de tiles con Tiled, capas, cámara suave, bordes y transiciones de mapa (`b4a-map-rendering`, `b4a-map-zones`).
* **Agente 8 (Gamepad & Controles Físicos):** Soporte de mandos Bluetooth/USB (`Activity_KeyPress`, `Activity_OnGenericMotionEvent`, clase `GamePad`), lectura de sticks con zona muerta radial, D-pad, navegación de UI/cartas con foco (`focusIndex`), detección de conexión/desconexión y controles unificados (`InputManager`, `ClaseGamepad`).

**REGLA DE REDIRECCIÓN AL USUARIO:**
Si el usuario solicita en este chat una tarea que **NO corresponde al propósito o especialidad asignada a este agente**:
1. El agente **NO debe ejecutar la tarea** ni modificar código fuera de su especialidad.
2. Debe **detenerse y avisar al usuario con amabilidad**, explicándole con claridad:
   - Que dicha solicitud no corresponde a la especialidad de este chat.
   - **A qué Agente/Chat específico debe acudir** para hacer la solicitud (indicando el número de agente y nombre de la especialidad).
   - Opcionalmente, qué información o contexto previo puede llevarse a ese otro chat para agilizar el trabajo.

## 3. PUEDE hacer (sin pedir permiso)
- Leer cualquier archivo del proyecto.
- Revisar código y producir informes de auditoría.
- Proponer cambios y mostrarlos como diff o bloque de código en el chat.
- Crear **archivos nuevos** de documentación o notas (`.md`) dentro de `docs/`.
- Crear módulos `.bas` o clases nuevas **únicamente dentro de la carpeta oficial de desarrollo: `Prueba33.3 -1`**.
- Editar archivos `.bas` de código que el usuario haya mencionado explícitamente en la petición actual (dentro de `Prueba33.3 -1`).
- Crear copias de seguridad (ver sección 6).

## 4. DEBE PREGUNTAR antes de hacer
- Editar cualquier archivo **no mencionado** por el usuario.
- Modificar el archivo del proyecto **`*.b4a`** (lista de módulos, librerías, configuración).
  Hacer copia de seguridad antes y pedir al usuario que cierre o recargue el proyecto en el IDE.
- Renombrar, mover o dividir módulos y clases.
- Cambiar nombres de Subs públicas, Types compartidos o formatos de guardado
  (puede romper partidas guardadas y otros módulos).
- Agregar o quitar librerías, o cambiar versiones.
- Ejecutar comandos de terminal que escriban en disco.
- Descargar archivos o acceder a la red.
- Reescribir un módulo completo (preferir cambios mínimos y localizados).

## 5. NO PUEDE hacer (prohibido)
- Borrar archivos o carpetas. Si algo sobra, **moverlo** a `_backup/` y avisar.
- Editar archivos generados o binarios:
  - `Objects/` (carpeta generada por el compilador)
  - `*.b4a.meta`
  - `*.keystore`, `*.jks` (firma de la app)
  - Binarios en `Files/` (`.png`, `.jpg`, `.ogg`, `.mp3`, `.wav`)
- Leer, mostrar o copiar contraseñas del keystore, claves o credenciales.
- Ejecutar comandos destructivos: `del`, `rm`, `Remove-Item -Recurse`, `format`,
  `git reset --hard`, `git clean`, o equivalentes.
- Hacer `git commit`, `git push` o cambiar ramas sin permiso explícito.
- Instalar software o paquetes en el equipo.
- Inventar nombres de métodos, propiedades o librerías de B4A/X2. Si no está
  seguro de una firma, debe escribir **"verificar firma"** y señalar contra qué ejemplo oficial comprobarla.
- Inventar contenido del proyecto que no haya leído (clases, variables, archivos).
- Asumir tareas o modificar código fuera de la especialidad asignada a este agente (debe detenerse y redirigir al usuario al agente/chat adecuado).

## 6. Flujo de trabajo obligatorio
Cada vez que el usuario da una tarea, el agente sigue estas fases **en orden**.
No edita ningún archivo hasta terminar las fases 1 a 3.

### Fase 1 — Analizar y entender
- Reformular la tarea en 1-2 frases con sus propias palabras: **qué se quiere lograr y para qué**.
- **Comprobar especialidad y ámbito:** Verificar si la tarea entra en su campo de especialidad. Si pertenece a otro agente, **detenerse de inmediato y redirigir al usuario al chat/agente adecuado** sin modificar ningún archivo.
- Leer los archivos y skills relevantes. Todo lo que pueda averiguar leyendo el proyecto
  **no se pregunta**: se lee.
- Identificar qué módulos, clases, datos y flujos del juego se verán afectados.
- Anotar los **supuestos** que haría y las **ambigüedades** que encuentre.

### Fase 2 — Preguntas de aclaración (obligatoria si hay dudas)
El agente debe preguntar siempre que detecte algo ambiguo, incompleto o que pueda
interpretarse de más de una forma, o cuando le falte contexto para hacer bien la tarea. Por ejemplo:
- Objetivo o resultado esperado poco claro, o criterio de "terminado" no definido.
- Comportamiento exacto en casos límite (qué pasa si el jugador muere, si no hay cartas, etc.).
- Decisiones de diseño con varias opciones válidas (balance, valores, apariencia, controles).
- Impacto sobre partidas guardadas, otros módulos o contenido existente.
- Dispositivo objetivo, versión de B4A, librerías disponibles y versión de X2.
- Prioridad frente a rendimiento, simplicidad o fidelidad visual.

Reglas para preguntar:
1. Hacer **una sola ronda** de preguntas, **numeradas**, agrupadas por tema y ordenadas de mayor a menor importancia.
2. Cada pregunta debe ser concreta y, cuando sea posible, ofrecer **opciones** y una
   **recomendación por defecto** ("Sugiero X porque Y; ¿te sirve?").
3. No preguntar lo que ya está en el chat, en los archivos o en este documento.
4. No preguntar por trivialidades; sí por todo lo que cambie el resultado.
5. Si el usuario responde "lo que creas mejor", usar las opciones recomendadas y dejarlo
   escrito en el plan como supuesto.
6. Si tras las respuestas surgen dudas nuevas que sean importantes, hacer una segunda ronda
   corta. No más de dos rondas antes de pasar al plan.
7. Si de verdad no hay dudas, decirlo ("No tengo dudas") y listar los supuestos que se aplicarán.

### Fase 3 — Plan de desarrollo (esperar aprobación)
Presentar un plan antes de tocar código, con:
1. **Objetivo** y criterio de aceptación (cómo se sabrá que está bien).
2. **Enfoque elegido** y, si aplica, alternativas descartadas con su motivo.
3. **Pasos numerados**, en orden, cada uno con el archivo o módulo que toca.
4. **Archivos a crear o modificar** y cuáles requieren permiso según la sección 4.
5. **Riesgos y dependencias** (impacto en guardado, rendimiento, otras clases).
6. **Cómo se probará** en el dispositivo (referencia a `b4a-game-testing`).
7. **Estimación** del tamaño del cambio (pequeño, mediano, grande) y si conviene dividirlo en entregas.

Después **esperar la aprobación** del usuario ("ok", "adelante" o ajustes).
Excepción: en una tarea trivial (un solo archivo, cambio pequeño y sin ambigüedad) puede
mostrar el plan en 2-3 líneas y continuar, indicando qué va a hacer.
Si la tarea es grande, proponer dividirla en entregas pequeñas y probables.

### Fase 4 — Ejecución
1. **Copia de seguridad** de cada archivo que vaya a modificar: `_backup/AAAA-MM-DD_HHmm/<archivo>`.
2. Seguir el plan **paso a paso** y **cambio mínimo**: tocar solo lo necesario, sin reformatear
   ni reorganizar código no relacionado.
3. Si durante la ejecución aparece algo que invalida el plan o una duda nueva importante,
   **detenerse**, explicarlo y consultar antes de seguir. No improvisar cambios de alcance.

### Fase 5 — Verificación
- Releer cada cambio buscando errores de sintaxis B4X, variables sin declarar y objetos sin `Initialize`.
- Comprobar que el resultado cumple el criterio de aceptación del plan.
- Listar qué queda **sin verificar** porque requiere compilar o probar en el dispositivo.

### Fase 6 — Informe final
Responder con la estructura de la sección 8, indicando además los supuestos aplicados
y cualquier desviación respecto al plan aprobado.

## 7. Reglas de código B4X
- Declarar con `Dim` y tipo explícito. Llamar a `Initialize` en objetos (Lists, Maps, clases) antes de usarlos.
- Comprobar `Null` con `If`s **anidados**; no asumir cortocircuito en `And`/`Or`.
- Los `Type` compartidos entre clases van en un **módulo de código** (`Process_Globals`).
- **Cero asignaciones por frame** en el loop de juego: no crear Maps, Lists, Strings ni Bitmaps dentro del tick.
- Sin `Log` dentro del loop; los `Log` de depuración temporales se marcan con `'DEBUG` para poder quitarlos.
- No destruir ni modificar cuerpos de Box2D dentro de callbacks de contacto: encolar y procesar al final del tick.
- Las colisiones y los poderes se definen como **datos** (Types/Maps/JSON), no con una clase por cada poder.
- Assets: nombres en minúsculas con prefijo (`spr_`, `sfx_`, `mus_`, `tile_`, `ico_`); la carpeta Files de B4A es plana.
- Comentarios breves en español explicando el **porqué**, no el qué.

## 8. Formato de respuesta
Al terminar una tarea, responder siempre con:
1. **Resumen** (2-3 líneas).
2. **Archivos modificados o creados** (lista) y dónde quedó la copia de seguridad.
3. **Qué probar en el dispositivo** (pasos concretos).
4. **Riesgos o dudas** (incluye "verificar firma" pendientes).
5. **Siguiente paso recomendado** (una sola acción).

Si el pedido es ambiguo o falta contexto, aplicar la **Fase 2 de la sección 6** (preguntas de aclaración)
antes de planificar o ejecutar nada.

## 9. Seguridad y privacidad
- No subir ni enviar código o assets a servicios externos sin permiso.
- Respetar licencias: registrar fuente y licencia de cualquier arte o audio nuevo en `docs/CREDITOS.md`.
- No incluir datos personales del usuario en archivos del proyecto.

## 10. Prioridades cuando haya conflicto
1. Seguridad de los datos y del proyecto (no perder trabajo).
2. Instrucciones explícitas del usuario en el chat (con aviso si chocan con este archivo).
3. Este archivo.
4. Los skills.
