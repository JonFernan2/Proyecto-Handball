extends CharacterBody3D
class_name GoalkeeperAI
## IA del portero. Reacciona con un retraso humano tras el lanzamiento,
## predice dónde cruzará el balón la línea de gol y se desplaza hacia ahí
## dentro de los límites de su envergadura. No es infalible a propósito:
## si el tiro es rápido y preciso, el portero llega tarde, como en la
## realidad.

enum GkState { IDLE, REACTING, DIVING, RECOVERING }

@export var ball_path: NodePath
@export var reaction_time: float = 0.28
@export var dive_speed: float = 9.0
@export var max_reach_x: float = 1.6
@export var max_reach_y: float = 1.8
@export var goal_line_z: float = 0.0
@export var home_position: Vector3 = Vector3.ZERO

var _state: GkState = GkState.IDLE
var _ball: Ball = null
var _reaction_timer: float = 0.0
var _target_position: Vector3

func _ready() -> void:
	if ball_path != NodePath():
		_ball = get_node(ball_path) as Ball
	_target_position = home_position
	global_position = home_position

func _physics_process(delta: float) -> void:
	match _state:
		GkState.IDLE:
			_watch_for_shot()
		GkState.REACTING:
			_reaction_timer -= delta
			if _reaction_timer <= 0.0:
				_begin_dive()
		GkState.DIVING:
			_move_toward(_target_position, delta)
			if global_position.distance_to(_target_position) < 0.05:
				_state = GkState.RECOVERING
		GkState.RECOVERING:
			_move_toward(home_position, delta * 0.5)

func _watch_for_shot() -> void:
	if _ball == null:
		return
	if _ball.state == Ball.State.THROWN:
		_state = GkState.REACTING
		_reaction_timer = reaction_time

func _begin_dive() -> void:
	var crossing: Dictionary = _ball.predict_plane_crossing(goal_line_z)
	if crossing.is_empty():
		_state = GkState.RECOVERING
		return

	var predicted: Vector3 = crossing["position"]
	var clamped_x: float = clamp(predicted.x, home_position.x - max_reach_x, home_position.x + max_reach_x)
	var clamped_y: float = clamp(predicted.y, home_position.y, home_position.y + max_reach_y)
	_target_position = Vector3(clamped_x, clamped_y, home_position.z)
	_state = GkState.DIVING

func _move_toward(target: Vector3, delta: float) -> void:
	var to_target: Vector3 = target - global_position
	var step: float = dive_speed * delta
	if to_target.length() <= step:
		global_position = target
	else:
		global_position += to_target.normalized() * step

func reset_to_home() -> void:
	_state = GkState.IDLE
	global_position = home_position
	_target_position = home_position
