extends Node3D

const Player := preload("uid://dl2ed4gkybggf")
const World := preload("uid://bs8hcp8xjneqt")

const DEFAULT_PORT := 8910
const MAX_CLIENTS := 3

@onready var view: Node3D = $View
@onready var hud: Control = $HUD
@onready var lobby: PanelContainer = $Lobby
@onready var address_entry: LineEdit = $Lobby/MarginContainer/VBoxContainer/AddressEntry

var peer := ENetMultiplayerPeer.new()

func _ready() -> void:
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# Reduce background and sun brightness when using the Compatibility renderer;
		# this tries to roughly match the appearance of Forward+.
		# This compensates for the different color space and light rendering for lights with shadows enabled.
		$Sun.light_energy = 0.24
		$Sun.shadow_opacity = 0.85
		$Environment.environment.background_energy_multiplier = 0.25


func _on_host_button_pressed() -> void:
	lobby.hide()
	
	peer.create_server(DEFAULT_PORT, MAX_CLIENTS)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(add_player)
	
	add_player(multiplayer.get_unique_id())
	hud.show()
	add_child(World.instantiate())


func _on_join_button_pressed() -> void:
	lobby.hide()
	peer.create_client(address_entry.text, DEFAULT_PORT)
	multiplayer.multiplayer_peer = peer
	hud.show()


func add_player(peer_id: int):
	var player := Player.instantiate()
	player.name = str(peer_id)
	add_child(player)
	connect_to_view.rpc_id(peer_id, player.get_path())


@rpc("call_local")
func connect_to_view(player_path: NodePath):
	var player = get_node(player_path)
	player.view = view
	view.target = player
