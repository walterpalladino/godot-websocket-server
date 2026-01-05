extends Node


var socket : WebSocketPeer
var socket_connected : bool = false


func _ready():
	
	set_process(false)
	start_client()


func _process(delta):

	process_client()
	

func _exit_tree():
	
	# Ensure the socket is closed properly when the node is freed
	if socket and socket.get_ready_state() != WebSocketPeer.STATE_CLOSED:
		socket.close()
		# You may need to yield here and continue polling if a clean close is critical
	


func send_message(message : String):
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		# Send a text frame
		socket.send(message.to_utf8_buffer())
	else:
		print("Cannot send message, connection not open.")


func start_client():
	
	print("Starting client ...")
	
	socket = WebSocketPeer.new()
	
	socket.set_supported_protocols(NetworkConfiguration.protocols)
	
	# Start the connection
	var err = socket.connect_to_url(ClientConfiguration.WS_URL)
	if err != OK:
		print("Connection failed: %d" % err)
	else:
		print("Attempting to connect to %s..." % ClientConfiguration.WS_URL)
		set_process(true)		
		
		
func process_client():
	
	# Call poll() regularly to process network events, transfer data, and update state.
	socket.poll()
	var state = socket.get_ready_state()

	if state == WebSocketPeer.STATE_OPEN:
		
		if not socket_connected:
			client_connected()

		client_poll_messages()
	
	elif state == WebSocketPeer.STATE_CONNECTING:
		# Optional: Display a status message while connecting
		#print("Connecting...")
		pass
		
	elif state == WebSocketPeer.STATE_CLOSING:
		# Keep polling to achieve a proper, clean close.
		#print("Disconnecting...")
		pass
		
	elif state == WebSocketPeer.STATE_CLOSED:
		client_disconnected()
				

func client_connected():

	socket_connected = true
	
	# The connection is open, the protocol should now be available
	var protocol = socket.get_selected_protocol()
	if protocol.is_empty():
		print("Connected, but no protocol was selected by the server.")
	else:
		print("Selected protocol: ", protocol)
	
	
	#print("Connected with protocol: ", socket.get_selected_protocol())
	# Send an initial message once connected
	socket.send_text("Hello from Godot!")
	#send_message("Hello says the Godot Client!!!")


func client_disconnected():
	
	# Handle the closed state
	# The code will be `-1` if the disconnection was not properly notified by the remote peer.
	var code = socket.get_close_code()
	var reason = socket.get_close_reason()
	print("WebSocket closed with code: %d, reason: %s" % [code, reason])

	set_process(false) # Stop processing once fully closed


func client_poll_messages():
	
	# Check if any packets are available to read
	while socket.get_available_packet_count():
		
		# Retrieve the packet and convert it to a UTF-8 string (assuming text data)
		#print("Received from server: ", socket.get_packet().get_string_from_utf8())

		var packet = socket.get_packet()
		if socket.was_string_packet():
			var packet_text = packet.get_string_from_utf8()
			print("< Got text data from server: %s" % packet_text)
		else:
			print("< Got binary data from server: %d bytes" % packet.size())
