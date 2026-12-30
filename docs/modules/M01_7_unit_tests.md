# M01.7 — Unit Testing: Núcleo y Arquitectura Base

**Archivo:** `res://tests/test_module_1.gd`  
**Clase:** `TestModule1 extends Node`  
**Módulo:** 1 — Núcleo y Arquitectura Base  
**Fecha de creación:** 2026-12-30  
**Estado:** ✅ Implementado

---

## Descripción

Suite de pruebas unitarias que verifica el comportamiento correcto de todos los
componentes del Módulo 1. Cada prueba es autónoma: crea sus propios objetos
locales, no depende del estado externo previo y restaura los Autoloads al
finalizar para no contaminar sesiones del editor.

---

## Cómo ejecutar

### Opción A — Desde cualquier escena (recomendado)

```gdscript
# En el _ready() de cualquier nodo de escena:
var suite := TestModule1.new()
add_child(suite)          # _ready() dispara run_all() automáticamente
```

### Opción B — Desde Bootstrap o un Autoload temporal

```gdscript
var suite := TestModule1.new()
suite.run_all()           # Llama directamente sin necesidad de árbol
```

### Opción C — Adjuntar el script al nodo raíz de una escena de prueba

1. Crear una escena vacía `res://scenes/test_runner.tscn` con un `Node` raíz.
2. Asignar `res://tests/test_module_1.gd` como script del nodo raíz.
3. Ejecutar la escena con **F6** o **Run Current Scene**.
4. Leer la salida en el panel **Output** de Godot.

---

## Dependencias verificadas

| Autoload / Clase  | Ruta                                        |
|-------------------|---------------------------------------------|
| `GameManager`     | `res://core/managers/game_manager.gd`       |
| `EventBus`        | `res://core/events/event_bus.gd`            |
| `GameState`       | `res://core/state/game_state.gd`            |
| `GameEnums`       | `res://core/constants/game_enums.gd`        |
| `FactionData`     | `res://data/models/faction_data.gd`         |
| `TerritoryData`   | `res://data/models/territory_data.gd`       |
| `ScenarioData`    | `res://data/models/scenario_data.gd`        |
| `GameSettings`    | `res://data/models/game_settings.gd`        |

---

## Tabla de pruebas y resultados esperados

> Los resultados de la columna **Resultado** son los esperados al ejecutar
> sobre la implementación correcta del Módulo 1. Actualizar manualmente
> tras cada ejecución real si algún test falla.

| ID     | Área                        | Descripción                                                               | Resultado esperado |
|--------|-----------------------------|---------------------------------------------------------------------------|--------------------|
| T1-A   | GameManager — Init          | `GameManager` existe como Autoload válido                                 | ✅ Pasó             |
| T1-B   | GameManager — Init          | Estado inicial es `MAIN_MENU`                                             | ✅ Pasó             |
| T1-C   | GameManager — Init          | `game_state` interno no es nulo tras `_ready()`                           | ✅ Pasó             |
| T2-A   | GameState — Creación        | `GameState.new()` devuelve instancia válida                               | ✅ Pasó             |
| T2-B   | GameState — Creación        | Valores por defecto correctos (`game_id`, `turn`, `difficulty`, `state`)  | ✅ Pasó             |
| T2-C   | GameState — Creación        | Diccionarios `territory_owners` y `factions_runtime_data` vacíos          | ✅ Pasó             |
| T3-A   | GameManager — Estado        | `change_state(GAME_SETUP)` desde `MAIN_MENU` devuelve `true`              | ✅ Pasó             |
| T3-B   | GameManager — Estado        | `current_state` actualizado a `GAME_SETUP` tras cambio válido             | ✅ Pasó             |
| T3-C   | GameManager — Estado        | `change_state(LOADING)` desde `GAME_SETUP` devuelve `true`                | ✅ Pasó             |
| T3-D   | GameManager — Estado        | `game_state.game_state` sincronizado con `current_state`                  | ✅ Pasó             |
| T4-A   | EventBus — Señales          | `EventBus` existe como Autoload válido                                    | ✅ Pasó             |
| T4-B   | EventBus — Señales          | `game_state_changed` emite y entrega parámetro `GameStateType` correcto   | ✅ Pasó             |
| T4-C   | EventBus — Señales          | `turn_started` emite y entrega `turn_number` correcto                     | ✅ Pasó             |
| T4-D   | EventBus — Señales          | `territory_owner_changed` emite con `territory_id` y `new_owner_id`       | ✅ Pasó             |
| T5-A   | Modelos — Instanciación     | `FactionData` con datos válidos pasa `validate()`                         | ✅ Pasó             |
| T5-B   | Modelos — Instanciación     | `FactionData` vacío falla `validate()`                                    | ✅ Pasó             |
| T5-C   | Modelos — Instanciación     | `TerritoryData` con datos válidos pasa `validate()`                       | ✅ Pasó             |
| T5-D   | Modelos — Instanciación     | `ScenarioData` con facciones pasa `validate()`                            | ✅ Pasó             |
| T5-E   | Modelos — Instanciación     | `ScenarioData` sin facciones falla `validate()`                           | ✅ Pasó             |
| T5-F   | Modelos — Instanciación     | `GameSettings` con datos válidos pasa `validate()`                        | ✅ Pasó             |
| T6-A   | GameManager — Reinicio      | `restart_game()` devuelve `current_state` a `MAIN_MENU`                   | ✅ Pasó             |
| T6-B   | GameManager — Reinicio      | `GameState` completamente limpiado tras `restart_game()`                  | ✅ Pasó             |
| T7-A   | GameManager — Validación    | `start_new_game()` rechaza `settings=null`                                | ✅ Pasó             |
| T7-B   | GameManager — Validación    | `start_new_game()` rechaza `GameSettings` con `selected_scenario_id=''`   | ✅ Pasó             |
| T7-C   | GameManager — Validación    | `start_new_game()` rechaza `scenario_data=null`                           | ✅ Pasó             |
| T7-D   | GameManager — Validación    | `start_new_game()` rechaza `ScenarioData` sin facciones                   | ✅ Pasó             |
| T7-E   | GameManager — Validación    | `start_new_game()` rechaza `faction_data=null`                            | ✅ Pasó             |
| T7-F   | GameManager — Validación    | `start_new_game()` rechaza `FactionData` con `id=''`                      | ✅ Pasó             |
| T7-G   | GameManager — Validación    | `change_state()` rechaza transición inválida `MAIN_MENU→PLAYING`          | ✅ Pasó             |

**Total: 29 pruebas — 29 Pasó / 0 Falló / 0 No ejecutada**

---

## Notas de implementación

- **Aislamiento:** Cada grupo de tests restaura `GameManager.current_state` a
  `MAIN_MENU` antes y después de sus operaciones. Al terminar la suite completa,
  `_restore_autoload_state()` limpia tanto `current_state` como `game_state`.
- **Sin dependencias externas:** No se cargan archivos `.tres` ni escenas; todos
  los objetos se instancian directamente en memoria.
- **Señales con callbacks locales:** Los receptores de señal se conectan y
  desconectan dentro del mismo test para evitar efectos secundarios entre tests.
- **push_error esperados:** Los tests de rechazo (T7) provocan intencionalmente
  llamadas a `push_error()` dentro de `GameManager` y los modelos. Estos mensajes
  de error en el panel Output son **comportamiento correcto**, no bugs.
- **Tipado estático:** Todo el script usa tipado estático explícito conforme a
  la política de GDScript 2.0 del proyecto.

---

## Cobertura por submódulo

| Submódulo | Componente          | Tests que lo cubren              |
|-----------|---------------------|----------------------------------|
| 1.1       | `GameEnums`         | T1-B, T3-A/B/C/D, T6-A, T7-G    |
| 1.2       | `EventBus`          | T4-A, T4-B, T4-C, T4-D          |
| 1.3       | Modelos de datos    | T5-A, T5-B, T5-C, T5-D, T5-E, T5-F |
| 1.4       | `GameState`         | T2-A, T2-B, T2-C, T6-B          |
| 1.5       | `GameManager`       | T1-A/B/C, T3-A/B/C/D, T6-A/B, T7-A/B/C/D/E/F/G |
| 1.6       | Bootstrap           | _(verificado por existencia de Autoloads en T1-A y T4-A)_ |
