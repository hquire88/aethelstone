## res://tests/test_module_1.gd
## Suite de pruebas unitarias del Módulo 1: Núcleo y Arquitectura Base.
## Ejecutar: adjuntar a cualquier nodo en una escena de prueba y correr la escena,
## o registrar como Autoload temporal para ejecución automática al arrancar.
##
## Cada prueba es autónoma: crea sus propios objetos locales, no depende de
## estado externo previo y restaura el estado de los Autoloads al finalizar.
##
## Uso rápido desde Bootstrap o cualquier escena:
##   var suite := TestModule1.new()
##   suite.run_all()

class_name TestModule1
extends Node

# ---------------------------------------------------------------------------
# Tipos internos
# ---------------------------------------------------------------------------

## Resultado individual de una prueba.
class TestResult:
	var name: String = ""
	var passed: bool = false
	var message: String = ""

	func _init(p_name: String, p_passed: bool, p_message: String = "") -> void:
		name = p_name
		passed = p_passed
		message = p_message

# ---------------------------------------------------------------------------
# Estado de la suite
# ---------------------------------------------------------------------------

var _results: Array[TestResult] = []
var _pass_count: int = 0
var _fail_count: int = 0

# Estado original de GameManager para restaurar al terminar
var _original_gm_state: GameEnums.GameStateType = GameEnums.GameStateType.MAIN_MENU

# ---------------------------------------------------------------------------
# Punto de entrada principal
# ---------------------------------------------------------------------------

## Ejecuta todas las pruebas y muestra el resumen en consola.
func run_all() -> void:
	_results.clear()
	_pass_count = 0
	_fail_count = 0

	print("")
	print("=================================================================")
	print("  AETHELSTONE — Suite de Pruebas: Módulo 1 (Núcleo y Base)")
	print("=================================================================")

	_save_autoload_state()

	_run_test_1_game_manager_init()
	_run_test_2_game_state_creation()
	_run_test_3_valid_state_change()
	_run_test_4_event_bus_signals()
	_run_test_5_data_model_instantiation()
	_run_test_6_game_restart()
	_run_test_7_invalid_config_rejection()

	_restore_autoload_state()
	_print_summary()

# ---------------------------------------------------------------------------
# Helpers internos
# ---------------------------------------------------------------------------

func _save_autoload_state() -> void:
	if is_instance_valid(GameManager):
		_original_gm_state = GameManager.current_state

func _restore_autoload_state() -> void:
	## Devuelve GameManager a MAIN_MENU para no contaminar la sesión del editor.
	if is_instance_valid(GameManager):
		if GameManager.game_state != null:
			GameManager.game_state.reset()
		GameManager.current_state = GameEnums.GameStateType.MAIN_MENU
		if GameManager.game_state != null:
			GameManager.game_state.game_state = GameEnums.GameStateType.MAIN_MENU

func _record(result: TestResult) -> void:
	_results.append(result)
	var icon: String = "✔" if result.passed else "✘"
	var status: String = "PASÓ" if result.passed else "FALLÓ"
	var detail: String = (" — " + result.message) if result.message != "" else ""
	print("  [%s] %s: %s%s" % [icon, status, result.name, detail])
	if result.passed:
		_pass_count += 1
	else:
		_fail_count += 1

func _assert(condition: bool, test_name: String, ok_msg: String = "", fail_msg: String = "") -> void:
	var msg: String = ok_msg if condition else fail_msg
	_record(TestResult.new(test_name, condition, msg))

# ---------------------------------------------------------------------------
# TEST 1 — Inicialización de GameManager
# ---------------------------------------------------------------------------

func _run_test_1_game_manager_init() -> void:
	print("")
	print("--- TEST 1: Inicialización de GameManager ---")

	# 1a. El Autoload existe como nodo válido
	var gm_exists: bool = is_instance_valid(GameManager)
	_assert(gm_exists,
		"T1-A GameManager existe como Autoload",
		"Autoload válido encontrado en el árbol",
		"GameManager no es una instancia válida — ¿está registrado como Autoload?")

	if not gm_exists:
		return

	# 1b. Estado inicial es MAIN_MENU
	var init_state_ok: bool = (GameManager.current_state == GameEnums.GameStateType.MAIN_MENU)
	_assert(init_state_ok,
		"T1-B Estado inicial es MAIN_MENU",
		"current_state == MAIN_MENU",
		"current_state esperado MAIN_MENU, obtenido: %s" % GameEnums.GameStateType.keys()[GameManager.current_state])

	# 1c. game_state interno no es nulo
	var gs_not_null: bool = (GameManager.game_state != null)
	_assert(gs_not_null,
		"T1-C GameState interno no es nulo tras _ready()",
		"game_state instanciado correctamente",
		"GameManager.game_state es null tras inicialización")

# ---------------------------------------------------------------------------
# TEST 2 — Creación de GameState
# ---------------------------------------------------------------------------

func _run_test_2_game_state_creation() -> void:
	print("")
	print("--- TEST 2: Creación de GameState ---")

	# Instanciamos un GameState local independiente del Autoload
	var gs: GameState = GameState.new()
	var created: bool = is_instance_valid(gs)
	_assert(created,
		"T2-A GameState se instancia correctamente",
		"GameState.new() devuelve instancia válida",
		"GameState.new() devolvió instancia inválida")

	if not created:
		return

	# 2b. Valores por defecto
	var defaults_ok: bool = (
		gs.game_id == ""
		and gs.current_turn == 1
		and gs.active_faction_id == ""
		and gs.difficulty == "normal"
		and gs.game_state == GameEnums.GameStateType.MAIN_MENU
	)
	_assert(defaults_ok,
		"T2-B Valores por defecto correctos",
		"game_id='', turn=1, difficulty='normal', state=MAIN_MENU",
		"Valores por defecto incorrectos: id='%s' turn=%d diff='%s' state=%s"
			% [gs.game_id, gs.current_turn, gs.difficulty,
			   GameEnums.GameStateType.keys()[gs.game_state]])

	# 2c. Diccionarios vacíos por defecto
	var dicts_ok: bool = (gs.territory_owners.is_empty() and gs.factions_runtime_data.is_empty())
	_assert(dicts_ok,
		"T2-C Diccionarios de runtime vacíos por defecto",
		"territory_owners y factions_runtime_data vacíos",
		"Diccionarios no vacíos en un GameState recién creado")

	gs.free()

# ---------------------------------------------------------------------------
# TEST 3 — Cambio válido de estado
# ---------------------------------------------------------------------------

func _run_test_3_valid_state_change() -> void:
	print("")
	print("--- TEST 3: Cambio válido de estado ---")

	if not is_instance_valid(GameManager):
		_record(TestResult.new("T3 Cambio de estado", false, "GameManager no disponible — omitido"))
		return

	# Forzamos punto de partida conocido
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 3a. MAIN_MENU → GAME_SETUP (transición permitida)
	var ok_a: bool = GameManager.change_state(GameEnums.GameStateType.GAME_SETUP)
	_assert(ok_a,
		"T3-A MAIN_MENU → GAME_SETUP (permitida)",
		"change_state devolvió true",
		"change_state devolvió false en transición válida MAIN_MENU→GAME_SETUP")

	var state_updated_a: bool = (GameManager.current_state == GameEnums.GameStateType.GAME_SETUP)
	_assert(state_updated_a,
		"T3-B current_state actualizado a GAME_SETUP",
		"current_state == GAME_SETUP",
		"current_state no se actualizó: %s" % GameEnums.GameStateType.keys()[GameManager.current_state])

	# 3c. GAME_SETUP → LOADING (permitida)
	var ok_c: bool = GameManager.change_state(GameEnums.GameStateType.LOADING)
	_assert(ok_c,
		"T3-C GAME_SETUP → LOADING (permitida)",
		"change_state devolvió true",
		"change_state devolvió false en transición válida GAME_SETUP→LOADING")

	# 3d. game_state interno sincronizado
	var sync_ok: bool = (
		GameManager.game_state != null
		and GameManager.game_state.game_state == GameManager.current_state
	)
	_assert(sync_ok,
		"T3-D GameState interno sincronizado con current_state",
		"game_state.game_state == current_state",
		"Desincronía: GameManager.current_state=%s vs game_state.game_state=%s"
			% [GameEnums.GameStateType.keys()[GameManager.current_state],
			   GameEnums.GameStateType.keys()[GameManager.game_state.game_state]])

	# Restaurar a MAIN_MENU para las siguientes pruebas
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

# ---------------------------------------------------------------------------
# TEST 4 — Emisión de señales en EventBus
# ---------------------------------------------------------------------------

## Contador auxiliar para verificar recepciones de señal.
var _signal_received_count: int = 0
var _last_received_state: GameEnums.GameStateType = GameEnums.GameStateType.MAIN_MENU
var _last_received_turn: int = -1
var _last_territory_id: String = ""
var _last_owner_id: String = ""

func _on_test_game_state_changed(new_state: GameEnums.GameStateType) -> void:
	_signal_received_count += 1
	_last_received_state = new_state

func _on_test_turn_started(turn_number: int) -> void:
	_signal_received_count += 1
	_last_received_turn = turn_number

func _on_test_territory_changed(territory_id: String, new_owner_id: String) -> void:
	_signal_received_count += 1
	_last_territory_id = territory_id
	_last_owner_id = new_owner_id

func _run_test_4_event_bus_signals() -> void:
	print("")
	print("--- TEST 4: Emisión de señales en EventBus ---")

	var eb_exists: bool = is_instance_valid(EventBus)
	_assert(eb_exists,
		"T4-A EventBus existe como Autoload",
		"Autoload válido encontrado",
		"EventBus no es una instancia válida — ¿está registrado como Autoload?")

	if not eb_exists:
		return

	# 4b. game_state_changed
	_signal_received_count = 0
	EventBus.game_state_changed.connect(_on_test_game_state_changed)
	EventBus.game_state_changed.emit(GameEnums.GameStateType.PLAYING)
	EventBus.game_state_changed.disconnect(_on_test_game_state_changed)

	var sc_ok: bool = (_signal_received_count == 1 and _last_received_state == GameEnums.GameStateType.PLAYING)
	_assert(sc_ok,
		"T4-B game_state_changed emite y entrega parámetro correcto",
		"Señal recibida con estado PLAYING",
		"Señal no recibida o parámetro incorrecto (count=%d, state=%s)"
			% [_signal_received_count, GameEnums.GameStateType.keys()[_last_received_state]])

	# 4c. turn_started
	_signal_received_count = 0
	EventBus.turn_started.connect(_on_test_turn_started)
	EventBus.turn_started.emit(5)
	EventBus.turn_started.disconnect(_on_test_turn_started)

	var ts_ok: bool = (_signal_received_count == 1 and _last_received_turn == 5)
	_assert(ts_ok,
		"T4-C turn_started emite y entrega turn_number correcto",
		"Señal recibida con turn_number=5",
		"Señal no recibida o turn_number incorrecto (count=%d, turn=%d)"
			% [_signal_received_count, _last_received_turn])

	# 4d. territory_owner_changed
	_signal_received_count = 0
	EventBus.territory_owner_changed.connect(_on_test_territory_changed)
	EventBus.territory_owner_changed.emit("territory_01", "faction_north")
	EventBus.territory_owner_changed.disconnect(_on_test_territory_changed)

	var tc_ok: bool = (
		_signal_received_count == 1
		and _last_territory_id == "territory_01"
		and _last_owner_id == "faction_north"
	)
	_assert(tc_ok,
		"T4-D territory_owner_changed emite con parámetros correctos",
		"territory_id='territory_01', new_owner_id='faction_north'",
		"Señal no recibida o parámetros incorrectos (count=%d, tid='%s', oid='%s')"
			% [_signal_received_count, _last_territory_id, _last_owner_id])

# ---------------------------------------------------------------------------
# TEST 5 — Instanciación de modelos de datos
# ---------------------------------------------------------------------------

func _run_test_5_data_model_instantiation() -> void:
	print("")
	print("--- TEST 5: Instanciación de modelos de datos ---")

	# 5a. FactionData
	var fd: FactionData = FactionData.new("faction_test", "Facción Test", "Anglo-Saxon", "Una facción de prueba.")
	var fd_valid: bool = (fd != null and fd.id == "faction_test" and fd.name == "Facción Test" and fd.validate())
	_assert(fd_valid,
		"T5-A FactionData instanciado y validado correctamente",
		"id='faction_test', name='Facción Test', validate()=true",
		"FactionData inválido o validate() devolvió false")

	var fd_empty: FactionData = FactionData.new()
	var fd_empty_invalid: bool = not fd_empty.validate()
	_assert(fd_empty_invalid,
		"T5-B FactionData vacío falla validate()",
		"validate() devolvió false para FactionData sin id ni name",
		"validate() devolvió true para FactionData vacío — validación incorrecta")

	# 5c. TerritoryData
	var td: TerritoryData = TerritoryData.new("territory_01", "Northumbria", ["territory_02", "territory_03"])
	var td_valid: bool = (td != null and td.id == "territory_01" and td.name == "Northumbria" and td.validate())
	_assert(td_valid,
		"T5-C TerritoryData instanciado y validado correctamente",
		"id='territory_01', name='Northumbria', validate()=true",
		"TerritoryData inválido o validate() devolvió false")

	# 5d. ScenarioData
	var sd: ScenarioData = ScenarioData.new("scenario_01", "La Conquista", "Descripción.", ["faction_test"])
	var sd_valid: bool = (sd != null and sd.id == "scenario_01" and sd.validate())
	_assert(sd_valid,
		"T5-D ScenarioData instanciado y validado correctamente",
		"id='scenario_01', validate()=true",
		"ScenarioData inválido o validate() devolvió false")

	var sd_no_factions: ScenarioData = ScenarioData.new("scenario_02", "Sin Facciones", "", [])
	var sd_no_factions_invalid: bool = not sd_no_factions.validate()
	_assert(sd_no_factions_invalid,
		"T5-E ScenarioData sin facciones falla validate()",
		"validate() devolvió false para ScenarioData sin facciones",
		"validate() devolvió true para ScenarioData sin facciones — validación incorrecta")

	# 5f. GameSettings
	var gs: GameSettings = GameSettings.new("hard", "scenario_01", "faction_test")
	var gs_valid: bool = (gs != null and gs.difficulty == "hard" and gs.validate())
	_assert(gs_valid,
		"T5-F GameSettings instanciado y validado correctamente",
		"difficulty='hard', validate()=true",
		"GameSettings inválido o validate() devolvió false")

# ---------------------------------------------------------------------------
# TEST 6 — Reinicio de partida
# ---------------------------------------------------------------------------

func _run_test_6_game_restart() -> void:
	print("")
	print("--- TEST 6: Reinicio de partida ---")

	if not is_instance_valid(GameManager):
		_record(TestResult.new("T6 Reinicio de partida", false, "GameManager no disponible — omitido"))
		return

	# Poblamos el GameState con datos ficticios para verificar que reset() los limpia
	if GameManager.game_state != null:
		GameManager.game_state.game_id = "game_dirty_test"
		GameManager.game_state.current_turn = 42
		GameManager.game_state.active_faction_id = "faction_dirty"
		GameManager.game_state.difficulty = "impossible"
		GameManager.game_state.territory_owners["territory_01"] = "faction_dirty"
		GameManager.game_state.factions_runtime_data["faction_dirty"] = {"gold": 999}

	# Forzamos un estado no-MAIN_MENU para verificar que restart_game() lo devuelve
	GameManager.current_state = GameEnums.GameStateType.PLAYING

	GameManager.restart_game()

	# 6a. Estado vuelve a MAIN_MENU
	var state_reset: bool = (GameManager.current_state == GameEnums.GameStateType.MAIN_MENU)
	_assert(state_reset,
		"T6-A restart_game() devuelve current_state a MAIN_MENU",
		"current_state == MAIN_MENU",
		"current_state tras restart_game(): %s" % GameEnums.GameStateType.keys()[GameManager.current_state])

	# 6b. GameState limpiado
	if GameManager.game_state != null:
		var gs_clean: bool = (
			GameManager.game_state.game_id == ""
			and GameManager.game_state.current_turn == 1
			and GameManager.game_state.active_faction_id == ""
			and GameManager.game_state.difficulty == "normal"
			and GameManager.game_state.territory_owners.is_empty()
			and GameManager.game_state.factions_runtime_data.is_empty()
		)
		_assert(gs_clean,
			"T6-B GameState completamente limpiado tras restart_game()",
			"Todos los campos de GameState en valores por defecto",
			"GameState no limpiado — id='%s' turn=%d diff='%s' owners=%d factions=%d"
				% [GameManager.game_state.game_id,
				   GameManager.game_state.current_turn,
				   GameManager.game_state.difficulty,
				   GameManager.game_state.territory_owners.size(),
				   GameManager.game_state.factions_runtime_data.size()])
	else:
		_record(TestResult.new("T6-B GameState limpiado", false, "game_state es null — no verificable"))

# ---------------------------------------------------------------------------
# TEST 7 — Rechazo de configuraciones inválidas
# ---------------------------------------------------------------------------

func _run_test_7_invalid_config_rejection() -> void:
	print("")
	print("--- TEST 7: Rechazo de configuraciones inválidas ---")

	if not is_instance_valid(GameManager):
		_record(TestResult.new("T7 Rechazo de configs inválidas", false, "GameManager no disponible — omitido"))
		return

	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# Objetos válidos de referencia
	var valid_settings: GameSettings = GameSettings.new("normal", "scenario_01", "faction_test")
	var valid_scenario: ScenarioData = ScenarioData.new("scenario_01", "La Conquista", "Desc.", ["faction_test"])
	var valid_faction: FactionData = FactionData.new("faction_test", "Facción Test", "Anglo-Saxon", "Desc.")

	# 7a. settings nulo
	var r_null_settings: bool = not GameManager.start_new_game(null, valid_scenario, valid_faction)
	_assert(r_null_settings,
		"T7-A start_new_game rechaza settings nulo",
		"Devolvió false con settings=null",
		"Debió devolver false con settings=null pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 7b. settings con scenario_id vacío
	var bad_settings_no_scenario: GameSettings = GameSettings.new("normal", "", "faction_test")
	var r_bad_settings: bool = not GameManager.start_new_game(bad_settings_no_scenario, valid_scenario, valid_faction)
	_assert(r_bad_settings,
		"T7-B start_new_game rechaza GameSettings con scenario_id vacío",
		"Devolvió false con selected_scenario_id=''",
		"Debió devolver false con settings inválido pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 7c. scenario_data nulo
	var r_null_scenario: bool = not GameManager.start_new_game(valid_settings, null, valid_faction)
	_assert(r_null_scenario,
		"T7-C start_new_game rechaza scenario_data nulo",
		"Devolvió false con scenario_data=null",
		"Debió devolver false con scenario_data=null pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 7d. scenario_data sin facciones
	var bad_scenario: ScenarioData = ScenarioData.new("scenario_bad", "Malo", "", [])
	var r_bad_scenario: bool = not GameManager.start_new_game(valid_settings, bad_scenario, valid_faction)
	_assert(r_bad_scenario,
		"T7-D start_new_game rechaza ScenarioData sin facciones",
		"Devolvió false con available_faction_ids=[]",
		"Debió devolver false con ScenarioData inválido pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 7e. faction_data nulo
	var r_null_faction: bool = not GameManager.start_new_game(valid_settings, valid_scenario, null)
	_assert(r_null_faction,
		"T7-E start_new_game rechaza faction_data nulo",
		"Devolvió false con player_faction_data=null",
		"Debió devolver false con faction_data=null pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 7f. faction_data con id vacío
	var bad_faction: FactionData = FactionData.new("", "Sin ID", "", "")
	var r_bad_faction: bool = not GameManager.start_new_game(valid_settings, valid_scenario, bad_faction)
	_assert(r_bad_faction,
		"T7-F start_new_game rechaza FactionData con id vacío",
		"Devolvió false con FactionData.id=''",
		"Debió devolver false con FactionData inválido pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

	# 7g. Transición inválida de estado (MAIN_MENU → PLAYING, no permitida)
	var r_bad_transition: bool = not GameManager.change_state(GameEnums.GameStateType.PLAYING)
	_assert(r_bad_transition,
		"T7-G change_state rechaza transición inválida MAIN_MENU→PLAYING",
		"Devolvió false para transición no permitida",
		"Debió devolver false para MAIN_MENU→PLAYING pero devolvió true")
	GameManager.current_state = GameEnums.GameStateType.MAIN_MENU

# ---------------------------------------------------------------------------
# Resumen final
# ---------------------------------------------------------------------------

func _print_summary() -> void:
	var total: int = _pass_count + _fail_count
	print("")
	print("=================================================================")
	print("  RESUMEN FINAL")
	print("  Total : %d pruebas" % total)
	print("  Pasó  : %d" % _pass_count)
	print("  Falló : %d" % _fail_count)
	print("=================================================================")
	if _fail_count == 0:
		print("  ✔ TODOS LOS TESTS PASARON — Módulo 1 verificado correctamente.")
	else:
		print("  ✘ HAY FALLOS — Revisar los tests marcados con [✘] arriba.")
	print("=================================================================")
	print("")

# ---------------------------------------------------------------------------
# Auto-ejecución cuando el nodo entra al árbol de escena
# ---------------------------------------------------------------------------

func _ready() -> void:
	run_all()
