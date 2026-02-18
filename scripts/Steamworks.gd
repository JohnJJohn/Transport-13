extends Node

var lobby_id : int = 0
var peer : SteamMultiplayerPeer
@export var player_scene : PackedScene
var is_host : bool = false
var is_joining : bool = false

func _ready() -> void:
	print("Steam Initalized!: ", Steam.steamInitEx(480, true))
	Steam.steamInit(true)
	Steam.initRelayNetworkAccess()
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.lobby_joined.connect(_on_lobby_joined)
	Steam.avatar_loaded.connect(_on_loaded_avatar)
	
func host_lobby():
	Steam.createLobby(Steam.LOBBY_TYPE_PUBLIC, 16)
	is_host = true
	
func join_lobby(lobby_id: int):
	is_joining = true
	print("trying to join lobby: ", lobby_id)
	Steam.joinLobby(lobby_id)

func _on_lobby_joined(lobby_id: int, permissions: int, locked: bool, response: int):
	
	if !is_joining:
		return
	
	print("Trying to join lobby - Lobby ID: ", lobby_id)
	print("Response code: ", response)
	print("My Steam ID: ", Steam.getSteamID())
	print("Lobby owner Steam ID: ", Steam.getLobbyOwner(lobby_id))
	print("Locked: ", locked)
	print("Permissions: ", permissions)
	print("Num members: ", Steam.getNumLobbyMembers(lobby_id))
	
	
	self.lobby_id = lobby_id
	peer = SteamMultiplayerPeer.new()
	peer.server_relay = true
	peer.create_client(Steam.getLobbyOwner(lobby_id))
	multiplayer.multiplayer_peer = peer
	
	is_joining = false

func _on_lobby_created(result: int, lobby_id: int):
	if result == Steam.Result.RESULT_OK:
		self.lobby_id = lobby_id
		
		peer = SteamMultiplayerPeer.new()
		peer.server_relay = true
		peer.create_host()
		
		multiplayer.multiplayer_peer = peer
		multiplayer.peer_connected.connect(_add_player)
		multiplayer.peer_disconnected.connect(_remove_player)
		_add_player()
		print("Lobby created, lobby id:", lobby_id)

func _add_player(id: int = 1):
	var player: Node = player_scene.instantiate()
	Steam.getPlayerAvatar(id)
	player.add_to_group("Players")
	player.name = str(id)
	print("Added player: ", id, "to group: ", player.get_groups())
	call_deferred("add_child", player)
	
func _remove_player(id: int) -> void:
	if !self.has_node(str(id)):
		return
		
	self.get_node(str(id)).queue_free()
	
func _on_loaded_avatar(user_id: int, avatar_size: int, avatar_buffer: PackedByteArray) -> void:
	await get_tree().create_timer(2.0).timeout

	print("Avatar for user: %s" % user_id)
	print("Size: %s" % avatar_size)

	# Create the image and texture for loading
	var avatar_image: Image = Image.create_from_data(avatar_size, avatar_size, false, Image.FORMAT_RGBA8, avatar_buffer)

	# Optionally resize the image if it is too large
	if avatar_size < 128:
		avatar_image.resize(128, 128, Image.INTERPOLATE_LANCZOS)

	# Apply the image to a texture
	var avatar_texture: ImageTexture = ImageTexture.create_from_image(avatar_image)
	
	var playerNumber
	
	playerNumber =+ 1
	
	print(playerNumber)

	var playerNode: Node = self.get_node(str(playerNumber))
	var playerSprite: Sprite2D = playerNode.get_node("PlayerSprite")
	
	playerSprite.set_texture(avatar_texture)
	
	
