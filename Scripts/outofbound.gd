extends Area2D

@export var damage: int = 1
@export var respawn_point: Marker2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.name != "Player":
		return

	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)

	if respawn_point:
		body.global_position = respawn_point.global_position

	if body is CharacterBody2D:
		body.velocity = Vector2.ZERO
