extends CanvasLayer
class_name GameHUD
## HUD de la demo: barra de potencia durante la carga del lanzamiento,
## intentos restantes, marcador y pantalla de resumen final.

@onready var power_bar: ProgressBar = $Root/PowerBar
@onready var attempts_label: Label = $Root/AttemptsLabel
@onready var score_label: Label = $Root/ScoreLabel
@onready var summary_panel: Control = $Root/SummaryPanel
@onready var summary_label: Label = $Root/SummaryPanel/SummaryLabel

func _ready() -> void:
	power_bar.visible = false
	summary_panel.visible = false
	GameManager.attempt_started.connect(_on_attempt_started)
	GameManager.shot_resolved.connect(_on_shot_resolved)

	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.shot_charging_started.connect(_on_charge_started)
		player.shot_charge_updated.connect(_on_charge_updated)
		player.shot_released.connect(_on_charge_ended)

	_update_score_label()

func _on_attempt_started(attempts_left: int) -> void:
	attempts_label.text = "Intentos: %d" % attempts_left

func _on_shot_resolved(was_goal: bool, _shot_quality: float) -> void:
	_update_score_label()

func _update_score_label() -> void:
	score_label.text = "Goles: %d / %d" % [GameManager.goals_scored, GameManager.shots_taken]

func _on_charge_started() -> void:
	power_bar.visible = true
	power_bar.value = 0.0

func _on_charge_updated(power: float) -> void:
	power_bar.value = power * 100.0

func _on_charge_ended(_power: float) -> void:
	power_bar.visible = false

func show_summary(goals: int, shots: int) -> void:
	summary_panel.visible = true
	var accuracy := 0.0 if shots == 0 else (float(goals) / float(shots)) * 100.0
	summary_label.text = "Resultado final\n%d de %d lanzamientos\nPrecisión: %.0f%%" % [goals, shots, accuracy]
