extends Node2D
class_name UILayer

@onready var key1 = $CanvasLayer/Key1
@onready var key2 = $CanvasLayer/Key2


func _process(_delta: float) -> void:
	key1.visible = GameState.has_key
	key2.visible = GameState.has_boss_key

func add_key(keyNum: int) -> void:
	match keyNum:
		0:
			GameState.has_key = true
		1:
			GameState.has_boss_key = true


func remove_key(keyNum: int) -> void:
	match keyNum:
		0:
			GameState.has_key = false
		1:
			GameState.has_boss_key = false
