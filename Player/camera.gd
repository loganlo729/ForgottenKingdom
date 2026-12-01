
extends Camera2D

@export var walk_bob_amount: float = 4
@export var walk_bob_speed: float = 3.0

@export var run_bob_amount: float = 5
@export var run_bob_speed: float = 6.0

@export var smoothing: float = 8.0

@onready var player: CharacterBody2D = get_parent()
@onready var base_offset: Vector2 = offset

var bob_time: float = 0.0


func _process(delta: float) -> void:
	var target_offset = base_offset

	var speed = abs(player.velocity.x)

	if player.is_on_floor() and speed > 10.0:
		var running = speed >= 200.0

		var amount = run_bob_amount if running else walk_bob_amount
		var frequency = run_bob_speed if running else walk_bob_speed

		bob_time += delta * frequency

		target_offset.y += sin(bob_time) * amount

	else:
		bob_time = 0.0

	offset = offset.lerp(
		target_offset,
		1.0 - exp(-smoothing * delta)
	)
