class_name Message
extends Resource

enum MessageType {
	
	#	Server originated
	SERVER_CLIENT_CONNECTED,	#	A new Client connected and the server inform other clients
	SERVER_CLIENT_DISCONNECTED,#	An existing Client disconnected and the server inform other clients
	SERVER_CLIENT_START,	#	Server informs clientes to start

	SERVER_CLIENT_UPDATE,	#	Server inform clients about client information
	SERVER_CLIENT_TRANSFORM_UPDATE,#	Server inform clients about client transform (position, rotation, scale)
	SERVER_CLIENT_ACTION,	#	Server inform clients about action from a particular client
	SERVER_CLIENT_MESSAGE,	#	Server inform clients a message sent from a client send message to other/s

	#	Client riginated
	CLIENT_CONNECT,	#	A client inform the server when connected
	CLIENT_UPDATE,	#	A client inform the server information updated
	CLIENT_TRANSFORM_UPDATE,	#	A client informs transform update to server
	CLIENT_ACTION,	#	A client inform action to the server
	CLIENT_MESSAGE,	#	Client send message to other client/s

	#	Server Status
	SERVER_FULL,	#	Server inform clients is full
	SERVER_SHUTDOWN,	#	Server inform clients about shutdown

}

static var last_id: int = 0

var origin : int
var destination : int

var id : int
var type : MessageType
var content : Variant
var date_time : String


func _init(p_origin : int, p_destination : int, p_type : MessageType, p_content : Variant, p_date_time : String = "") -> void:
	
	self.origin = p_origin
	self.destination = p_destination
	
	last_id = last_id + 1
	
	self.id = last_id
	self.type = p_type
	self.content = p_content
	self.date_time = p_date_time
	

func to_dictionary() -> Dictionary:
	
	return {
		"id" : id,
		"origin" : origin,
		"destination" : destination,
		"type" : type,
		"content" : content,
		"date_time" : date_time
	}
