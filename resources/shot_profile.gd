extends Resource
class_name ShotProfile
## Parámetros de lanzamiento, editables sin tocar código. Permite ajustar
## la sensación del tiro (potencia, loft, penalización por sobrecarga)
## desde el inspector de Godot.

@export var charge_time_to_full: float = 1.0
@export var min_speed: float = 8.0
@export var max_speed: float = 22.0
@export var loft_min_deg: float = -5.0
@export var loft_max_deg: float = 40.0
@export var sweet_spot_start: float = 0.85
@export var overcharge_jitter_per_second: float = 0.35
@export var base_jitter_deg: float = 1.5

func speed_for_power(power: float) -> float:
	return lerp(min_speed, max_speed, clamp(power, 0.0, 1.0))

func jitter_degrees(held_time: float) -> float:
	var overcharge: float = max(0.0, held_time - charge_time_to_full)
	return base_jitter_deg + overcharge * overcharge_jitter_per_second
