extends RigidBody3D
class_name Ball
## Balón de balonmano. Puede estar en manos del jugador (HELD) o en vuelo
## libre tras el lanzamiento (THROWN). Expone la predicción de trayectoria
## que usa la IA del portero para decidir hacia dónde volar.

enum State { HELD, THROWN }

var state: State = State.HELD
var hold_target: Node3D = null

func _physics_process(delta: float) -> void:
	if state == State.HELD and is_instance_valid(hold_target):
		global_position = hold_target.global_position
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO

func hold(target: Node3D) -> void:
	state = State.HELD
	hold_target = target
	freeze = true

func throw(direction: Vector3, speed: float) -> void:
	state = State.THROWN
	freeze = false
	hold_target = null
	linear_velocity = direction.normalized() * speed
	angular_velocity = Vector3(randf_range(-10.0, 10.0), 0.0, randf_range(-10.0, 10.0))

## Resuelve el instante y la posición en que el balón cruzará el plano
## z = goal_z, asumiendo caída libre bajo la gravedad del mundo físico.
## Devuelve un Dictionary vacío si el balón nunca llega a ese plano.
func predict_plane_crossing(goal_z: float) -> Dictionary:
	var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
	var v0: Vector3 = linear_velocity
	var p0: Vector3 = global_position

	if is_zero_approx(v0.z):
		return {}

	var t: float = (goal_z - p0.z) / v0.z
	if t <= 0.0:
		return {}

	var x: float = p0.x + v0.x * t
	var y: float = p0.y + v0.y * t - 0.5 * gravity * t * t
	return {"position": Vector3(x, y, goal_z), "time": t}
