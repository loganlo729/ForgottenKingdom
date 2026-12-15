extends CharacterBody2D

enum State {
	ATTACK,
	BLOCK,
	DEATH,
	IDLE,
	WALK
}

const WALK_SPEED = 50.0
const ATTACK_SPEED = 20.0

const SIGHT_DISTANCE = 200.0
const LEDGE_CHECK_AHEAD = 24.0
const LEDGE_CHECK_DEPTH = 45.0
const ATTACK_DAMAGE = 1
const ATTACK_HIT_FRAME = 6      # frame of "attack" where the hit lands
const ATTACK_COOLDOWN = 1.0
const BLOCK_CHANCE = 0.3
const IDLE_TIME = 1.5
const WANDER_TIME = 3.0
const SPRITE_FACES_RIGHT = true # set to false if the golem walks backwards

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sight: RayCast2D = $Sight
@onready var ground: RayCast2D = $Ground
@onready var DetectionArea: Area2D = $DetectionArea
@onready var body_collision: CollisionShape2D = $CollisionShape2D

var current_state: State = State.IDLE
var facing_direction: int = -1
var wander_direction: int = -1

var health: int = 15
var is_dead: bool = false

var state_timer: float = IDLE_TIME
var cooldown_timer: float = 0.0
var has_hit: bool = false


func _ready() -> void:
	# These must not loop, or animation_finished never fires
	for anim in ["attack", "block", "death"]:
		sprite.sprite_frames.set_animation_loop(anim, false)
	sprite.animation_finished.connect(_on_animation_finished)
	set_facing(facing_direction)
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	state_timer -= delta
	cooldown_timer -= delta

	match current_state:
		State.IDLE:
			idle_state()
		State.WALK:
			walk_state()
		State.ATTACK:
			attack_state()
		State.BLOCK, State.DEATH:
			velocity.x = 0.0

	move_and_slide()


func idle_state() -> void:
	velocity.x = 0.0

	if try_attack():
		return

	var target := seen_player()
	if target:
		face_toward(target)
		if can_move_forward():
			change_state(State.WALK)
	elif state_timer <= 0.0:
		set_facing(wander_direction)
		change_state(State.WALK)


func walk_state() -> void:
	if try_attack():
		return

	var chasing := seen_player() != null

	if not can_move_forward():
		velocity.x = 0.0
		wander_direction = -facing_direction
		if not chasing:
			set_facing(wander_direction)
		change_state(State.IDLE)
		return

	velocity.x = facing_direction * WALK_SPEED

	if not chasing and state_timer <= 0.0:
		wander_direction = -facing_direction
		change_state(State.IDLE)


func attack_state() -> void:
	velocity.x = facing_direction * ATTACK_SPEED if can_move_forward() else 0.0

	if not has_hit and sprite.frame >= ATTACK_HIT_FRAME:
		has_hit = true
		var target := player_in_range()
		if target:
			target.take_damage(ATTACK_DAMAGE, global_position, self)


func try_attack() -> bool:
	var target := player_in_range()
	if target == null or cooldown_timer > 0.0:
		return false
	face_toward(target)
	change_state(State.ATTACK)
	return true


func take_damage(amount: int, _knockback_direction: Vector2 = Vector2.ZERO) -> void:
	if is_dead or current_state == State.BLOCK:
		return

	# Chance to block, but not in the middle of an attack
	if current_state != State.ATTACK and randf() < BLOCK_CHANCE:
		change_state(State.BLOCK)
		return

	health -= amount
	if health <= 0:
		die()
	else:
		# Flash red so the hit is visible
		sprite.modulate = Color(1, 0.4, 0.4)
		create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.2)


func die() -> void:
	is_dead = true
	collision_layer = 0 # player can walk through, golem still rests on the floor
	DetectionArea.set_deferred("monitoring", false)
	change_state(State.DEATH)


func change_state(new_state: State) -> void:
	if current_state == new_state:
		return
	current_state = new_state

	match new_state:
		State.IDLE:
			state_timer = IDLE_TIME
			sprite.play("idle")
		State.WALK:
			state_timer = WANDER_TIME
			sprite.play("walk")
		State.ATTACK:
			has_hit = false
			sprite.play("attack")
		State.BLOCK:
			sprite.play("block")
		State.DEATH:
			sprite.play("death")


func _on_animation_finished() -> void:
	match current_state:
		State.ATTACK:
			cooldown_timer = ATTACK_COOLDOWN
			change_state(State.IDLE)
		State.BLOCK:
			change_state(State.IDLE)
		State.DEATH:
			queue_free()


func set_facing(direction: int) -> void:
	facing_direction = direction
	sprite.flip_h = (direction < 0) == SPRITE_FACES_RIGHT

	sight.target_position = Vector2(SIGHT_DISTANCE * direction, 0)
	ground.position = Vector2(LEDGE_CHECK_AHEAD * direction, 0)
	ground.target_position = Vector2(0, LEDGE_CHECK_DEPTH)
	sight.force_raycast_update()
	ground.force_raycast_update()


func face_toward(target: Node2D) -> void:
	var direction := 1 if target.global_position.x > global_position.x else -1
	if direction != facing_direction:
		set_facing(direction)


func can_move_forward() -> bool:
	var hitting_wall := is_on_wall() and get_wall_normal().x * facing_direction < 0
	return ground.is_colliding() and not hitting_wall


func seen_player() -> Player:
	return sight.get_collider() as Player


func player_in_range() -> Player:
	for body in DetectionArea.get_overlapping_bodies():
		if body is Player:
			return body
	return null
