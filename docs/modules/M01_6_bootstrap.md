# Módulo 1.6: Escena de Inicialización Técnica (Bootstrap)

## Resumen
La escena `Bootstrap.tscn` (`res://scenes/bootstrap/Bootstrap.tscn`) junto con su script `bootstrap.gd` actúa como el punto de entrada técnico y la raíz de inicialización para Aethelstone. No posee interfaz gráfica (UI) y se ejecuta antes de mostrar cualquier menú o pantalla de juego.

## Secuencia de Arranque del Proyecto

1. **Carga de Autoloads del Motor (Engine Start):**
   - El motor Godot arranca y carga de manera automática los Singletons globales definidos en `project.godot`:
     - `EventBus` (`res://core/events/event_bus.gd`)
     - `GameManager` (`res://core/managers/game_manager.gd`)

2. **Carga de la Escena Bootstrap (`_ready()`):**
   - Se instancia la escena raíz `Bootstrap` con su script asociado.
   - Durante la ejecución de `_ready()`, el script realiza una comprobación de seguridad obteniendo los nodos raíz principales:
     - `get_tree().root.get_node_or_null("EventBus")`
     - `get_tree().root.get_node_or_null("GameManager")`

3. **Verificación y Manejo de Errores:**
   - Si alguno de los Autoloads críticos no se encuentra en el árbol principal, el script reporta un error crítico (`push_error`) y detiene la inicialización.
   - Si la verificación es exitosa, se procede al siguiente paso.

4. **Establecimiento del Estado Inicial:**
   - Se invoca `GameManager.change_state(GameEnums.GameStateType.MAIN_MENU)` para situar la máquina de estados en el menú principal (`MAIN_MENU`), emitiendo el evento correspondiente a través del `EventBus`.

## Configuración en el Proyecto
- Para probar o ejecutar la secuencia de arranque, `Bootstrap.tscn` puede configurarse temporal o permanentemente como la escena principal del proyecto en `project.godot` (`application/run/main_scene`).
