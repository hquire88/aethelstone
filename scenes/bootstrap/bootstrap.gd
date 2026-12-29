extends Node

## Escena de Inicialización Técnica (Bootstrap)
## Verifica la presencia de los Autoloads esenciales (EventBus, GameManager) y establece el estado inicial MAIN_MENU.

func _ready() -> void:
	var missing_autoloads: Array[String] = []
	
	var root_window: Window = get_tree().root
	var event_bus_node: Node = root_window.get_node_or_null("EventBus") if root_window else null
	var game_manager_node: Node = root_window.get_node_or_null("GameManager") if root_window else null
	
	if event_bus_node == null:
		push_error("Bootstrap ERROR: El Autoload 'EventBus' no está presente en el árbol principal.")
		missing_autoloads.append("EventBus")
	
	if game_manager_node == null:
		push_error("Bootstrap ERROR: El Autoload 'GameManager' no está presente en el árbol principal.")
		missing_autoloads.append("GameManager")
	
	if not missing_autoloads.is_empty():
		push_error("Bootstrap FATAL: Faltan autoloads críticos: %s. La inicialización se ha abortado." % str(missing_autoloads))
		return
	
	print("Bootstrap: Autoloads 'EventBus' y 'GameManager' verificados correctamente.")
	
	if game_manager_node and game_manager_node.has_method("change_state"):
		game_manager_node.change_state(GameEnums.GameStateType.MAIN_MENU)
		print("Bootstrap: Estado inicial establecido a MAIN_MENU.")
	else:
		push_error("Bootstrap ERROR: GameManager no es válido o no expone change_state.")
