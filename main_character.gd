extends CharacterBody2D

const WALK_SPEED = 150.0
const RUN_SPEED = 300.0
const JUMP_VELOCITY = -500.0
const FALL_LIMIT = 1000.0

@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var lives_panel: Panel = $"../CanvasLayer/Panel"      # hearts panel
@onready var game_label: Label = $"../CanvasLayer2/Label"      # start/game over label

var lives := 3
var game_started := false
var game_over := false

func _ready() -> void:
	sprite_2d.play("idle")
	_update_hearts()
	
	# Show START message at launch
	_show_message("🎮 START GAME 🎮\nPress Enter to Begin")

func _physics_process(delta: float) -> void:
	# If game hasn’t started yet
	if not game_started and not game_over:
		if Input.is_action_just_pressed("ui_accept"):
			game_started = true
			game_label.visible = false
		return
	
	# If game over or won → wait for restart
	if game_over:
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().reload_current_scene()
		return

	# Freeze player if game hasn't started yet
	if not game_started:
		return

	# Apply gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Walk / Run
	var direction := Input.get_axis("ui_left", "ui_right")
	var speed = 0.0
	
	if direction != 0:
		if Input.is_action_pressed("ui_shift"):
			speed = RUN_SPEED
		else:
			speed = WALK_SPEED

		velocity.x = direction * speed
		sprite_2d.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, RUN_SPEED)

	move_and_slide()

	# Animations
	if not is_on_floor():
		sprite_2d.play("jump")
	elif direction != 0:
		if Input.is_action_pressed("ui_shift"):
			sprite_2d.play("run")
		else:
			sprite_2d.play("walk")
	else:
		sprite_2d.play("idle")

	# Check if fell
	if position.y > FALL_LIMIT:
		_die()

func _die() -> void:
	lives -= 1
	_update_hearts()
	
	if lives > 0:
		print("Lost a life! Respawning...")
		position = Vector2(100, 100)  # Respawn point
	else:
		print("💀 GAME OVER 💀")
		game_over = true
		game_started = false
		_show_message("💀 GAME OVER 💀\nPress Enter to Restart")

func _update_hearts() -> void:
	for i in range(lives_panel.get_child_count()):
		var heart = lives_panel.get_child(i)
		heart.visible = i < lives

func _show_message(text: String) -> void:
	game_label.text = text
	game_label.visible = true


# Win Area2D
func _on_won_body_entered(body: Node2D) -> void:
	if body != self:
		return  # ignore anything other than the player

	print("🎉 YOU WON 🎉")
	game_started = false   # stop player movement
	game_over = true       # reuse game over check for restart logic
	_show_message("🎉 YOU WON 🎉\nPress Enter to Restart")


# Spikes detection (any Area2D tagged as "spike")
func _on_area_2d_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if not game_started:
		return
	
	if "spike" in area.name.to_lower():  # detect spikes by naming convention
		print("💀 Hit a spike! 💀")
		_die()
