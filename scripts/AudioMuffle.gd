extends AudioStreamPlayer2D

@onready var ray: RayCast2D = $RayCast2D

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	# Find the local player belonging to this client
	var local_player = null
	for player in get_tree().get_nodes_in_group("Players"):
		if player.is_multiplayer_authority():
			local_player = player
			break

	if local_player == null:
		return
	
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, local_player.global_position)
	var result = space_state.intersect_ray(query)
	
	if result:
		var hit = result.collider
		if hit.is_in_group("Players"):
			print("Player is visible!")
			bus = "Master"
		else:
			print("Blocked by: ", hit.name)
			bus = "Muffled"
	else:
		# Nothing hit means clear line of sight
		bus = "Master"