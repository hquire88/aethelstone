class_name ScenarioLoader
extends Object

## Servicio encargado de listar y cargar escenarios desde archivos JSON.

const SCENARIOS_DIR: String = "res://data/scenarios/"

## Retorna una lista de ScenarioData con metadatos básicos para el menú.
static func list_scenarios() -> Array[ScenarioData]:
	var scenarios: Array[ScenarioData] = []
	var dir := DirAccess.open(SCENARIOS_DIR)
	
	if dir:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				var scenario := load_scenario(file_name.replace(".json", ""), true)
				if scenario:
					scenarios.append(scenario)
			file_name = dir.get_next()
	else:
		push_error("ScenarioLoader: No se pudo abrir el directorio de escenarios: %s" % SCENARIOS_DIR)
	
	scenarios.sort_custom(func(a, b): return a.order_index < b.order_index)
	return scenarios

## Carga un escenario completo desde su ID.
## Si p_metadata_only es true, solo carga los campos descriptivos.
static func load_scenario(scenario_id: String, p_metadata_only: bool = false) -> ScenarioData:
	var path := SCENARIOS_DIR + scenario_id + ".json"
	if not FileAccess.file_exists(path):
		push_error("ScenarioLoader: El archivo no existe: %s" % path)
		return null
	
	var json_as_text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	var error := json.parse(json_as_text)
	
	if error != OK:
		push_error("ScenarioLoader: Error al parsear JSON (%s) en linea %d: %s" % [scenario_id, json.get_error_line(), json.get_error_message()])
		return null
	
	var data: Dictionary = json.data
	var scenario := ScenarioData.new()
	
	scenario.id = data.get("id", "")
	scenario.order_index = data.get("order_index", 0)
	scenario.display_name = data.get("display_name", "")
	scenario.description = data.get("description", "")
	scenario.start_date = data.get("start_date", {"year": 0, "month": 1, "season": "Spring"})
	scenario.political_situation = data.get("political_situation", "")
	scenario.active_faction_ids = Array(data.get("active_faction_ids", []), TYPE_STRING, &"", null)
	
	if not p_metadata_only:
		scenario.provinces_setup = Array(data.get("provinces_setup", []), TYPE_DICTIONARY, &"", null)
		scenario.characters_setup = Array(data.get("characters_setup", []), TYPE_DICTIONARY, &"", null)
		scenario.diplomatic_relations = Array(data.get("diplomatic_relations", []), TYPE_DICTIONARY, &"", null)
	
	if not scenario.is_valid(not p_metadata_only):
		push_error("ScenarioLoader: Escenario cargado inválido: %s" % scenario_id)
		return null
		
	return scenario
