---
name: b4a-card-power-system
description: Sistema de cartas y poderes elegibles por el jugador en B4A (estilo roguelite, elige 1 de 3). Usar cuando el usuario quiera disenar o programar cartas, habilidades, mejoras, rarezas, stacks, sinergias, sorteo de opciones, mazo, estadisticas modificables, balance o persistencia de poderes en un juego B4A o B4X, incluso si solo dice "habilidades que el jugador va escogiendo".
---

# Sistema de cartas y poderes (data-driven)

## Principio de diseno
Un poder es **datos**, no codigo. El catalogo se define como lista de definiciones y un motor unico las interpreta. Asi agregar 50 poderes no cuesta 50 clases, y se puede balancear sin recompilar (cargando JSON).

Tres tipos de efecto, de menos a mas costoso de programar:
1. **Modificadores de stat** (+15% dano, +1 proyectil): puramente datos.
2. **Disparadores** (al matar, al recibir dano, cada N segundos): datos + un evento del juego.
3. **Comportamientos nuevos** (rayo en cadena, orbitales): requieren codigo propio, se identifican por un `Behavior Id`.

## Modelo de datos (modulo de codigo `Types`, en Process_Globals)
```b4x
Type PowerDef (Id As String, Name As String, Desc As String, Rarity As Int, _
               MaxStacks As Int, Tags As List, StatMods As Map)
Type PowerState (Def As PowerDef, Stacks As Int)
```
`StatMods` usa claves `"damage+"` (aditivo) y `"damage*"` (multiplicativo), ej. `{"damage*": 1.15}`.

## Calculo de stats (base + aditivos, luego multiplicadores)
Recalcular solo cuando cambian los poderes y cachear el resultado; no recalcular cada frame.
```b4x
Public Sub GetStat(stat As String) As Float
    Dim add As Float = 0
    Dim mul As Float = 1
    For Each ps As PowerState In owned.Values
        If ps.Def.StatMods.ContainsKey(stat & "+") Then
            Dim a As Float = ps.Def.StatMods.Get(stat & "+")
            add = add + a * ps.Stacks
        End If
        If ps.Def.StatMods.ContainsKey(stat & "*") Then
            Dim m As Float = ps.Def.StatMods.Get(stat & "*")
            mul = mul * Power(m, ps.Stacks)
        End If
    Next
    Dim b As Float = baseStats.Get(stat)
    Return (b + add) * mul
End Sub
```

## Sorteo de opciones (elige 1 de 3)
- Filtrar el pool: excluir poderes al maximo de stacks y los que no cumplan requisitos.
- Peso por rareza, desplazado por nivel/oleada (mas rarezas altas al avanzar).
- Sorteo **sin reemplazo** para no mostrar duplicados en la misma eleccion.
- Garantizar variedad: que no salgan 3 cartas de la misma etiqueta si hay alternativas.
```b4x
Private Sub RarityWeight(rarity As Int, level As Int) As Float
    Select rarity
        Case 0: Return 60                       'comun
        Case 1: Return 28 + level * 0.5         'poco comun
        Case 2: Return 10 + level * 0.4         'raro
        Case 3: Return 2 + level * 0.15         'legendario
    End Select
    Return 1
End Sub
```
Evitar `If st = Null Or st.Stacks < x`: anidar los `If`, porque no se debe asumir cortocircuito.

## Sinergias
Usar `Tags` (fuego, proyectil, defensa). Un poder puede declarar "si tengo >=2 poderes con etiqueta fuego, activa bonus". Las sinergias descubribles son lo que da identidad a cada partida; priorizar pocas etiquetas bien definidas.

## Balance rapido
- Cada poder debe responder "que decision interesante crea?", no solo "+10%".
- Rendimientos decrecientes en stacks (o MaxStacks bajo) para evitar builds rotos.
- Hoja de calculo con DPS/supervivencia estimados por poder y por rareza.

## Persistencia
Guardar solo `Id` y `Stacks` por poder (Map/JSON con `JSONGenerator`), nunca los objetos completos. Al cargar, reconstruir desde el catalogo.

## Entrega al usuario
Primero un catalogo de 8-12 poderes de ejemplo (stat, disparador, comportamiento) + el motor de stats + el sorteo; luego la UI (ver b4a-game-ux-juice).
