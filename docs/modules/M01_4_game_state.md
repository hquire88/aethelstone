# Módulo 1.4: GameState (Estado Dinámico de Partida)

## Resumen
La clase `GameState` (`res://core/state/game_state.gd`) es la encargada de mantener y gestionar todo el estado dinámico, mutable y en tiempo de ejecución de una partida activa en Aethelstone.

## Diferenciación: Datos Estáticos vs. Datos Dinámicos

| Categoría | Origen / Definición | Mutabilidad | Dónde se almacena |
| :--- | :--- | :--- | :--- |
| **Datos Estáticos** | Definiciones fijas de diseño (`Resource`: `FactionData`, `TerritoryData`, `ScenarioData`). | Inmutables durante la partida (solo lectura). | Archivos `.tres` en `res://data/` |
| **Datos Dinámicos** | Estado de ejecución actual gestionado por `GameState`. | Mutables y dependientes de las acciones del jugador y la IA. | Instancia activa de `GameState` en memoria |

## Campos de GameState

### 1. Metadatos y Configuración de Partida
- `game_id`: `String` (Identificador único de la sesión de partida actual).
- `current_scenario`: `ScenarioData` (Referencia al recurso estático del escenario seleccionado).
- `difficulty`: `String` (Nivel de dificultad elegido).
- `player_faction`: `FactionData` (Referencia al recurso estático de la facción controlada por el jugador).

### 2. Control de Turnos y Flujo
- `current_turn`: `int` (Número de turno actual de la partida, inicia en 1).
- `active_faction_id`: `String` (ID de la facción que tiene el turno activo en curso).
- `game_state`: `GameEnums.GameStateType` (Estado actual en la máquina de estados global).

### 3. Estado Dinámico del Mundo y Facciones (Runtime)
- `territory_owners`: `Dictionary` (`{ territory_id: faction_id }`) — Control soberano de cada territorio en tiempo real.
- `factions_runtime_data`: `Dictionary` (`{ faction_id: Dictionary }`) — Almacena recursos dinámicos (oro, suministros, moral) de cada facción sin modificar el recurso estático original `FactionData`.

## Métodos Principales
- `reset() -> void`: Limpia y restablece todos los campos dinámicos a sus valores iniciales por defecto, permitiendo iniciar o reiniciar una nueva partida limpiamente.
