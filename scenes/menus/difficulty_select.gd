# res://scenes/menus/difficulty_select.gd
class_name DifficultySelectScreen
extends Control

## Pantalla de selección de dificultad.
## Muestra tres tarjetas (Aprendiz, Noble, Conquistador) y un panel de detalle.
## Al confirmar, delega en GameManager y emite EventBus.difficulty_selected.
## Sin lógica de IA, economía ni combate.

# ---------------------------------------------------------------------------
# Constantes de ruta (archivos .tres de dificultad)
# ---------------------------------------------------------------------------
const PATH_APPRENTICE: String = "res://data/difficulties/difficulty_apprentice.tres"
const PATH_NOBLE: String      = "res://data/difficulties/difficulty_noble.tres"
const PATH_CONQUEROR: String  = "res://data/difficulties/difficulty_conqueror.tres"

# ---------------------------------------------------------------------------
# Referencias a nodos (asignadas en _ready)
# ---------------------------------------------------------------------------
@onready var _card_apprentice: Button = $SafeArea/MainLayout/CardsRow/CardApprentice
@onready var _card_noble: Button      = $SafeArea/MainLayout/CardsRow/CardNoble
@onready var _card_conqueror: Button  = $SafeArea/MainLayout/CardsRow/CardConqueror

@onready var _detail_name: Label        = $SafeArea/MainLayout/DetailPanel/DetailVBox/DetailName
@onready var _detail_desc: Label        = $SafeArea/MainLayout/DetailPanel/DetailVBox/DetailDescription
@onready var _detail_pros: Label        = $SafeArea/MainLayout/DetailPanel/DetailVBox/DetailPros
@onready var _detail_cons: Label        = $SafeArea/MainLayout/DetailPanel/DetailVBox/DetailCons
@onready var _btn_confirm: Button       = $SafeArea/MainLayout/DetailPanel/DetailVBox/BtnConfirm
@onready var _btn_back: Button          = $SafeArea/MainLayout/BtnBack

# ---------------------------------------------------------------------------
# Estado interno
# ---------------------------------------------------------------------------
var _profiles: Array[DifficultyProfile] = []
var _selected_index: int = 1  # NOBLE por defecto

# ---------------------------------------------------------------------------
# Ciclo de vida
# ---------------------------------------------------------------------------
func _ready() -> void:
	_load_profiles()
	_connect_signals()
	_select_card(_selected_index)

func _load_profiles() -> void:
	var apprentice: DifficultyProfile = load(PATH_APPRENTICE) as DifficultyProfile
	var noble: DifficultyProfile      = load(PATH_NOBLE)      as DifficultyProfile
	var conqueror: DifficultyProfile  = load(PATH_CONQUEROR)  as DifficultyProfile

	if apprentice == null or noble == null or conqueror == null:
		push_error("DifficultySelectScreen: No se pudieron cargar uno o más DifficultyProfile desde data/difficulties/.")
		return

	_profiles = [apprentice, noble, conqueror]

func _connect_signals() -> void:
	_card_apprentice.pressed.connect(_on_card_pressed.bind(0))
	_card_noble.pressed.connect(_on_card_pressed.bind(1))
	_card_conqueror.pressed.connect(_on_card_pressed.bind(2))
	_btn_confirm.pressed.connect(_on_confirm_pressed)
	_btn_back.pressed.connect(_on_back_pressed)

# ---------------------------------------------------------------------------
# Lógica de selección
# ---------------------------------------------------------------------------
func _on_card_pressed(index: int) -> void:
	_select_card(index)

func _select_card(index: int) -> void:
	_selected_index = index
	_update_card_visuals()
	_update_detail_panel()

func _update_card_visuals() -> void:
	var cards: Array[Button] = [_card_apprentice, _card_noble, _card_conqueror]
	for i: int in range(cards.size()):
		cards[i].modulate = Color(1.0, 1.0, 1.0, 1.0) if i == _selected_index else Color(0.6, 0.6, 0.6, 1.0)

func _update_detail_panel() -> void:
	if _profiles.is_empty() or _selected_index >= _profiles.size():
		return
	var profile: DifficultyProfile = _profiles[_selected_index]
	_detail_name.text = profile.display_name
	_detail_desc.text = profile.description
	_detail_pros.text = "✦ " + "\n✦ ".join(profile.pros) if not profile.pros.is_empty() else ""
	_detail_cons.text = "✦ " + "\n✦ ".join(profile.cons) if not profile.cons.is_empty() else ""

# ---------------------------------------------------------------------------
# Acciones
# ---------------------------------------------------------------------------
func _on_confirm_pressed() -> void:
	if _profiles.is_empty() or _selected_index >= _profiles.size():
		push_error("DifficultySelectScreen: No hay perfil válido para confirmar.")
		return
	var profile: DifficultyProfile = _profiles[_selected_index]
	GameManager.select_difficulty(profile)
	# Transición al siguiente paso de configuración de partida
	GameManager.change_state(GameEnums.GameStateType.GAME_SETUP)

func _on_back_pressed() -> void:
	GameManager.change_state(GameEnums.GameStateType.MAIN_MENU)
