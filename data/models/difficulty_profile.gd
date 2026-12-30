# res://data/models/difficulty_profile.gd
class_name DifficultyProfile
extends Resource

## Recurso estático que describe los parámetros de un nivel de dificultad.
## Configura una única IA y el motor del juego desde un único punto de consulta.
## No se modifica en tiempo de ejecución.

# --- Identificación ---
@export var id: GameEnums.DifficultyLevel = GameEnums.DifficultyLevel.NOBLE
@export var display_name: String = ""
@export_multiline var description: String = ""

# --- Texto descriptivo para la UI ---
@export var pros: Array[String] = []
@export var cons: Array[String] = []

# --- Parámetros de IA y motor ---
## Multiplicador de agresividad de la IA enemiga. 1.0 = base, >1.0 = más agresiva.
@export var enemy_aggression: float = 1.0
## Multiplicador de frecuencia de ataques de la IA. 1.0 = base.
@export var attack_frequency: float = 1.0
## Umbral diplomático: valor mínimo de relación para que la IA acepte pactos. 1.0 = base.
@export var diplomacy_threshold: float = 1.0
## Bonificación/penalización económica aplicada a la IA. 1.0 = sin modificador.
@export var economic_bonus: float = 1.0
## Modificador de criterios de reclutamiento de la IA. 1.0 = base.
@export var recruitment_criteria: float = 1.0
