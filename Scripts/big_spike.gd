extends Area2D

@export var respawn_marker: Marker2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.name != "Player":
		return
	if respawn_marker == null:
		push_warning("Spike has no respawn marker assigned!")
		return

	body.set_deferred("global_position", respawn_marker.global_position)
	if "velocity" in body:
		body.velocity = Vector2.ZERO
