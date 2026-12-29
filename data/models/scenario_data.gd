class_name ScenarioData
extends Resource

## Representa un escenario o campaña jugable con sus facciones disponibles.

@export var id: String = ""
@export var name: String = ""
@export_multiline var description: String = ""
@export var available_faction_ids: Array[String] = []

func _init(p_id: String = "", p_name: String = "", p_description: String = "", p_factions: Array[String] = []) -> void:
	id = p_id
	name = p_name
	description = p_description
	available_faction_ids = p_factions

## Valida que los campos obligatorios y las facciones disponibles estén definidos.
func validate() -> bool:
	if id.is_empty() or name.is_empty():
		push_error("ScenarioData validation failed: 'id' y 'name' son obligatorios.")
		return false
	if available_faction_ids.is_empty():
		push_error("ScenarioData validation failed: 'available_faction_ids' no puede estar vacío.")
		return false
	return true
