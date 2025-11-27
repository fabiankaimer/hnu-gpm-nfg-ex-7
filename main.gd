extends Node

var player_scene: PackedScene = preload("uid://chqiud023xaq3")

@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner

func _ready() -> void:
	# Define spawn function on how to spawn new players
	multiplayer_spawner.spawn_function = func(data):
		var player = player_scene.instantiate() as Player
		player.name = str(data.peer_id)
		player.input_multiplayer_authority = data.peer_id
		return player
	
	# Notify server that the peer is ready
	peer_ready.rpc_id(1)

# RPC annotation informs the server that this local peer is ready
@rpc("any_peer", "call_local", "reliable")
func peer_ready() -> void:
	# Get unique sender id
	var sender_id = multiplayer.get_remote_sender_id()
	
	# Call the multiplayer spawn function, defined in _ready method and pass the unique sender ID
	multiplayer_spawner.spawn({ "peer_id": sender_id })
