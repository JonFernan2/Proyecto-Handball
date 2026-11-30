extends CharacterBody3D
class_name DefenderAI
## Defensor que se interpone entre el atacante y la portería. No persigue
## al jugador directamente: se desplaza para tapar el ángulo de tiro,
## como haría un defensor real en la línea de 6 metros. Al jugador le
## conviene moverse lateralmente para abrir un hueco antes de lanzar.

@export var player_path: NodePath
@export var defense_line_z: float = -3.0
@export var goal_center_x: float = 0.0
@export var goal_center_z: float = -9.0
@export var max_lateral_reach: float = 2.3
@export var move_speed: float = 3.2
## Tiempo que tarda el defensor en "leer" un cambio de dirección del
## atacante. Durante ese tiempo sigue yendo hacia donde estaba apuntando
## antes del movimiento, lo que deja una ventana real si el jugador
## cambia de ritmo o finta en vez de moverse siempre parejo.
@export var reaction_lag: float = 0.35

@onready var player: Node3D = get_node(player_path) as Node3D
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var _perceived_target_x: float = 0.0

func _ready() -> void:
	global_position.z = defense_line_z
	_perceived_target_x = global_position.x

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0
	velocity.z = 0.0

	if is_instance_valid(player):
		var true_target_x: float = _shooting_lane_x_at_defense_line()
		var lag_weight: float = clamp(delta / reaction_lag, 0.0, 1.0)
		_perceived_target_x = lerp(_perceived_target_x, true_target_x, lag_weight)

		var to_target: float = _perceived_target_x - global_position.x
		var step: float = move_speed * delta
		if absf(to_target) <= step:
			velocity.x = to_target / delta if delta > 0.0 else 0.0
		else:
			velocity.x = signf(to_target) * move_speed

	move_and_slide()

	# El jugador puede empujarlo al chocar contra su colisión. No debe
	# desplazarse de la línea de 6 metros por ningún motivo que no sea
	# el cálculo de arriba, así que se fija sin excepción cada cuadro.
	global_position.z = defense_line_z
	if global_position.y < 0.0:
		global_position.y = 0.0
		velocity.y = 0.0

## Dónde cruza la línea jugador-centro de portería el plano de defensa,
## acotado al ancho que el defensor puede cubrir realmente.
func _shooting_lane_x_at_defense_line() -> float:
	var p: Vector3 = player.global_position
	var depth_player_to_line: float = p.z - defense_line_z
	var depth_player_to_goal: float = p.z - goal_center_z

	if is_zero_approx(depth_player_to_goal):
		return clamp(goal_center_x, -max_lateral_reach, max_lateral_reach)

	var ratio: float = depth_player_to_line / depth_player_to_goal
	var lane_x: float = p.x + (goal_center_x - p.x) * ratio
	return clamp(lane_x, -max_lateral_reach, max_lateral_reach)
