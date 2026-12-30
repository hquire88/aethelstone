# M02 — Selección de Dificultad

**Stack:** Godot 4.7 · GDScript 2.0 (tipado estático) · Android (Mobile)  
**Separación de responsabilidades:** Datos estáticos (`Resource`/`.tres`) → Estado dinámico (`GameState`) → UI desacoplada (`EventBus`)

---

## 1. Enumeración `DifficultyLevel`

**Archivo:** `res://core/constants/game_enums.gd`

```gdscript
enum DifficultyLevel {
    APPRENTICE = 0,   # Aprendiz  — modo fácil
    NOBLE      = 1,   # Noble     — equilibrio base (todos los multiplicadores = 1.0)
    CONQUEROR  = 2    # Conquistador — modo difícil
}
```

Añadida al `class_name GameEnums` existente, junto a `GameStateType`.

---

## 2. Recurso `DifficultyProfile`

**Archivo:** `res://data/models/difficulty_profile.gd`  
`class_name DifficultyProfile extends Resource`

Recurso **estático** (no se modifica en tiempo de ejecución). Configura una única IA y el motor del juego desde un único punto de consulta.

| Propiedad | Tipo | Descripción |
|---|---|---|
| `id` | `GameEnums.DifficultyLevel` | Identificador del nivel |
| `display_name` | `String` | Nombre visible en la UI |
| `description` | `String` | Descripción larga (multiline) |
| `pros` | `Array[String]` | Lista de ventajas para mostrar en UI |
| `cons` | `Array[String]` | Lista de desventajas para mostrar en UI |
| `enemy_aggression` | `float` | Multiplicador de agresividad de la IA enemiga. 1.0 = base |
| `attack_frequency` | `float` | Multiplicador de frecuencia de ataques de la IA. 1.0 = base |
| `diplomacy_threshold` | `float` | Umbral mínimo de relación para que la IA acepte pactos. 1.0 = base |
| `economic_bonus` | `float` | Bonificación/penalización económica de la IA. 1.0 = sin modificador |
| `recruitment_criteria` | `float` | Modificador de criterios de reclutamiento de la IA. 1.0 = base |

Todos los campos son `@export` para ser editables desde el Inspector de Godot.

---

## 3. Archivos `.tres` de dificultad

Ubicación: `res://data/difficulties/`

| Archivo | `id` | Descripción resumida |
|---|---|---|
| `difficulty_apprentice.tres` | `APPRENTICE` | Modo accesible, IA menos agresiva, bonificación económica al jugador |
| `difficulty_noble.tres` | `NOBLE` | Equilibrio base; todos los multiplicadores = 1.0 |
| `difficulty_conqueror.tres` | `CONQUEROR` | Máximo desafío, IA implacable, penalización económica |

### Valores base por nivel

| Parámetro | Aprendiz | Noble | Conquistador |
|---|---|---|---|
| `enemy_aggression` | 0.6 | **1.0** | 1.5 |
| `attack_frequency` | 0.6 | **1.0** | 1.5 |
| `diplomacy_threshold` | 0.7 | **1.0** | 1.4 |
| `economic_bonus` | 0.8 | **1.0** | 1.3 |
| `recruitment_criteria` | 0.7 | **1.0** | 1.4 |

> **Convención de multiplicadores:** valores < 1.0 benefician al jugador (IA más débil); valores > 1.0 penalizan al jugador (IA más fuerte). Noble = 1.0 es el punto de equilibrio de diseño.  
> Todos los valores son editables desde el Inspector de Godot sin recompilar.

---

## 4. API añadida a `GameManager`

**Archivo:** `res://core/managers/game_manager.gd`

### Variable privada

```gdscript
var _active_difficulty_profile: DifficultyProfile = null
```

Almacena el perfil activo. Se limpia en `restart_game()`.

### Métodos públicos

#### `select_difficulty(profile: DifficultyProfile) -> bool`

Selecciona y almacena el perfil de dificultad activo.

- Actualiza `game_state.difficulty` con `profile.id`.
- Emite `EventBus.difficulty_selected(profile.id)`.
- Devuelve `false` si `profile` es `null`.

```gdscript
GameManager.select_difficulty(my_profile)
```

#### `get_active_difficulty_profile() -> DifficultyProfile`

Punto de consulta único para IA, economía y diplomacia. Devuelve el `DifficultyProfile` activo, o `null` si no se ha seleccionado aún.

```gdscript
var profile: DifficultyProfile = GameManager.get_active_difficulty_profile()
if profile != null:
    var aggression: float = profile.enemy_aggression
```

### Cambios en métodos existentes

- `start_new_game()`: el campo `game_state.difficulty` ahora es `GameEnums.DifficultyLevel` (antes `String`).
- `restart_game()`: resetea `_active_difficulty_profile = null`.

---

## 5. Señal añadida a `EventBus`

**Archivo:** `res://core/events/event_bus.gd`

```gdscript
signal difficulty_selected(difficulty_id: GameEnums.DifficultyLevel)
```

Emitida por `GameManager.select_difficulty()` cuando el jugador confirma un nivel. Los sistemas de IA, economía y diplomacia pueden conectarse a esta señal para reaccionar al cambio.

---

## 6. Cambios en modelos de datos existentes

### `GameSettings` (`res://data/models/game_settings.gd`)

- Campo `difficulty` cambiado de `String` a `GameEnums.DifficultyLevel`.
- Valor por defecto: `GameEnums.DifficultyLevel.NOBLE`.
- El método `validate()` ya no valida el campo `difficulty` como string (el enum siempre tiene un valor válido).

### `GameState` (`res://core/state/game_state.gd`)

- Campo `difficulty` cambiado de `String = "normal"` a `GameEnums.DifficultyLevel = GameEnums.DifficultyLevel.NOBLE`.
- El método `reset()` restaura a `NOBLE`.

---

## 7. UI: `DifficultySelect.tscn`

**Escena:** `res://scenes/menus/DifficultySelect.tscn`  
**Script:** `res://scenes/menus/difficulty_select.gd` (`class_name DifficultySelectScreen`)

### Jerarquía de nodos

```
DifficultySelect (Control) [script: difficulty_select.gd]
└── SafeArea (MarginContainer)          ← márgenes Android: 48px lat., 64px sup./inf.
    └── MainLayout (VBoxContainer)      ← separation: 24px
        ├── Title (Label)               ← "Selecciona tu Dificultad"
        ├── CardsRow (HBoxContainer)    ← separation: 16px, expand/fill
        │   ├── CardApprentice (Button) ← "🛡 Aprendiz",    min-height 120px
        │   ├── CardNoble (Button)      ← "⚔ Noble",        min-height 120px
        │   └── CardConqueror (Button)  ← "👑 Conquistador", min-height 120px
        ├── DetailPanel (PanelContainer)
        │   └── DetailVBox (VBoxContainer) ← separation: 12px
        │       ├── DetailName (Label)
        │       ├── DetailDescription (Label) ← autowrap, min-width 200px
        │       ├── DetailPros (Label)         ← autowrap, min-width 200px
        │       ├── DetailCons (Label)         ← autowrap, min-width 200px
        │       └── BtnConfirm (Button)        ← "Confirmar", min-height 80px
        └── BtnBack (Button)            ← "← Volver", min-height 64px
```

### Comportamiento del script

| Acción | Resultado |
|---|---|
| Pulsar `CardApprentice/Noble/Conqueror` | Resalta la tarjeta seleccionada (modulate 1.0) y atenúa las demás (0.6). Actualiza el panel de detalle con `display_name`, `description`, `pros` y `cons`. |
| Pulsar `BtnConfirm` | Llama `GameManager.select_difficulty(profile)` → emite `EventBus.difficulty_selected` → transiciona a `GAME_SETUP`. |
| Pulsar `BtnBack` | Llama `GameManager.change_state(MAIN_MENU)`. |

### Carga de perfiles

Los perfiles se cargan en `_ready()` desde `res://data/difficulties/`. Si alguno es `null`, se emite `push_error` y la pantalla queda inoperativa (sin crash).

---

## 8. Restricciones del módulo

- ❌ Sin lógica de IA, economía, combate ni diplomacia.
- ❌ Sin animaciones complejas, shaders ni música.
- ❌ Sin pantallas de escenario ni de familia.
- ✅ Arte placeholder (texto y colores planos) compatible con Android/Mobile renderer.
- ✅ Todos los parámetros de dificultad son editables desde el Inspector sin recompilar.

---

## 9. Archivos creados / modificados

| Archivo | Estado |
|---|---|
| `res://core/constants/game_enums.gd` | ✏️ Modificado — añadido `DifficultyLevel` |
| `res://data/models/difficulty_profile.gd` | ✅ Creado |
| `res://data/models/game_settings.gd` | ✏️ Modificado — `difficulty` ahora es `DifficultyLevel` |
| `res://core/state/game_state.gd` | ✏️ Modificado — `difficulty` ahora es `DifficultyLevel` |
| `res://core/events/event_bus.gd` | ✏️ Modificado — añadida señal `difficulty_selected` |
| `res://core/managers/game_manager.gd` | ✏️ Modificado — añadidos `select_difficulty()` y `get_active_difficulty_profile()` |
| `res://data/difficulties/difficulty_apprentice.tres` | ✅ Creado |
| `res://data/difficulties/difficulty_noble.tres` | ✅ Creado |
| `res://data/difficulties/difficulty_conqueror.tres` | ✅ Creado |
| `res://scenes/menus/DifficultySelect.tscn` | ✅ Creado |
| `res://scenes/menus/difficulty_select.gd` | ✅ Creado |
| `res://docs/modules/M02_difficulty_selection.md` | ✅ Creado (este archivo) |
| `res://docs/PROGRESS.md` | ✏️ Modificado — Módulo 2 marcado como completado |
