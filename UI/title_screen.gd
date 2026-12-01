extends Control

@export_file("*.tscn") var starting_level: String = "res://Areas/game.tscn"
@export var fade_duration: float = 2.0

@onready var fade: ColorRect = $Fade
@onready var music: AudioStreamPlayer = $AudioStreamPlayer
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var quit_button: Button = $VBoxContainer/QuitButton

var starting: bool = false

@export var focus_style: StyleBoxFlat

var _nav_active := false

func _unhandled_input(event: InputEvent) -> void:
	if _is_nav_event(event):
		if not _nav_active:
			_nav_active = true
			_set_focus_style_all(focus_style)
		if get_viewport().gui_get_focus_owner() == null and start_button:
			start_button.grab_focus()
	elif event is InputEventMouseButton and event.pressed:
		_nav_active = false
		_set_focus_style_all(StyleBoxEmpty.new())

func _is_nav_event(event: InputEvent) -> bool:
	return (
		event.is_action_pressed("ui_up")
		or event.is_action_pressed("ui_down")
		or event.is_action_pressed("ui_left")
		or event.is_action_pressed("ui_right")
		or event.is_action_pressed("ui_focus_next")
		or event.is_action_pressed("ui_focus_prev")
	)

func _set_focus_style_all(style: StyleBox) -> void:
	for node in _get_all_controls(self):
		if node is BaseButton:
			node.add_theme_stylebox_override("focus", style)

func _get_all_controls(root: Node) -> Array[Control]:
	var result: Array[Control] = []
	for child in root.get_children():
		if child is Control:
			result.append(child)
		result.append_array(_get_all_controls(child))
	return result

func setup_background() -> void:
	var background: AnimatedSprite2D = $Background
	var screen_size = get_viewport_rect().size
	var frames = background.sprite_frames
	var anim = background.animation

	if frames == null:
		push_warning("Background has no SpriteFrames!")
		return

	if not frames.has_animation(anim):
		push_warning("Background animation not found!")
		return

	if frames.get_frame_count(anim) == 0:
		push_warning("Background animation has no frames!")
		return

	var texture = frames.get_frame_texture(anim, 0)

	if texture == null:
		push_warning("Background texture is missing!")
		return

	var texture_size = texture.get_size()

	var scale_factor = max(
		screen_size.x / texture_size.x,
		screen_size.y / texture_size.y
	)

	background.scale = Vector2.ONE * scale_factor
	background.centered = true
	background.position = screen_size / 2.0

	background.play(anim)

func _ready() -> void:
	_set_focus_style_all(StyleBoxEmpty.new())
	
	setup_background()
	get_viewport().size_changed.connect(setup_background)
	
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	# Start completely black.
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_STOP

	start_button.disabled = true
	quit_button.disabled = true

	# Start music at regular volume.
	music.volume_db = -10.0
	music.play()

	# Fade in screen and music simultaneously.
	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		fade, "color:a", 0.0, fade_duration
	)

	tween.tween_property(
		music, "volume_db", -10.0, fade_duration
	)

	await tween.finished

	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	start_button.disabled = false
	quit_button.disabled = false

	start_button.grab_focus()


func _on_start_pressed() -> void:
	if starting or starting_level.is_empty():
		return

	starting = true

	start_button.disabled = true
	quit_button.disabled = true

	# Fade out music.
	var tween = create_tween()

	tween.tween_property(
		music, "volume_db", -60.0, 0.4
	)

	# Use your existing global scene transition.
	SceneTransition.change_scene(starting_level)


func _on_quit_pressed() -> void:
	get_tree().quit()
