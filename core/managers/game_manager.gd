# res://core/managers/game_manager.gd
extends Node

## Singleton (Autoload) GameManager
## Coordina el flujo global del juego, la máquina de estados y la inicialización de partidas.

var game_state: GameState = null
var current_state: GameEnums.GameStateType = GameEnums.GameStateType.MAIN_MENU

## Perfil de dificultad activo. Se asigna desde DifficultySelect y se consulta por IA, economía y diplomacia.
var _active_difficulty_profile: DifficultyProfile = null
## Escenario activo cargado.
var _active_scenario: ScenarioData = null

func _ready() -> void:
	game_state = GameState.new()
	add_child(game_state)
	current_state = GameEnums.GameStateType.MAIN_MENU

# ---------------------------------------------------------------------------
# Máquina de estados
# ---------------------------------------------------------------------------

## Cambia el estado actual del juego validando la transición permitida.
func change_state(new_state: GameEnums.GameStateType) -> bool:
	if not _is_valid_transition(current_state, new_state):
		push_error("GameManager: Transición de estado inválida de %s a %s" % [GameEnums.GameStateType.keys()[current_state], GameEnums.GameStateType.keys()[new_state]])
		return false

	current_state = new_state
	game_state.game_state = current_state
	EventBus.game_state_changed.emit(current_state)
	return true

## Valida si una transición entre estados está permitida por la máquina de estados.
func _is_valid_transition(from: GameEnums.GameStateType, to: GameEnums.GameStateType) -> bool:
	if from == to:
		return true
	match from:
		GameEnums.GameStateType.MAIN_MENU:
			return to in [GameEnums.GameStateType.GAME_SETUP, GameEnums.GameStateType.LOADING]
		GameEnums.GameStateType.GAME_SETUP:
			return to in [GameEnums.GameStateType.MAIN_MENU, GameEnums.GameStateType.LOADING]
		GameEnums.GameStateType.LOADING:
			return to in [GameEnums.GameStateType.PLAYING]
		GameEnums.GameStateType.PLAYING:
			return to in [GameEnums.GameStateType.PAUSED, GameEnums.GameStateType.BATTLE, GameEnums.GameStateType.GAME_OVER, GameEnums.GameStateType.MAIN_MENU]
		GameEnums.GameStateType.PAUSED:
			return to in [GameEnums.GameStateType.PLAYING, GameEnums.GameStateType.MAIN_MENU]
		GameEnums.GameStateType.BATTLE:
			return to in [GameEnums.GameStateType.PLAYING, GameEnums.GameStateType.GAME_OVER]
		GameEnums.GameStateType.GAME_OVER:
			return to in [GameEnums.GameStateType.MAIN_MENU, GameEnums.GameStateType.GAME_SETUP]
	return false

# ---------------------------------------------------------------------------
# Dificultad
# ---------------------------------------------------------------------------

## Selecciona y almacena el perfil de dificultad activo.
## Actualiza game_state.difficulty y emite EventBus.difficulty_selected.
## Devuelve false si el perfil es nulo.
func select_difficulty(profile: DifficultyProfile) -> bool:
	if profile == null:
		push_error("GameManager: select_difficulty recibió un DifficultyProfile nulo.")
		return false
	_active_difficulty_profile = profile
	game_state.difficulty = profile.id
	EventBus.difficulty_selected.emit(profile.id)
	return true

## Devuelve el DifficultyProfile activo para que IA, economía y diplomacia consulten sus parámetros.
## Puede ser null si todavía no se ha seleccionado dificultad.
func get_active_difficulty_profile() -> DifficultyProfile:
	return _active_difficulty_profile

# ---------------------------------------------------------------------------
# Escenarios
# ---------------------------------------------------------------------------

## Selecciona y carga el escenario activo.
## Actualiza game_state.current_scenario y emite EventBus.scenario_selected.
func select_scenario(scenario_id: String) -> bool:
	var scenario := ScenarioLoader.load_scenario(scenario_id)
	if scenario == null:
		push_error("GameManager: Fallo al cargar escenario %s" % scenario_id)
		return false
	
	_active_scenario = scenario
	game_state.current_scenario = scenario
	EventBus.scenario_selected.emit(scenario_id)
	return true

## Devuelve el escenario activo cargado.
func get_active_scenario() -> ScenarioData:
	return _active_scenario

# ---------------------------------------------------------------------------
# Flujo de partida
# ---------------------------------------------------------------------------

## Inicializa una nueva partida validando estrictamente los GameSettings, escenario y facción.
## Rechaza explícitamente configuraciones inválidas notificando el error.
func start_new_game(settings: GameSettings, scenario_data: ScenarioData, player_faction_data: FactionData) -> bool:
	if settings == null or not settings.validate():
		push_error("GameManager: Rechazo de configuración - GameSettings inválido o nulo.")
		return false

	if scenario_data == null or not scenario_data.validate():
		push_error("GameManager: Rechazo de configuración - ScenarioData inválido o nulo.")
		return false

	if player_faction_data == null or not player_faction_data.validate():
		push_error("GameManager: Rechazo de configuración - FactionData inválido o nulo.")
		return false

	if not change_state(GameEnums.GameStateType.LOADING):
		return false

	# Inicializar y poblar el estado de la partida
	game_state.reset()
	game_state.game_id = "game_%d" % Time.get_unix_time_from_system()
	game_state.difficulty = settings.difficulty
	game_state.current_scenario = scenario_data
	game_state.player_faction = player_faction_data
	game_state.active_faction_id = player_faction_data.id

	if not change_state(GameEnums.GameStateType.PLAYING):
		return false

	EventBus.game_started.emit()
	return true

## Reinicia la partida actual restableciendo el GameState y volviendo al menú principal.
func restart_game() -> void:
	if game_state:
		game_state.reset()
	_active_difficulty_profile = null
	change_state(GameEnums.GameStateType.MAIN_MENU)

## Finaliza la partida activa emitiendo el evento correspondiente.
func end_game() -> void:
	if current_state == GameEnums.GameStateType.PLAYING or current_state == GameEnums.GameStateType.BATTLE:
		change_state(GameEnums.GameStateType.GAME_OVER)
		EventBus.game_ended.emit()
