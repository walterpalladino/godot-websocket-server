extends Node


var WS_URL = "ws://" + NetworkConfiguration.SERVER_IP + ":" + str(NetworkConfiguration.SERVER_PORT)

var players = {}

var local_player_id : int = -1

var debug_enabled : bool = false
