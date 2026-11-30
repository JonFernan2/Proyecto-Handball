extends Node
## Autoload singleton. Mantiene el estado de la sesión de juego: intentos,
## goles y la señal central que conecta el portero, el HUD y el campo.

signal shot_resolved(was_goal: bool, shot_quality: float)
signal attempt_started(attempts_left: int)
signal session_reset

const TOTAL_ATTEMPTS := 10

var attempts_left: int = TOTAL_ATTEMPTS
var goals_scored: int = 0
var shots_taken: int = 0

func start_session() -> void:
	attempts_left = TOTAL_ATTEMPTS
	goals_scored = 0
	shots_taken = 0
	session_reset.emit()
	attempt_started.emit(attempts_left)

func register_shot_result(was_goal: bool, shot_quality: float) -> void:
	shots_taken += 1
	if was_goal:
		goals_scored += 1
	shot_resolved.emit(was_goal, shot_quality)

func consume_attempt() -> bool:
	if attempts_left <= 0:
		return false
	attempts_left -= 1
	attempt_started.emit(attempts_left)
	return true

func is_session_over() -> bool:
	return attempts_left <= 0

func get_accuracy() -> float:
	if shots_taken == 0:
		return 0.0
	return float(goals_scored) / float(shots_taken)
