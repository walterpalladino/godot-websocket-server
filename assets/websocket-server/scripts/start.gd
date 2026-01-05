extends Node

@export var client_scene : PackedScene
@export var server_scene : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if "--server" in OS.get_cmdline_args():
		start_server.call_deferred()
	else:
		start_client.call_deferred()

func start_server():
	get_tree().change_scene_to_packed(server_scene)

func start_client():
	#	Just for testing to allow the sever to start
	await get_tree().create_timer(5.0).timeout
	get_tree().change_scene_to_packed(client_scene)
