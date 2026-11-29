extends Control

@onready var text: Label = $Text
@onready var buttons: Control = $Buttons

var slides: Array = [
	"The people climbed out of the dark, and no demon waited for them.",
	"They walked up to the surface, free at last.",
	"CREDITS\n\nTeam Ocean-Gaters\n\nAlex Ekas\nDal Basnet\nRaymond Brown\nLogan Lott",
	"FORGOTTEN KINGDOM\n\nby Ocean-Gaters"
]

func _ready() -> void:
	buttons.visible = false
	text.modulate.a = 0.0
	$Buttons/PlayAgain.pressed.connect(_on_play_again)
	$Buttons/Quit.pressed.connect(func(): get_tree().quit())
	_play()

func _play() -> void:
	for line in slides:
		text.text = line
		var t := create_tween()
		t.tween_property(text, "modulate:a", 1.0, 1.0)
		t.tween_interval(3.5)
		t.tween_property(text, "modulate:a", 0.0, 1.0)
		await t.finished
	# Show the final title again with the buttons
	text.text = slides[-1]
	text.modulate.a = 1.0
	buttons.visible = true

func _on_play_again() -> void:
	GameState.has_key = false
	get_tree().change_scene_to_file("res://Areas/game.tscn")
