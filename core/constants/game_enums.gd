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
