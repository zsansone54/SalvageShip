extends Control

signal closed(return_to_pause_menu: bool)

const SETTINGS_PATH := "user://settings.cfg"

const PAGES: Array[Dictionary] = [
	{
		"title": "Beat the Sandstorm",
		"message": "Your ship has crashed landed near one of your companies' crashed cargo ships. You need a piece of it's engine to leave the planet and get home. Unfortunately, a terrible sandstorm is approaching which will spell certain doom if you get caught in it. Obtain this piece in the 10 minutes before the storm reaches your location!"
	},
	{
		"title": "Credits",
		"message": "The company you intern for has graciously decided to provide you with the tools needed to salvage through the wrecked ship. However, this comes at a cost. Begin by selling off some of the things in your ship and buy upgrades to get off the planet!"
	},
	{
		"title": "Movement and Interaction",
		"message": "WASD to move, mouse to look. Hold E to collect loose salvage. This tutorial can be viewed again at any time by pressing the open tutorial button on the pause menu (esc)"
	}
	
]

@onready var content_container := \
	$Dimmer/CenterContainer/PanelContainer/MarginContainer/VBoxContainer

@onready var title_label: Label = \
	$Dimmer/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Panel/Title

@onready var message_label: Label = \
	content_container.get_node("Message")

@onready var page_number: Label = \
	content_container.get_node("PageNumber")

@onready var back_button: Button = \
	content_container.get_node("Buttons/BackButton")

@onready var skip_button: Button = \
	content_container.get_node("Buttons/SkipButton")

@onready var next_button: Button = \
	content_container.get_node("Buttons/NextButton")

var current_page := 0
var return_to_pause_menu := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	back_button.pressed.connect(_previous_page)
	skip_button.pressed.connect(_close_tutorial)
	next_button.pressed.connect(_next_page)


func should_open_automatically() -> bool:
	var config := ConfigFile.new()

	if config.load(SETTINGS_PATH) != OK:
		return true

	return not bool(config.get_value("tutorial", "completed", false))


func open(from_pause_menu := false) -> void:
	return_to_pause_menu = from_pause_menu
	current_page = 0

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	visible = true
	_refresh_page()
	next_button.grab_focus()


func _refresh_page() -> void:
	var page := PAGES[current_page]

	title_label.text = page["title"]
	message_label.text = page["message"]
	page_number.text = "%d / %d" % [current_page + 1, PAGES.size()]

	back_button.disabled = current_page == 0
	next_button.text = "Begin!" if current_page == PAGES.size() - 1 else "Next"


func _next_page() -> void:
	if current_page >= PAGES.size() - 1:
		_close_tutorial()
		return

	current_page += 1
	_refresh_page()


func _previous_page() -> void:
	if current_page <= 0:
		return

	current_page -= 1
	_refresh_page()


func _close_tutorial() -> void:
	_save_completion()
	visible = false

	var reopen_pause := return_to_pause_menu
	return_to_pause_menu = false

	if not reopen_pause:
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	closed.emit(reopen_pause)


func _save_completion() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("tutorial", "completed", true)
	config.save(SETTINGS_PATH)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return

	if event.is_action_pressed("pause"):
		_close_tutorial()
		get_viewport().set_input_as_handled()
