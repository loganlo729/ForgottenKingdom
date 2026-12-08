extends PointLight2D

@export var flicker_speed: float = 5.0
@export var flicker_strength: float = 0.20
@export var radius_variation: float = 0.08

@onready var base_energy: float = energy
@onready var base_scale: float = texture_scale

var time: float = 0.0

func _process(delta: float) -> void:
	if not enabled:
		return

	time += delta * flicker_speed

	var flicker = (
		sin(time) * 0.65 +
		sin(time * 2.3) * 0.35
	)

	energy = base_energy * (1.0 + flicker * flicker_strength)
	texture_scale = base_scale * (1.0 + flicker * radius_variation)
