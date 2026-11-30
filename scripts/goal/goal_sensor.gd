extends Area3D
class_name GoalSensor
## Vive dentro de la portería. Detecta cuándo el balón cruza la línea de gol
## y avisa al controlador del campo, sin acoplarse a su lógica de puntaje.

signal ball_entered_goal

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D and body.is_in_group("ball"):
		ball_entered_goal.emit()
