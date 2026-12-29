class_name GameSettings
extends Resource

## Configuración y selección actual para iniciar o gestionar una partida.

@export var difficulty: String = "normal"
@export var selected_scenario_id: String = ""
@export var selected_faction_id: String = ""

func _init(p_difficulty: String = "normal", p_scenario_id: String = "", p_faction_id: String = "") -> void:
	difficulty = p_difficulty
	selected_scenario_id = p_scenario_id
	selected_faction_id = p_faction_id

## Valida que la configuración contenga escenario, facción y dificultad válidos.
func validate() -> bool:
	if selected_scenario_id.is_empty():
		push_error("GameSettings validation failed: 'selected_scenario_id' es obligatorio.")
		return false
	if selected_faction_id.is_empty():
		push_error("GameSettings validation failed: 'selected_faction_id' es obligatorio.")
		return false
	if difficulty.is_empty():
		push_error("GameSettings validation failed: 'difficulty' es obligatorio.")
		return false
	return true
