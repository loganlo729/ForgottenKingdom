extends Area2D

@export var idle_interval := 20.0

@export_multiline var lines: Array[String] = [
	"Child of the lost kingdom... I have waited a long time for you.",
	"I know who you are, and I know what you are searching for.",
	"Your people are not gone. They are closer than you think.",
	"Jump down into the hole below.",
	"It will teleport you to their home, where you'll find more answers."
]
@export var auto_start: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var prompt: Label = $Prompt
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var text_label: Label = $DialogueBox/Panel/Text

var player_near := false
var talking := false
var finished := false
var index := 0

func _ready():
	prompt.visible = false
	dialogue_box.visible = false
	sprite.sprite_frames.set_animation_loop("idle", false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	idle_loop()
	prompt.text = "Press E to talk"

func idle_loop():
	while not finished:
		sprite.play("idle")
		await sprite.animation_finished
		await get_tree().create_timer(idle_interval).timeout
		
		
func _on_body_entered(body: Node2D):
	if body.name != "Player" or finished:
		return
	player_near = true
	if auto_start:
		start_dialogue()
	else:
		prompt.visible = true

func _on_body_exited(body: Node2D):
	if body.name != "Player":
		return
	player_near = false
	prompt.visible = false
	if talking:
		close_box()

func _unhandled_input(event):
	if not player_near or finished:
		return
	if event.is_action_pressed("Interact"):
		if talking:
			next_line()
		else:
			start_dialogue()

func start_dialogue():
	talking = true
	index = 0
	prompt.visible = false
	text_label.text = lines[index]
	dialogue_box.visible = true

func next_line():
	index += 1
	if index >= lines.size():
		close_box()
		disappear()
	else:
		text_label.text = lines[index]

func close_box():
	talking = false
	dialogue_box.visible = false

func disappear():
	finished = true
	set_deferred("monitoring", false)
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.tween_callback(queue_free)
