extends Node

#var server = WebSocketMultiplayerPeer.new()
#const PORT = 9000
#
#func _ready():
	## Listen on the specified port
	#var error = server.listen(PORT, PackedStringArray(), false) # Last param: gd_mp_api=false for raw websockets
	#if error != OK:
		#print("Failed to start server: ", error)
		#return
	#print("Server listening on port ", PORT)
	#
	## Connect signals for client events
	#server.peer_connected.connect(_client_connected)
	#server.peer_disconnected.connect(_client_disconnected)
#
#func _process(delta):
	## Important: Must poll regularly to process network events
	#server.poll()
#
	## Iterate over connected peers and process packets
	#for id in server.get_peers():
		#if server.has_peer(id):
			#var peer = server.get_peer(id)
			#while peer.get_available_packet_count() > 0:
				#var packet_bytes = peer.get_packet()
				#var is_string = server.is_peer_packet_string(id)
				#
				#if is_string:
					#var message = packet_bytes.get_string_from_utf8()
					#print("Received string from peer %d: %s" % [id, message])
					## Optional: Echo back to all clients
					#send_message_to_all("Peer %d said: %s" % [id, message])
				#else:
					#print("Received binary packet from peer %d, size: %d" % [id, packet_bytes.size()])
#
#func _client_connected(id):
	#print("Client connected with ID: ", id)
	#send_message_to_all("A new client connected!")
#
#func _client_disconnected(id):
	#print("Client disconnected with ID: ", id)
	#send_message_to_all("A client left.")
#
#func send_message_to_all(message):
	#for id in server.get_peers():
		## Set the peer to send to (server does not need this, clients do)
		## For a server broadcasting to all, we iterate through peers
		## For sending a string, convert to UTF8 byte array
		#server.set_target_peer(id)
		#server.send_packet(message.to_utf8_buffer())
	## Clear target peer setting for general polling
	#server.set_target_peer(MultiplayerPeer.TARGET_PEER_BROADCAST)
#
#func _notification(what):
	## Stop the server cleanly when the game quits
	#if what == NOTIFICATION_WM_CLOSE_REQUEST:
		#server.stop()
		

const PORT = 8080
const MAX_PLAYERS = 4
var server = WebSocketMultiplayerPeer.new()
var clients = {}

func _ready() -> void:
	
	host_game()


func _process(delta):
	
	# Important: Must poll regularly to process network events
	#server.poll()

	# Iterate over connected peers and process packets
	for peer_id in clients:
		var peer = server.get_peer(peer_id)
		
		peer.poll()
		
		#while peer.get_available_packet_count() > 0:
			#
			#print("Reading packets from : " + str(id))
			#var packet_bytes = peer.get_packet()
			#var is_string = server.is_peer_packet_string(id)
			#
			#if is_string:
				#var message = packet_bytes.get_string_from_utf8()
				#print("Received string from peer %d: %s" % [id, message])
				## Optional: Echo back to all clients
				##send_message_to_all("Peer %d said: %s" % [id, message])
			#else:
				#print("Received binary packet from peer %d, size: %d" % [id, packet_bytes.size()])

		var peer_state = peer.get_ready_state()
		
		if peer_state == WebSocketPeer.STATE_OPEN:

			while peer.get_available_packet_count():
				print("Packet available from : " + str(peer_id))
				var packet = peer.get_packet()
				if peer.was_string_packet():
					var packet_text = packet.get_string_from_utf8()
					print("< Got text data from peer %d: %s ... echoing" % [peer_id, packet_text])
					# Echo the packet back.
					peer.send_text(packet_text)
				else:
					print("< Got binary data from peer %d: %d ... echoing" % [peer_id, packet.size()])
					# Echo the packet back.
					peer.send(packet)
		elif peer_state == WebSocketPeer.STATE_CLOSED:
			# Remove the disconnected peer.
			clients.erase(peer_id)
			var code = peer.get_close_code()
			var reason = peer.get_close_reason()
			print("- Peer %s closed with code: %d, reason %s. Clean: %s" % [peer_id, code, reason, code != -1])


func host_game():
	# Set buffer sizes if needed (optional)
	# peer.set_buffers(1024, 64, 1024, 64) 
	var error = server.create_server(PORT) # Optionally specify a bind address: "0.0.0.0"
	if error != OK:
		print("Cannot host game: ", error)
		return

	#server.set_message_translation(true)
	
	multiplayer.multiplayer_peer = server
	print("Server started on port ", PORT)

	# Connect signals for managing player connections/disconnections
	multiplayer.peer_connected.connect(_new_player_connected)
	multiplayer.peer_disconnected.connect(_player_disconnected)
	multiplayer.peer_packet.connect(_received_message_callback) # Connect to the packet signal


func _new_player_connected(id):
	print("Player connected: ", id)
	# Add player scene logic here (e.g., spawn player character)
	clients[id] = {
		"id" : id
	}
	
	print(clients)
	
	#server.set_target_peer(id)
	#var message : String = "Welcome..."
	#var data = message.to_utf8_buffer()
	#server.put_packet(data)
	
	#message = "...new client..."
	#data = message.to_utf8_buffer()
	#server.put_packet(data)
	
	send_message_to_client(id, "Welcome to the WebSocket Server")
	

func _player_disconnected(id):
	print("Player disconnected: ", id)
	# Remove player scene logic here (e.g., delete player character node)
	clients.erase(id)
	
	print(clients)

func _received_message_callback(id: int, packet: PackedByteArray):
	
	print("Server recived message from: " + str(id))
	print(packet.get_string_from_utf8())
	
	# Retrieve the ID of the peer who sent the packet
	var sender_id = multiplayer.multiplayer_peer.get_packet_peer()

	# Retrieve the packet data (as raw bytes)
	var received_bytes = multiplayer.multiplayer_peer.get_packet()

	# Decode the bytes into a string (or your chosen data format)
	var message = received_bytes.get_string_from_utf8()

	print("Received message from peer ", sender_id, ": ", message)

	# Optional: Send a response back to the client or broadcast
	send_message_to_client(sender_id, "Message received!")


# Helper function to send data
func send_message_to_client(id : int, text_message : String):

	var bytes = text_message.to_utf8_buffer()

	#multiplayer.multiplayer_peer.target_peer = id # Set the target peer ID
	server.set_target_peer(id)
	#multiplayer.multiplayer_peer.put_packet(bytes)
	server.put_packet(bytes)
	#multiplayer.multiplayer_peer.target_peer = MultiplayerPeer.TARGET_PEER_BROADCAST # Reset to default if needed
	#server.set_target_peer(MultiplayerPeer.TARGET_PEER_BROADCAST)
	
