# Módulo 1.3: EventBus Centralizado

## Responsabilidad
El `EventBus` (`res://core/events/event_bus.gd`) es un Singleton (Autoload) global encargado de canalizar la comunicación entre sistemas y la interfaz de usuario (UI) de manera totalmente desacoplada. Ningún emisor necesita conocer a los receptores.

## Señales Definidas y Parámetros

| Señal | Parámetros | Cuándo debe emitirse |
| :--- | :--- | :--- |
| `game_started` | Ninguno | Al inicializar con éxito una nueva partida desde el GameManager. |
| `game_ended` | Ninguno | Al cumplirse una condición de fin de partida (victoria o derrota). |
| `game_state_changed` | `new_state: GameEnums.GameStateType` | Cuando el juego transiciona entre estados principales (ej. MAIN_MENU -> PLAYING). |
| `turn_started` | `turn_number: int` | Al dar inicio a un nuevo turno o ciclo de juego. |
| `turn_ended` | `turn_number: int` | Al finalizar el turno actual de la facción activa. |
| `faction_changed` | `faction_id: String` | Cuando el control del turno pasa a una nueva facción. |
| `territory_owner_changed` | `territory_id: String`, `new_owner_id: String` | Cuando la soberanía o control de un territorio en el mapa cambia de dueño. |
| `battle_started` | `attacker_id: String`, `defender_id: String` | Al iniciarse un conflicto bélico o encuentro táctico entre facciones. |
| `battle_ended` | `winner_id: String` | Al resolverse una batalla y determinarse el vencedor. |

## Uso y Buenas Prácticas
- **Suscripción:** Los nodos de UI o sistemas se conectan en `_ready()` usando Callables: `EventBus.turn_started.connect(_on_turn_started)`.
- **Emisión:** Los sistemas de lógica emiten eventos llamando directamente a `EventBus.turn_started.emit(current_turn)`.
- **Desacoplamiento:** Se prohíbe que el EventBus contenga lógica de negocio o guarde estado de juego mutable.
