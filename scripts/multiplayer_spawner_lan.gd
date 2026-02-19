extends MultiplayerSpawner

@export var networkPlayer: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.peer_connected.connect(spawn_player)
	
func spawn_player(id: int) -> void:
	if !multiplayer.is_server(): 
		return
		
	var player: Node = networkPlayer.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	
	get_node(spawn_path).call_deferred("add_child", player)
