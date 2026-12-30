## res://scenes/menus/main_menu_bg_animator.gd
## Controlador de animaciones del fondo del Menú Principal.
## Adjunto al nodo BgSceneLayer dentro de MainMenu.tscn.
##
## Implementa con Tweens las tres animaciones de fondo:
##   1. crystal_rotate  — rotación lenta y continua del cristal (18 s/vuelta)
##   2. crystal_float   — levitación sinusoidal del cristal (±22 px, 4 s ciclo)
##   3. runes_pulse     — pulso de opacidad y escala de las 4 runas con desfase
##
## Sin AnimationPlayer: los Tweens son más ligeros para GPU móvil cuando
## las animaciones son simples (una propiedad por nodo, loop infinito).
## No contiene lógica de negocio ni referencias a Autoloads.

extends Node2D

# ---------------------------------------------------------------------------
# Parámetros de animación — ajustables sin tocar la escena
# ---------------------------------------------------------------------------
const CRYSTAL_ROT_DURATION: float   = 18.0   ## s — una vuelta completa
const CRYSTAL_FLOAT_DURATION: float =  4.0   ## s — ciclo de levitación
const CRYSTAL_FLOAT_AMP: float      = 22.0   ## px — amplitud de levitación

const RUNE_PULSE_HALF: float        =  1.3   ## s — mitad del ciclo de pulso
const RUNE_BASE_SCALES: Array[float]= [0.85, 0.90, 0.95, 1.00]
const RUNE_SCALE_PEAK_DELTA: float  =  0.12  ## factor adicional en el pico
const RUNE_PHASE_OFFSETS: Array[float] = [0.0, 0.65, 1.30, 1.95]  ## desfases

# ---------------------------------------------------------------------------
# _ready — arranca todas las animaciones al entrar al árbol
# ---------------------------------------------------------------------------
func _ready() -> void:
	_start_crystal_rotation()
	_start_crystal_float()
	_start_runes_pulse()

# ---------------------------------------------------------------------------
# Animación 1: Rotación continua del cristal
# ---------------------------------------------------------------------------
func _start_crystal_rotation() -> void:
	var pivot: Node2D = get_node_or_null("CrystalLayer/CrystalPivot") as Node2D
	if pivot == null:
		push_error("BgSceneLayer: CrystalPivot no encontrado para rotación.")
		return

	var tween: Tween = create_tween()
	tween.set_loops()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	# De 0 a TAU (vuelta completa) en CRYSTAL_ROT_DURATION segundos
	tween.tween_property(pivot, "rotation", TAU, CRYSTAL_ROT_DURATION).from(0.0)

# ---------------------------------------------------------------------------
# Animación 2: Levitación sinusoidal del cristal (PING_PONG)
# ---------------------------------------------------------------------------
func _start_crystal_float() -> void:
	var pivot: Node2D = get_node_or_null("CrystalLayer/CrystalPivot") as Node2D
	if pivot == null:
		push_error("BgSceneLayer: CrystalPivot no encontrado para levitación.")
		return

	var tween: Tween = create_tween()
	tween.set_loops()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	# Sube durante CRYSTAL_FLOAT_DURATION/2 y baja el resto (PING_PONG implícito
	# con dos tweens encadenados)
	var half: float = CRYSTAL_FLOAT_DURATION * 0.5
	tween.tween_property(pivot, "position:y", -CRYSTAL_FLOAT_AMP, half).from(0.0)
	tween.tween_property(pivot, "position:y",  0.0,               half)

# ---------------------------------------------------------------------------
# Animación 3: Pulso de opacidad y escala de las 4 runas
# ---------------------------------------------------------------------------
func _start_runes_pulse() -> void:
	var rune_names: Array[String] = ["RuneNW", "RuneNE", "RuneSW", "RuneSE"]

	for i: int in range(rune_names.size()):
		var rune_path: String = "RunesLayer/" + rune_names[i]
		var rune: Sprite2D = get_node_or_null(rune_path) as Sprite2D
		if rune == null:
			push_error("BgSceneLayer: runa '%s' no encontrada." % rune_path)
			continue

		var base_s: float = RUNE_BASE_SCALES[i]
		var peak_s: float = base_s + RUNE_SCALE_PEAK_DELTA
		var phase: float  = RUNE_PHASE_OFFSETS[i]
		var half: float   = RUNE_PULSE_HALF

		# --- Tween de opacidad ---
		var tween_a: Tween = create_tween()
		tween_a.set_loops()
		tween_a.set_ease(Tween.EASE_IN_OUT)
		tween_a.set_trans(Tween.TRANS_SINE)
		if phase > 0.0:
			tween_a.tween_interval(phase)        # desfase inicial
		tween_a.tween_property(rune, "modulate:a", 1.0,  half).from(0.25)
		tween_a.tween_property(rune, "modulate:a", 0.25, half)

		# --- Tween de escala ---
		var tween_s: Tween = create_tween()
		tween_s.set_loops()
		tween_s.set_ease(Tween.EASE_IN_OUT)
		tween_s.set_trans(Tween.TRANS_SINE)
		if phase > 0.0:
			tween_s.tween_interval(phase)        # desfase inicial
		tween_s.tween_property(rune, "scale", Vector2(peak_s, peak_s), half).from(Vector2(base_s, base_s))
		tween_s.tween_property(rune, "scale", Vector2(base_s, base_s), half)
