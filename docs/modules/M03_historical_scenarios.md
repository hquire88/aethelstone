# Módulo 3: Escenarios Históricos

## 1. Descripción
Este módulo implementa la gestión de escenarios históricos para Aethelstone. Permite definir configuraciones iniciales de juego (provincias, personajes, diplomacia) a través de archivos JSON, facilitando la expansión del contenido sin modificar el código base.

El mapa es único (Eldervale). Los 4 escenarios representan distintos momentos históricos con distribuciones políticas y facciones diferentes sobre ese mismo mapa.

---

## 2. Estructura de Datos — Esquema JSON

Los escenarios se almacenan en `res://data/scenarios/*.json`.

```json
{
  "id": "String — ej. \"escenario_01\"",
  "order_index": "int — 1 a 4",
  "display_name": "String",
  "description": "String",
  "start_date": {
    "year": "int",
    "month": "int (1-12)",
    "season": "String — Spring | Summer | Autumn | Winter"
  },
  "political_situation": "String",
  "active_faction_ids": ["String"],
  "provinces_setup": [
    {
      "province_id": "String",
      "owner_faction_id": "String",
      "governor_id": "String",
      "resources": { "gold": "int", "grain": "int" },
      "troops": "int",
      "relic_ids": ["String"]
    }
  ],
  "characters_setup": [
    {
      "character_id": "String",
      "faction_id": "String",
      "province_id": "String",
      "role": "String — LEADER | GENERAL | ADVISOR | ..."
    }
  ],
  "diplomatic_relations": [
    {
      "faction_a": "String",
      "faction_b": "String",
      "relation_level": "int (-100 a 100)",
      "status": "String — WAR | HOSTILE | NEUTRAL | FRIENDLY | ALLIED"
    }
  ]
}
```

### Escenarios implementados

| Archivo | `id` | `order_index` | `display_name` | Año | Estación |
|---|---|---|---|---|---|
| `escenario_01.json` | `escenario_01` | 1 | El Amanecer de Eldervale | 1240 | Spring |
| `escenario_02.json` | `escenario_02` | 2 | Sombras sobre el Trono | 1265 | Autumn |
| `escenario_03.json` | `escenario_03` | 3 | Consolidación de Potencias | 1285 | Summer |
| `escenario_04.json` | `escenario_04` | 4 | El Ocaso de los Reinos | 1310 | Winter |

---

## 3. API de ScenarioData (`res://data/models/scenario_data.gd`)

Recurso (`extends Resource`) con todos los campos del JSON como `@export`.

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `String` | Identificador único del escenario |
| `order_index` | `int` | Posición en el menú (1–4) |
| `display_name` | `String` | Nombre visible |
| `description` | `String` | Descripción narrativa |
| `start_date` | `Dictionary` | `{year, month, season}` |
| `political_situation` | `String` | Resumen político inicial |
| `active_faction_ids` | `Array[String]` | IDs de facciones activas |
| `provinces_setup` | `Array[Dictionary]` | Configuración de provincias |
| `characters_setup` | `Array[Dictionary]` | Configuración de personajes |
| `diplomatic_relations` | `Array[Dictionary]` | Relaciones iniciales entre facciones |

### Métodos

```gdscript
func is_valid(deep_check: bool = true) -> bool
# deep_check=false: solo verifica id, display_name, order_index (para listado de menú).
# deep_check=true:  también verifica active_faction_ids y provinces_setup no vacíos.

func validate() -> bool
# Alias de is_valid() para compatibilidad con GameManager.start_new_game().
```

---

## 4. API de ScenarioLoader (`res://core/data/scenario_loader.gd`)

Clase estática (`extends Object`) sin instancia. Todos los métodos son `static`.

```gdscript
static func list_scenarios() -> Array[ScenarioData]
# Escanea res://data/scenarios/, carga solo metadatos (metadata_only=true),
# ordena por order_index y devuelve la lista. Usado por el menú de selección.

static func load_scenario(scenario_id: String, p_metadata_only: bool = false) -> ScenarioData
# Carga y parsea el JSON completo desde res://data/scenarios/<scenario_id>.json.
# Devuelve null si el archivo no existe, el JSON es inválido o la validación falla.
# Usado por GameManager.select_scenario() para carga completa en runtime.
```

---

## 5. Integración en GameManager (`res://core/managers/game_manager.gd`)

```gdscript
func select_scenario(scenario_id: String) -> bool
# Llama ScenarioLoader.load_scenario(scenario_id) con carga completa.
# Almacena el resultado en _active_scenario y game_state.current_scenario.
# Emite EventBus.scenario_selected(scenario_id).
# Devuelve false si la carga falla.

func get_active_scenario() -> ScenarioData
# Devuelve el ScenarioData activo. Puede ser null antes de la selección.
```

### Señal en EventBus

```gdscript
signal scenario_selected(scenario_id: String)
# Emitida cuando el jugador confirma un escenario en ScenarioSelect.
```

---

## 6. UI — Jerarquía de ScenarioSelect.tscn

```
ScenarioSelect (Control)                    ← Raíz, script: scenario_select.gd
├─ Background (ColorRect)                   ← Fondo oscuro full-screen
└─ SafeArea (MarginContainer)               ← Márgenes Android: 48px lat, 64px top/bot
   └─ MainLayout (VBoxContainer)            ← Columna principal, sep=32
      ├─ Title (Label)                      ← "SELECCIONAR ESCENARIO", centrado
      ├─ ContentH (HBoxContainer)           ← Fila: lista izquierda + detalle derecho, sep=48
      │  ├─ ScrollContainer                 ← Lista scrollable, min_size(300,400), EXPAND_FILL
      │  │  └─ ScenarioGrid (GridContainer) ← columns=1; botones generados dinámicamente en _ready()
      │  └─ DetailPanel (Panel)             ← Panel de detalle, min_size(400,0), EXPAND_FILL
      │     └─ MarginContainer
      │        └─ DetailVBox (VBoxContainer)
      │           ├─ ScenarioName (Label)   ← Nombre del escenario seleccionado
      │           ├─ ScenarioDate (Label)   ← Fecha inicial
      │           ├─ ScenarioSituation (Label) ← Situación política
      │           ├─ ScenarioFactions (Label)  ← Cantidad de facciones activas
      │           └─ BtnConfirm (Button)    ← Confirmar, min_height=80, deshabilitado hasta selección
      └─ BtnBack (Button)                   ← Volver, min_height=80, EXPAND_FILL
```

### Flujo de la UI

1. `_ready()` → `ScenarioLoader.list_scenarios()` → genera un `Button` por escenario en `ScenarioGrid`.
2. Al pulsar un botón → `_on_scenario_selected(scenario)` → actualiza `DetailPanel`, habilita `BtnConfirm`.
3. Al pulsar **Confirmar** → `GameManager.select_scenario(id)` → emite `EventBus.scenario_selected`.
   - La transición a `FactionSelect` (Módulo 4) se añadirá aquí.
4. Al pulsar **Volver** → `GameManager.change_state(GAME_SETUP)`.

---

## 7. Flujo de navegación

```
MainMenu → (Nueva Partida) → DifficultySelect → ScenarioSelect → [FactionSelect — Módulo 4]
```

Los estados de `GameEnums.GameStateType` usados:
- `GAME_SETUP`: estado activo durante toda la fase de configuración (dificultad, escenario, facción).
- `LOADING` → `PLAYING`: cuando `GameManager.start_new_game()` inicia la partida.

---

## 8. Archivos creados/modificados

| Archivo | Estado |
|---|---|
| `res://data/models/scenario_data.gd` | Expandido (campos completos + `is_valid()`) |
| `res://core/events/event_bus.gd` | Señal `scenario_selected` añadida |
| `res://core/data/scenario_loader.gd` | **Nuevo** — servicio estático |
| `res://core/managers/game_manager.gd` | `select_scenario()` y `get_active_scenario()` añadidos |
| `res://data/scenarios/escenario_01.json` | **Nuevo** — placeholder coherente |
| `res://data/scenarios/escenario_02.json` | **Nuevo** — placeholder coherente |
| `res://data/scenarios/escenario_03.json` | **Nuevo** — placeholder coherente |
| `res://data/scenarios/escenario_04.json` | **Nuevo** — placeholder coherente |
| `res://scenes/menus/ScenarioSelect.tscn` | **Nuevo** — UI responsiva Android |
| `res://scenes/menus/scenario_select.gd` | **Nuevo** — lógica de UI |
