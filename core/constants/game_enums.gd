# res://core/constants/game_enums.gd
class_name GameEnums
extends Object

## Define los estados globales de la máquina de estados del juego.
enum GameStateType {
	MAIN_MENU,
	GAME_SETUP,
	LOADING,
	PLAYING,
	PAUSED,
	BATTLE,
	GAME_OVER
}

## Define los niveles de dificultad disponibles en el juego.
## APPRENTICE = modo fácil (Aprendiz), NOBLE = equilibrio base, CONQUEROR = modo difícil.
enum DifficultyLevel {
	APPRENTICE = 0,
	NOBLE      = 1,
	CONQUEROR  = 2
}
