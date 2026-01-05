extends Node



# Our TCP Server instance.
var tcp_server = TCPServer.new()

# Our connected peers list.
#	Dictionary:
#	key : peer_id : int
#	value :
#			peer : WebSocketPeer
#			connected : bool
#var peers: Dictionary[int, WebSocketPeer] = {}
var peers: Dictionary = {}

var last_peer_id := 1

#	{"peer_id" : peer_id, "peer" : peer, "message" : data})
static var output_messages : Array = []

#	{"peer_id" : peer_id, "peer" : peer, "message" : data})
static var input_messages : Array = []


func _ready():

	setup_server()


func _process(_delta):
	
	process_pending_messages()
	
	process_clients()
	

			
func setup_server():
	
	print("Starting server ...")

	# Start listening on the given port.
	var err = tcp_server.listen(NetworkConfiguration.SERVER_PORT)
	if err == OK:
		print("Server started.")
	else:
		push_error("Unable to start server.")
		set_process(false)


func process_clients():
	
	#	Check for new connected peers
	check_new_connected_peers()

	# Iterate over all connected peers using "keys()" so we can erase in the loop
	for peer_id in peers.keys():
		process_messages_from_peer(peer_id)

			

func check_new_connected_peers():

	while tcp_server.is_connection_available():
		
		last_peer_id += 1
		print("+ Peer %d connected." % last_peer_id)
		var ws = WebSocketPeer.new()
		
		ws.supported_protocols = NetworkConfiguration.protocols
		
		ws.accept_stream(tcp_server.take_connection())
		peers[last_peer_id] = {
			"peer" : ws,
			"connected" : false
		}
		
		send_message_to_peer(last_peer_id)
		
		#await get_tree().create_timer(0.10).timeout
		#send_delayed_message(last_peer_id)
		#get_tree().create_timer(0.10).connect("timeout", send_delayed_message)
		
		print(peers)
	

#func send_delayed_message(peer_id : int):
#	print("send_delayed_message")
#	send_message_to_peer(peer_id)

			
func process_messages_from_peer(peer_id : int):

	var peer = peers[peer_id].peer

	peer.poll()

	var peer_state = peer.get_ready_state()
	
	if peer_state == WebSocketPeer.STATE_OPEN:				
		while peer.get_available_packet_count():
			process_packet(peer_id)
				
	elif peer_state == WebSocketPeer.STATE_CLOSED:		
		close_peer_connection(peer_id)


func process_packet(peer_id : int):

	var peer = peers[peer_id].peer

	var packet = peer.get_packet()

	if peer.was_string_packet():
		var packet_text = packet.get_string_from_utf8()
		print("< Got text data from peer %d: %s ... echoing" % [peer_id, packet_text])
		# Echo the packet back.
		peer.send_text(packet_text)
		
		#send_message_to_peer(last_peer_id)

	else:
		print("< Got binary data from peer %d: %d ... echoing" % [peer_id, packet.size()])
		# Echo the packet back.
		peer.send(packet)


func close_peer_connection(peer_id):

	var peer = peers[peer_id].peer

	# Remove the disconnected peer.
	peers.erase(peer_id)
	var code = peer.get_close_code()
	var reason = peer.get_close_reason()
	print("- Peer %s closed with code: %d, reason %s. Clean: %s" % [peer_id, code, reason, code != -1])

	#	Inform others peers

			
func _exit_tree():
	
	# Stop the server when the node is freed
	tcp_server.stop()
	for peer_id in peers:
		print("Disconnecting peer : " + str(peer_id))
		peers[peer_id].peer.disconnect_from_host()
					

func send_message_to_peer(peer_id : int):
	
	var content = {
			"peer_id" : peer_id
		}
	
	var new_message = Message.new(
		0, 
		peer_id, 
		Message.MessageType.SERVER_CLIENT_CONNECTED,
		content,
		""
	)
	
	#var peer = peers[peer_id]
	var data = JSON.stringify(new_message.to_dictionary())
	
	var peer = peers[peer_id].peer
	output_messages.append({"peer_id" : peer_id, "peer" : peer, "message" : data})
	#peer.send_text(data)


func process_pending_messages():
	
	#	Check output messages
	if output_messages.size() > 0:
		if peers.has(output_messages[0].peer_id):
			var peer = output_messages[0].peer
			peer.send_text(output_messages[0].message)
			output_messages.remove_at(0)
