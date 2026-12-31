class_name ScenarioData
extends Resource

## Representa la configuración inicial completa de un escenario histórico.

@export var id: String = ""
@export var order_index: int = 0
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var start_date: Dictionary = {"year": 0, "month": 1, "season": "Spring"}
@export var political_situation: String = ""
@export var active_faction_ids: Array[String] = []

## Configuración de provincias: province_id, owner_faction_id, governor_id, resources, troops, relic_ids
@export var provinces_setup: Array[Dictionary] = []

## Configuración de personajes: character_id, faction_id, province_id, role
@export var characters_setup: Array[Dictionary] = []

## Relaciones diplomáticas: faction_a, faction_b, relation_level, status
@export var diplomatic_relations: Array[Dictionary] = []

func _init(p_id: String = "", p_display_name: String = "", p_description: String = "") -> void:
	id = p_id
	display_name = p_display_name
	description = p_description

## Verifica campos obligatorios y consistencia mínima de los datos.
func is_valid(deep_check: bool = true) -> bool:
	if id.is_empty():
		push_error("ScenarioData: 'id' está vacío.")
		return false
	if display_name.is_empty():
		push_error("ScenarioData: 'display_name' está vacío.")
		return false
	if order_index <= 0:
		push_error("ScenarioData: 'order_index' debe ser mayor que 0.")
		return false
	
	if deep_check:
		if active_faction_ids.is_empty():
			push_error("ScenarioData: 'active_faction_ids' no puede estar vacío.")
			return false
		if provinces_setup.is_empty():
			push_error("ScenarioData: 'provinces_setup' no puede estar vacío.")
			return false
	return true

## Alias para compatibilidad con validaciones previas si existen.
func validate() -> bool:
	return is_valid()
