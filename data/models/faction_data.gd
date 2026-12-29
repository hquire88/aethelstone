class_name FactionData
extends Resource

## Representa los datos estáticos de una facción en el juego.

@export var id: String = ""
@export var name: String = ""
@export var culture: String = ""
@export_multiline var description: String = ""

func _init(p_id: String = "", p_name: String = "", p_culture: String = "", p_description: String = "") -> void:
	id = p_id
	name = p_name
	culture = p_culture
	description = p_description

## Valida que los campos obligatorios estén presentes.
func validate() -> bool:
	if id.is_empty() or name.is_empty():
		push_error("FactionData validation failed: 'id' y 'name' son obligatorios.")
		return false
	return true
