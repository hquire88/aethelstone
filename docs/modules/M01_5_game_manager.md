# Módulo 1.5: GameManager (Controlador de Flujo y Estados)

## Resumen
El `GameManager` (`res://core/managers/game_manager.gd`) es un Singleton (Autoload) global encargado de coordinar el flujo global de Aethelstone, administrar la máquina de estados del juego (`GameStateType`) y gestionar la inicialización, reinicio y finalización de partidas.

## Restricciones Arquitectónicas
- **Estrictamente prohibido:** Añadir lógica de negocio relacionada con economía, combate, ejércitos, IA táctica o diplomacia. El GameManager actúa exclusivamente como un coordinador de flujo y estados.

## Diagrama de Transiciones de Estado (GameStateType)

```
       +---------------------------------------------+
       |                                             |
       v                                             |
  [MAIN_MENU] <------------------------+             |
       |                               |             |
       | (Configurar / Iniciar)        | (Reiniciar) |
       v                               |             |
  [GAME_SETUP]                         |             |
       |                               |             |
       v                               |             |
   [LOADING]                           |             |
       |                               |             |
       v                               |             |
   [PLAYING] --(Pausar)--> [PAUSED] ---+             |
       |                     |                       |
       | (Entrar en Combate) |                       |
       v                     v                       |
   [BATTLE] -------------> [GAME_OVER] --------------+
```

### Reglas de Transición Permitidas:
- `MAIN_MENU` ⇄ `GAME_SETUP` | `LOADING`
- `GAME_SETUP` ⇄ `LOADING`
- `LOADING` → `PLAYING`
- `PLAYING` ⇄ `PAUSED` | `BATTLE` | `GAME_OVER` | `MAIN_MENU`
- `PAUSED` → `PLAYING` | `MAIN_MENU`
- `BATTLE` → `PLAYING` | `GAME_OVER`
- `GAME_OVER` → `MAIN_MENU` | `GAME_SETUP`

## API Pública de GameManager

### 1. Variables y Propiedades
- `game_state: GameState`: Instancia activa del estado dinámico de la partida.
- `current_state: GameEnums.GameStateType`: Estado actual en la máquina de estados.

### 2. Métodos
- `change_state(new_state: GameEnums.GameStateType) -> bool`:
  Valida y ejecuta la transición a un nuevo estado, notificando a través del `EventBus` (`game_state_changed`).
- `start_new_game(settings: GameSettings, scenario_data: ScenarioData, player_faction_data: FactionData) -> bool`:
  Valida estrictamente los datos de configuración de la partida (`GameSettings`, `ScenarioData`, `FactionData`). Si alguno es inválido, rechaza la operación notificando un error (`push_error`). Si es válido, inicializa el `GameState`, transiciona a `LOADING` y luego a `PLAYING`, emitiendo `game_started`.
- `restart_game() -> void`:
  Limpia el estado de la partida (`game_state.reset()`) y regresa al menú principal (`MAIN_MENU`).
- `end_game() -> void`:
  Finaliza la partida activa transicionando a `GAME_OVER` y emitiendo `game_ended`.
