---
name: b4a-game-planning
description: Planificacion y gestion de desarrollo de juegos en B4A. Usar cuando el usuario quiera planear su juego, definir alcance, documento de diseno (GDD), hitos, backlog, prioridades, roadmap, estimar tiempos, decidir que construir primero, recortar alcance o organizar el trabajo de un juego B4A o B4X, incluso si solo dice "por donde empiezo" o "que sigue".
---

# Planificacion de un juego B4A

## Principio
Un proyecto en solitario muere por alcance excesivo, no por falta de codigo. Planificar para tener **algo jugable pronto** y ampliar despues.

## Flujo
1. **Pilar del juego (1 parrafo)**: fantasia del jugador + loop central + que lo hace distinto (aqui: sobrevivir/avanzar y construir un build eligiendo poderes).
2. **Loop de 30 segundos, de 5 minutos y de partida completa**: que hace el jugador, que decide, que recibe.
3. **Alcance MVP**: lista de lo minimo para que el loop sea divertido. Todo lo demas va a "despues".
4. **Hitos con criterio de aceptacion verificable** (no "mejorar combate" sino "el jugador mata 20 enemigos en 60 s a 30+ FPS en el dispositivo X").
5. **Backlog priorizado** con MoSCoW (Must / Should / Could / Won't) y estimacion en horas por tarea (maximo 4 h por tarea; si es mayor, dividir).
6. **Riesgos**: lista de lo que podria invalidar el plan (rendimiento de fisicas, balance de poderes, arte) y como se prueba cada uno temprano.

## Hitos sugeridos para un juego de fisicas + cartas
| Hito | Entregable | Criterio de aceptacion |
|---|---|---|
| H0 Prototipo | Jugador se mueve, un enemigo, colisiones | Corre estable en dispositivo real en Release |
| H1 Vertical slice | Una oleada + eleccion de 3 cartas con 5 poderes | Jugar 3 minutos sin crash; cada poder cambia algo visible |
| H2 Contenido | 15-25 poderes, 3-4 enemigos, 1 jefe | Playtest con 3 personas: entienden la eleccion sin ayuda |
| H3 Pulido | Juice, sonido, menus, guardado | Checklist de b4a-game-ux-juice completada |
| H4 Lanzamiento | Build firmado, ficha de tienda | Checklist de b4a-game-release-performance completada |

## Plantilla de GDD corto (1-2 paginas, vivo)
Pilar - Loop - Controles - Enemigos/Dificultad - Catalogo de poderes (tabla) - Progresion - Pantallas - Arte/Audio - Alcance MVP - Riesgos.

## Plantilla de tarea
`[ID] Titulo | Prioridad | Estimacion | Depende de | Criterio de aceptacion | Como se prueba`

## Reglas de estimacion
- Multiplicar por 1.5-2 la primera estimacion intuitiva.
- Reservar ~20 % del tiempo para depurar y balancear.
- Revisar el plan al terminar cada hito: que se aprendio, que se recorta.

## Como responder
- Si falta contexto critico (tiempo disponible por semana, plataforma objetivo, estado actual), preguntar maximo 2-3 cosas y proponer un plan provisional igualmente.
- Entregar el plan como tabla de hitos + backlog de los proximos 10 items, no un documento enorme.
- Terminar siempre con "la siguiente tarea concreta".
