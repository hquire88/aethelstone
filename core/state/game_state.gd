# res://core/state/game_state.gd
class_name GameState
extends Node

## Almacena el estado dinámico y mutable de la partida actual.
## Separa completamente los datos de ejecución en tiempo de partida de las definiciones estáticas (Resources).

# --- Campos dinámicos de partida ---
var game_id: String = ""
var current_scenario: ScenarioData = null
var difficulty: GameEnums.DifficultyLevel = GameEnums.DifficultyLevel.NOBLE
var player_faction: FactionData = null
var current_turn: int = 1
var active_faction_id: String = ""
var game_state: GameEnums.GameStateType = GameEnums.GameStateType.MAIN_MENU

# --- Estados dinámicos del mundo y facciones (Runtime) ---
# Mapeo de ID de territorio a ID de la facción propietaria actual: { territory_id: faction_id }
var territory_owners: Dictionary = {}

# Mapeo de ID de facción a sus datos dinámicos de partida (ej. recursos, treasury, etc.): { faction_id: Dictionary }
var factions_runtime_data: Dictionary = {}

## Restablece todos los datos dinámicos de la partida a sus valores iniciales por defecto.
func reset() -> void:
	game_id = ""
	current_scenario = null
	difficulty = GameEnums.DifficultyLevel.NOBLE
	player_faction = null
	current_turn = 1
	active_faction_id = ""
	game_state = GameEnums.GameStateType.MAIN_MENU
	territory_owners.clear()
	factions_runtime_data.clear()
