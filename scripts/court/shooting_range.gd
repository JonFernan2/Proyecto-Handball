extends Node3D
## Orquesta la demo de lanzamientos: conecta jugador, balón, portero y
## portería, decide si un intento fue gol y prepara el siguiente.

const RESOLVE_TIMEOUT := 2.2
const RESET_DELAY := 1.2

@onready var player: PlayerController = $Player
@onready var ball: Ball = $Ball
@onready var goalkeeper: GoalkeeperAI = $Goalkeeper
@onready var goal_sensor: GoalSensor = $Goal/GoalSensor
@onready var resolve_timer: Timer = $ResolveTimer
@onready var hud: GameHUD = $HUD

var _awaiting_result: bool = false
var _last_power: float = 0.0

func _ready() -> void:
	GameManager.start_session()
	player.shot_released.connect(_on_shot_released)
	goal_sensor.ball_entered_goal.connect(_on_ball_entered_goal)
	resolve_timer.timeout.connect(_on_resolve_timeout)
	resolve_timer.wait_time = RESOLVE_TIMEOUT
	resolve_timer.one_shot = true

func _on_shot_released(power: float) -> void:
	if not GameManager.consume_attempt():
		return
	_awaiting_result = true
	_last_power = power
	resolve_timer.start()

func _on_ball_entered_goal() -> void:
	if not _awaiting_result:
		return
	_awaiting_result = false
	resolve_timer.stop()
	_resolve_shot(true)

func _on_resolve_timeout() -> void:
	if not _awaiting_result:
		return
	_awaiting_result = false
	_resolve_shot(false)

func _resolve_shot(was_goal: bool) -> void:
	GameManager.register_shot_result(was_goal, _last_power)
	await get_tree().create_timer(RESET_DELAY).timeout
	_reset_attempt()

func _reset_attempt() -> void:
	ball.hold(player.hold_point)
	goalkeeper.reset_to_home()
	if GameManager.is_session_over():
		hud.show_summary(GameManager.goals_scored, GameManager.shots_taken)
