extends CharacterBody3D
class_name PlayerController
## Controlador del jugador. Movimiento en tercera persona orientado por la
## cámara, y un lanzamiento con carga de potencia donde soltar demasiado
## tarde castiga la precisión ("brazo cansado"): el mismo dilema de un
## lanzador de balonmano real entre un tiro rápido y uno muy cargado que
## el portero ya leyó.

signal shot_charging_started
signal shot_charge_updated(power: float)
signal shot_released(power: float)

const WALK_SPEED := 4.5
const SPRINT_SPEED := 7.0
const JUMP_VELOCITY := 4.8
const ROTATION_SENSITIVITY := 0.0035
const PITCH_MIN_DEG := -10.0
const PITCH_MAX_DEG := 55.0

@export var shot_profile: ShotProfile
@export var ball_path: NodePath

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_mesh: Node3D = $BodyMesh
@onready var hold_point: Marker3D = $BodyMesh/HoldPoint

var _aim_yaw: float = 0.0
var _aim_pitch_deg: float = 10.0
var _is_charging: bool = false
var _charge_time: float = 0.0
var _ball: Ball = null
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if ball_path != NodePath():
		_ball = get_node(ball_path) as Ball
		if _ball:
			_ball.hold(hold_point)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_aim_yaw -= event.relative.x * ROTATION_SENSITIVITY
		_aim_pitch_deg = clamp(
			_aim_pitch_deg + event.relative.y * ROTATION_SENSITIVITY * 60.0,
			PITCH_MIN_DEG, PITCH_MAX_DEG
		)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	_apply_rotation()
	_apply_movement(delta)
	_apply_gravity_and_jump(delta)
	move_and_slide()
	_process_shot_charge(delta)

func _apply_rotation() -> void:
	camera_pivot.rotation.y = _aim_yaw
	spring_arm.rotation.x = deg_to_rad(-_aim_pitch_deg)
	body_mesh.rotation.y = _aim_yaw

func _apply_movement(delta: float) -> void:
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var basis_yaw := Basis(Vector3.UP, _aim_yaw)
	var direction := (basis_yaw * Vector3(input_dir.x, 0.0, input_dir.y))
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	var speed := SPRINT_SPEED if Input.is_action_pressed("move_forward") and input_dir.y < 0.0 else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

func _apply_gravity_and_jump(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

func _process_shot_charge(delta: float) -> void:
	if _ball == null:
		return

	if Input.is_action_just_pressed("charge_shot") and _ball.state == Ball.State.HELD:
		_is_charging = true
		_charge_time = 0.0
		shot_charging_started.emit()

	if _is_charging and Input.is_action_just_pressed("reset_shot"):
		_is_charging = false
		_charge_time = 0.0
		return

	if _is_charging:
		_charge_time += delta
		var power: float = clamp(_charge_time / shot_profile.charge_time_to_full, 0.0, 1.0)
		shot_charge_updated.emit(power)

		if Input.is_action_just_released("charge_shot"):
			_release_shot()

func _release_shot() -> void:
	_is_charging = false
	var power: float = clamp(_charge_time / shot_profile.charge_time_to_full, 0.0, 1.0)
	var speed: float = shot_profile.speed_for_power(power)
	var jitter_deg: float = shot_profile.jitter_degrees(_charge_time)

	var yaw: float = _aim_yaw + deg_to_rad(randf_range(-jitter_deg, jitter_deg))
	var pitch_rad: float = deg_to_rad(_aim_pitch_deg + randf_range(-jitter_deg, jitter_deg))
	var forward_flat: Vector3 = Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, -1.0)
	var direction := Vector3(
		forward_flat.x * cos(pitch_rad),
		sin(pitch_rad),
		forward_flat.z * cos(pitch_rad)
	).normalized()

	_ball.throw(direction, speed)
	shot_released.emit(power)
	_charge_time = 0.0
