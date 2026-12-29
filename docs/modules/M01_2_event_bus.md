# Módulo 1.2: EventBus Centralizado

## Responsabilidad
El `EventBus` es un Singleton (Autoload) encargado de canalizar la comunicación entre módulos. Su objetivo es evitar el "acoplamiento fuerte" (que una clase necesite conocer a otra para enviarle datos).

## Señales Definidas

### Ciclo de Vida
- `game_started`: Emitida al inicializar una partida nueva.
- `game_ended`: Emitida al finalizar la partida.
- `game_state_changed(new_state)`: Notifica transiciones en la máquina de estados.

### Gestión de Turnos
- `turn_started(turn_number)`: Inicio de un nuevo ciclo de juego.
- `turn_ended(turn_number)`: Cierre del ciclo actual.
- `faction_changed(faction_id)`: Cambio de la facción activa que tiene el control.

### Gameplay
- `territory_owner_changed(territory_id, new_owner_id)`: Actualización de soberanía territorial.
- `battle_started(attacker_id, defender_id)`: Transición al modo batalla.
- `battle_ended(winner_id)`: Retorno al modo mapa tras combate.
