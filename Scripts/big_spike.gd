extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.name != "Player":
		return

	if body.has_method("die"):
		body.die()
	elif body.has_method("take_damage"):
		body.take_damage(9999, global_position)
