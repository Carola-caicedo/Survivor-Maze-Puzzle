# Pitch Deck — Survivor-Maze-Puzzle

> Estructurado exactamente según las 12 diapositivas del Pitch Deck de referencia (*Pitch Deck Labyrinth Crawler 3D*), adaptado 100 % a las mecánicas, scripts, shaders, escenas y métricas reales de **Survivor-Maze-Puzzle** en Godot Engine 4.7.

---

## Diapositiva 1 — Portada (`Pitch Deck Comercial`)

- **Título:** `SURVIVOR MAZE PUZZLE`
- **Subtítulo:** *Aventura de Acción 3D, Combate Táctico y Supervivencia en Laberintos*
- **Estudio / Equipo:** `[Nombre del Equipo / Estudio]`
- **Tecnología:** `Godot Engine 4.7` · `Jolt Physics` · `GL Compatibility`
- **Visual sugerido:** Escena isométrica 3D del laberinto iluminado por faros de pared, el jugador (`Casual_Male`) con su espada frente a una sala sellada y la salida bloqueada al norte.

---

## Diapositiva 2 — La Visión y Ficha Técnica (`Pitch Deck • Summary`)

### La Visión
> *Una aventura de acción 3D donde los jugadores deben dominar el sigilo, la defensa activa con espada y la gestión del tiempo para reunir 3 llaves y escapar de un laberinto letal custodiado por Guardianes implacables.*

### Ficha Técnica del Proyecto
- **Género:** 3D Action-Adventure / Labyrinth Survival Crawler.
- **Cámara:** Tercera persona / Vista aérea inclinada con seguimiento suavizado (`camara_sigue.gd`), límites de mapa y sacudida (*camera shake*) al recibir impacto.
- **Motor:** Godot Engine 4.7 (`Jolt Physics` & `GL Compatibility` para escritorio y móvil).
- **Estado Actual:** Vertical Slice jugable (`main.tscn`): laberinto completo, 2 salas de combate selladas, 9 trampas, sistema de vida/respawn, HUD con minimapa y 12 pistas/efectos de sonido.
- **Público Objetivo:** Jugadores Mid-core, aficionados a la acción táctica, exploración de laberintos y *speedrunning*.

---

## Diapositiva 3 — Bucle Principal de Juego (`Pitch Deck • Gameplay`)

1. **Explorar:** Navegar un laberinto 3D nocturno guiado por 10 faros de pared parpadeantes (`faro_pared.gd`) y un minimapa ortogonal en tiempo real (`SubViewport` en `hud.tscn`).
2. **Superar Peligros:** Sortear 5 trampas de picas temporizadas con desfases rítmicos y 4 fosos letales con shader de oleaje.
3. **Luchar en Arenas:** Al cruzar el umbral de las salas de Guardianes, la puerta trasera se sella (`puerta.gd`); vencer al Guardián disuelve el bloqueo para avanzar.
4. **Sobrevivir:** Administrar `100 HP` y `2 vidas` (`reapariciones = 1`). Recolectar y canalizar frutas (`+30 HP`) fija checkpoints dinámicos de reaparición.
5. **Escapar:** Reunir las **3 llaves** (`objetivo.gd`) para desbloquear la `Salida` norte antes de que expire el límite de **15:00 minutos** (`partida.gd`).

---

## Diapositiva 4 — Mecánicas del Jugador (`Pitch Deck • Player Mechanics`)

- **Movimiento Táctico y Huella Acústica (`personaje.gd`):**
  - Movimiento omnidireccional relativo a la cámara (`WASD` / Flechas: caminar `3.0 m/s`, correr con `Shift` a `5.0 m/s` en escena principal, salto `5.0` con `Espacio`).
  - Cálculo de radio de ruido según estado (`0.0 m` quieto, `2.0 m` caminando, `6.0 m` corriendo) acompañado de cadencia de pasos (`0.45s` / `0.28s`).
- **Combate de Precisión y Bloqueo (`espada.gd`, `salud.gd`):**
  - **Ataque con Espada (Clic Izquierdo):** Solo ejecutable en suelo (`0.3s` duración, `0.5s` recarga, alcance `2.2 m`, `25` de daño). Vence a un Guardián de `100 HP` en 4 golpes (`2.7s` mínimo).
  - **Defensa Activa (Clic Derecho):** Reduce la velocidad al `40%` y bloquea por completo el daño entrante con texto flotante `BLOQUEO`, chispas cian, destello azul y sonido metálico (`play_bloqueo`).
  - **Ventanas de Invulnerabilidad:** `0.5s` tras recibir un golpe y `2.0s` tras reaparecer en el último checkpoint.
- **Interacción bajo Tensión (`interactuar.gd`, `fruta.gd`):**
  - Consumir una de las 3 frutas del mapa requiere mantener `E` durante **`1.5s`** a `≤ 1.5 m`, mostrando el porcentaje en el HUD (`"Comiendo fruta... X%"`). Soltar o alejarse cancela el progreso. Cura `+30 HP` y actualiza el checkpoint.

---

## Diapositiva 5 — Inteligencia Artificial: Guardianes (`Pitch Deck • Technical`)

### Máquina de Estados (`guardian.gd`)
8 estados implementados (`PATRULLAR`, `ESPERAR`, `PERSEGUIR`, `AVISO`, `GOLPE`, `RECARGA`, `BUSCAR`, `HUIR`):
`Patrullar (2.5 m/s)` → `Esperar (1.0s)` → `Perseguir (visión ≤ 7.0 m)` → `Aviso telegrafiado (1.0s)` → `Golpe (alcance 1.6 m)` → `Recarga (1.2s)` → `Buscar en última posición conocida (3.0s)` → retorno a `Patrullar`.

### Dos Variantes en el Nivel (`main.tscn`)
- **Guardian (`guardian.tscn` — Vikingo):** Hoja carmesí, luz roja, `30` de daño, rango para perder objetivo `5.0 m`.
- **Guardian2 (`guardian_golden.tscn` — Caballero Dorado):** Hoja dorada, luz ámbar, `34` de daño, rango para perder objetivo `10.0 m`.

### Sistema de Visión *Real-Sight*
- Cada Guardián lanza un `RayCast3D` (`Vision`) hacia el torso del jugador (`+0.9 m`).
- Si un muro intercepta el rayo, la IA pierde contacto visual real y transiciona a `BUSCAR`, recompensando el uso táctico de esquinas y cobertura.

---

## Diapositiva 6 — Peligros Ambientales (`Pitch Deck • Environmental Hazards`)

| Trampas de Picas (`trampa_picas.gd`) — 5 en el nivel | Fosos Letales (`zona_a.gd`, `material_mundo.gdshader`) — 4 en el nivel |
| :--- | :--- |
| **Fases:** `1. Reposo (1.0s)` → `2. Anticipación (0.6s)` con temblor y luz intensa → `3. Activo (1.8s)` → `4. Retracción (0.35s)`. | **Oleaje Procedimental:** Suma de dos ondas sinusoidales en el *vertex shader* (`onda.gd` / `material_mundo.gdshader`) con recálculo de normales y mezcla de color por altura. |
| **Daño:** `100 HP` (letal inmediato sin escudo). | **Penalización:** Reduce la salud a `0` al contacto, consumiendo una vida y devolviendo al jugador a su último checkpoint (fruta o llave). |
| **Diseño Rítmico:** Uso de `desfase_inicial` (`0.0s`, `0.5s`, `1.0s`) para crear patrones escalonados. | **Lectura Visual:** Luz verde puntual (`OmniLight3D`) que advierte el peligro en zonas oscuras. |

---

## Diapositiva 7 — Arte Técnico y Shaders (`Pitch Deck • Technical Art`)

- **Tensión de Arena Sellada (`efecto_objeto.gdshader` + `control_efectos.gd`):**
  - Las puertas de arena ejecutan un *Flash* blanco con decaimiento exponencial (`0.5s`) al sellarse y un **Dissolve progresivo** (`1.0s`) guiado por ruido `FastNoiseLite` con borde emisivo naranja al derrotar al Guardián.
  - Si el jugador muere dentro de una sala sellada y reaparece, `puerta.gd` reabre la entrada automáticamente para evitar bloqueos.
- **Identidad Toon 3D y Contorno (`contorno.gdshader`, `toon.gd`):**
  - Contorno estilo cómic por extrusión de normales (`cull_front`, grosor `0.03`, color `#2C2F33`) y sombreado por bandas (`Toon.banda` + `Toon.fresnel`).
- **HUD Reactivo y Minimapa SubViewport (`hud.gd`, `hud.tscn`):**
  - Cámara ortogonal secundaria (`CamaraMinimapa` a `y = 30.0`, `size = 22.0`) renderizada en un `SubViewport` de `170×170 px`.
  - Flash rojo de pantalla al recibir daño, barra de vida del enemigo cercano/alerta, partículas `CPUParticles3D` y números flotantes `Label3D`.

---

## Diapositiva 8 — Arquitectura de Motor Optimizado (`Pitch Deck • Engine & Scalability`)

- **Renderizador `GL Compatibility` (Escritorio y Móvil):**
  - Configurado en `project.godot` tanto para PC como para móvil. Garantiza 60 FPS fluidos con múltiples luces puntuales (`OmniLight3D` con *distance fade*), shaders personalizados y `SubViewport` en tiempo real incluso en hardware modesto.
- **Jolt Physics 3D + Audio Centralizado (`Sonidos`):**
  - Motor físico **Jolt Physics** para colisiones deterministas de cápsulas, sensores de arena y consultas `RayCast3D` simultáneas.
  - Autoload `Sonidos` (`sonidos.gd`) con `PROCESS_MODE_ALWAYS` que gestiona música en bucle y 11 efectos (`paso`, `salto`, `espada`, `bloqueo`, `impacto`, `danio`, `curar`, `llave`, `respawn`, `victoria`, `derrota`).
  - Banco de pruebas automatizadas integrado en `personaje.gd` para validar desplazamientos, saltos y acciones por cuadro.

---

## Diapositiva 9 — Posicionamiento de Mercado (`Pitch Deck • Market Positioning`)

- **Cuadrante Objetivo:** *Alta Profundidad Mecánica / Alta Accesibilidad Visual* (estética low-poly clara + exigencia táctica).
- **Contraste Estético-Mecánico:** Atrae visualmente con personajes estilizados y lectura inmediata de peligros, pero exige precisión en bloqueos, saltos sincronizados y gestión de checkpoints.
- **Rejugabilidad (*Speedrunning*):** El temporizador de `15:00 min`, el contador persistente de `intentos`, el registro de `mejor` tiempo (`partida.gd`) y el reinicio automático en `2.0s` convierten cada partida en un reto de optimización.

---

## Diapositiva 10 — Plataformas Objetivo (`Pitch Deck • Target Platforms`)

- **Lanzamiento Inicial (Core Audience) — PC (Windows / Linux · Steam & Itch.io):**
  - Controles afinados para teclado y ratón (`WASD`, `Shift`, `Espacio`, `E`, Clic Izq./Der.) y validación temprana con comunidad para balancear rutas y nuevos pisos del laberinto.
- **Expansión Natural — Portátiles, Móviles y Consolas:**
  - `renderer/rendering_method.mobile="gl_compatibility"` ya activo en `project.godot` y assets low-poly CC0 optimizados facilitan el salto a Steam Deck, dispositivos portátiles o consolas.

---

## Diapositiva 11 — Estado de Desarrollo, Roadmap y Presupuesto (`Pitch Deck • Budget & Roadmap`)

- **Estado Actual:** **Vertical Slice Jugable Completo.** Todo el ciclo crítico (exploración, 3 llaves, combate con bloqueo, IA Real-Sight, 2 salas selladas, trampas, curación, victoria/derrota y audio) está funcional en `main.tscn`.
- **Hitos Próximos:**
  1. *Prototipo & Combate* (Completado)
  2. *Vertical Slice* (Actual — `Survivor-Maze-Puzzle`)
  3. *Producción de Contenido:* Múltiples niveles/biomas del laberinto, nuevos arquetipos de Guardianes y puzzles de interruptores.
  4. *Pulido, QA y Lanzamiento:* `[Trimestre Objetivo]`
- **Distribución de Inversión Sugerida:** `[Monto Total]` — Desarrollo y Diseño (`42%`), Arte 3D y Animación (`26%`), QA y Marketing (`18%`), Audio y Música (`14%`).

---

## Diapositiva 12 — Equipo, Demo y Contacto (`Pitch Deck • Contact & Demo`)

- **Estudio / Equipo:** `[Nombre del Equipo / Estudio]`
- **Roles:**
  - `[Integrante 1]` — Programación de Gameplay, IA y Físicas
  - `[Integrante 2]` — Arte Técnico, Shaders e Iluminación
  - `[Integrante 3]` — Diseño de Niveles, HUD y Audio
- **Lema:** *"Pasión por crear mecánicas estilizadas pero rigurosas."*
- **Demo Jugable:** Escena principal `res://main.tscn` (Godot 4.7) · Repositorio `Survivor-Maze-Puzzle`
- **Contacto:** `[correo@equipo.com]` · `[Enlace a Itch.io / Steam / Drive]`

---

## Prompt listo para NotebookLM (si quieres regenerar láminas ilustradas allí)

> *Crea un Pitch Deck comercial de 12 diapositivas en español para el videojuego **Survivor-Maze-Puzzle** usando este documento como fuente única. Mantén la estética profesional 16:9 con estilo 3D low-poly / cel-shaded, pie de página violeta (`Pitch Deck • <Sección>`), paneles en teal/cyan, acentos dorados y tipografía limpia oscura sobre fondo claro. Estructura las 12 láminas exactamente en este orden: 1) Portada, 2) La Visión y Ficha Técnica, 3) Bucle Principal de Juego (5 pasos), 4) Mecánicas del Jugador (Movimiento, Espada, Bloqueo, Curación), 5) IA de Guardianes (8 estados + Real-Sight RayCast3D), 6) Peligros Ambientales (Trampas de Picas y Fosos con Shader de Oleaje), 7) Arte Técnico y Shaders (Flash/Dissolve, Toon/Contorno, Minimapa SubViewport), 8) Arquitectura del Motor (Godot 4.7, Jolt Physics, GL Compatibility, Autoload Sonidos), 9) Posicionamiento de Mercado y Speedrunning, 10) Plataformas Objetivo, 11) Estado de Desarrollo, Roadmap y Presupuesto, 12) Equipo, Demo y Contacto.*
