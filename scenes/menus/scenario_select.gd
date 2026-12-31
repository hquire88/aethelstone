class_name ScenarioSelectScreen
extends Control

## Pantalla de selección de escenario histórico.
## Muestra una lista de escenarios disponibles y un panel con detalles técnicos.

@onready var _container: GridContainer = %ScenarioGrid
@onready var _label_name: Label = %ScenarioName
@onready var _label_date: Label = %ScenarioDate
@onready var _label_situation: Label = %ScenarioSituation
@onready var _label_factions: Label = %ScenarioFactions
@onready var _btn_confirm: Button = %BtnConfirm
@onready var _btn_back: Button = %BtnBack

var _scenarios: Array[ScenarioData] = []
var _selected_scenario: ScenarioData = null

func _ready() -> void:
	_btn_confirm.disabled = true
	_btn_confirm.pressed.connect(_on_confirm_pressed)
	_btn_back.pressed.connect(_on_back_pressed)
	
	_load_scenarios()

func _load_scenarios() -> void:
	_scenarios = ScenarioLoader.list_scenarios()
	
	# Limpiar contenedor (por si acaso)
	for child in _container.get_children():
		child.queue_free()
	
	for scenario in _scenarios:
		var btn := Button.new()
		btn.text = scenario.display_name
		btn.custom_minimum_size = Vector2(400, 100)
		btn.pressed.connect(_on_scenario_selected.bind(scenario))
		_container.add_child(btn)

func _on_scenario_selected(scenario: ScenarioData) -> void:
	_selected_scenario = scenario
	_btn_confirm.disabled = false
	
	_label_name.text = scenario.display_name
	_label_date.text = "Fecha: %d - %s (%s)" % [
		scenario.start_date.get("year", 0),
		scenario.start_date.get("season", ""),
		str(scenario.start_date.get("month", 1))
	]
	_label_situation.text = scenario.political_situation
	_label_factions.text = "Facciones Activas: %d" % scenario.active_faction_ids.size()

func _on_confirm_pressed() -> void:
	if _selected_scenario == null:
		return
	var ok: bool = GameManager.select_scenario(_selected_scenario.id)
	if not ok:
		push_error("ScenarioSelectScreen: Fallo al confirmar escenario '%s'." % _selected_scenario.id)
		return
	# La transición a FactionSelect (Módulo 4) se añadirá aquí.
	# El estado permanece en GAME_SETUP hasta que el flujo completo esté implementado.

func _on_back_pressed() -> void:
	GameManager.change_state(GameEnums.GameStateType.GAME_SETUP)
