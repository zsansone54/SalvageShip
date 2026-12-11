extends Node

const CLICK_SOUND: AudioStream = preload("res://assets/kenney_audio/Audio/click3.ogg")

var _click_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_click_player = AudioStreamPlayer.new()
	_click_player.stream = CLICK_SOUND
	_click_player.bus = &"SFX"
	_click_player.volume_db = -12.0
	add_child(_click_player)

	get_tree().node_added.connect(_on_node_added)

	await get_tree().process_frame
	for node in get_tree().root.find_children("*", "BaseButton", true, false):
		_on_node_added(node)


func _on_node_added(node: Node) -> void:
	var button := node as BaseButton
	if button != null and not button.button_down.is_connected(_play_click):
		button.button_down.connect(_play_click)


func _play_click() -> void:
	_click_player.play()
