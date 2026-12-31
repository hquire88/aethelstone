# res://core/events/event_bus.gd
extends Node

## Autoload Global (EventBus)
## Centraliza la comunicación entre sistemas mediante señales desacopladas.

# --- Eventos de Juego ---
signal game_started
signal game_ended
signal game_state_changed(new_state: GameEnums.GameStateType)

# --- Eventos de Configuración de Partida ---
## Emitida cuando el jugador confirma un nivel de dificultad en la pantalla de selección.
signal difficulty_selected(difficulty_id: GameEnums.DifficultyLevel)

## Emitida cuando el jugador confirma un escenario histórico.
signal scenario_selected(scenario_id: String)

# --- Eventos de Turno ---
signal turn_started(turn_number: int)
signal turn_ended(turn_number: int)
signal faction_changed(faction_id: String)

# --- Eventos de Mundo ---
signal territory_owner_changed(territory_id: String, new_owner_id: String)

# --- Eventos de Batalla ---
signal battle_started(attacker_id: String, defender_id: String)
signal battle_ended(winner_id: String)
