# Módulo 1.1: Estructura y Enumeraciones

## Archivos Creados
1. `res://core/constants/game_enums.gd`: Contiene las enumeraciones maestras del proyecto.

## GameStateType
Define los estados válidos del flujo principal del juego:

| Estado | Descripción |
| :--- | :--- |
| `MAIN_MENU` | Pantalla de título y opciones iniciales. |
| `GAME_SETUP` | Configuración de nueva partida (selección de facción/escenario). |
| `LOADING` | Transición y carga de datos de la partida. |
| `PLAYING` | El bucle principal de estrategia en el mapa. |
| `PAUSED` | Juego detenido temporalmente. |
| `BATTLE` | Modo de batalla táctica activo. |
| `GAME_OVER` | Fin de la partida (victoria o derrota). |
