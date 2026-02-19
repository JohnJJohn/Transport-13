extends CharacterBody2D

@onready var camera: Camera2D = $Camera2D
@onready var playerAudioListener: AudioListener2D = $PlayerListener
@onready var playerShader: CanvasLayer = $CanvasLayer

const SPEED = 5000

func _enter_tree():
	set_multiplayer_authority(name.to_int())
	

func _ready() -> void:
	if str(multiplayer.get_unique_id()) == str(name): 
		camera.make_current()
		playerAudioListener.make_current()
		playerShader.visible = true

func _physics_process(delta: float):
	
	if !is_multiplayer_authority():
		return
	
	$PlayerSprite.look_at(get_global_mouse_position())
	
	var direction := Input.get_vector("KEY_A", "KEY_D", "KEY_W", "KEY_S")
	if direction:
		velocity = direction * SPEED * delta
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()
