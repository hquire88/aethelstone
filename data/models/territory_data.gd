class_name TerritoryData
extends Resource

## Representa los datos estáticos de un territorio en el mapa de juego.

@export var id: String = ""
@export var name: String = ""
@export var neighboring_territory_ids: Array[String] = []

func _init(p_id: String = "", p_name: String = "", p_neighbors: Array[String] = []) -> void:
	id = p_id
	name = p_name
	neighboring_territory_ids = p_neighbors

## Valida que los campos obligatorios estén presentes.
func validate() -> bool:
	if id.is_empty() or name.is_empty():
		push_error("TerritoryData validation failed: 'id' y 'name' son obligatorios.")
		return false
	return true
