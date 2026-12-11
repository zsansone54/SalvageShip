extends Control

signal closed(return_to_pause_menu: bool)

const SETTINGS_PATH := "user://settings.cfg"

const PAGES: Array[Dictionary] = [
	{
		"title": "Seven Minutes to Repair Your Ship",
		"message": "A sandstorm is headed your way. Recover the Engine Service Cartridge from the wrecked cargo ship and install it in your cockpit before the storm hits. The clock starts when you close this tutorial."
	},
	{
		"title": "Collect and Recycle Salvage",
		"message": "Move with WASD and look around with the mouse. Aim at loose salvage and hold E to pick it up. Start aboard your ship, then search the cargo bay across the sand. Bring what you find to your Recycler and select Recycle All to earn credits and empty your backpack."
	},
	{
		"title": "Power Drill: Open the Crew Quarters",
		"message": "Hold E at your Replicator to buy the Power Drill. Hold E at a bolted crew bulkhead to remove it. Inside, use the Drill to salvage lockers, beds, and other bolted furniture. Recycle that salvage to earn enough for the Angle Grinder."
	},
	{
		"title": "Angle Grinder: Clear the Maintenance Grille",
		"message": "Buy the Angle Grinder and use it to cut through a maintenance grille. Salvage the pipes, ducts, and machinery inside. Maintenance salvage is worth much more than loose cargo and will help pay for the Plasma Cutter."
	},
	{
		"title": "Plasma Cutter: Recover the Cartridge",
		"message": "Buy the Plasma Cutter, then find the large engine in the engine room. Aim at the amber cartridge near its base and hold E to cut it free. Leave two units of backpack space for it. The Recycler won't sell this part."
	},
	{
		"title": "Bring It Back to the Cockpit",
		"message": "Return to your ship and hold E at the cockpit console to install the cartridge before the clock reaches zero. Backpack, Mobility, Flashlight, and Price Visor upgrades are optional. Press F to toggle the flashlight after buying it. Press Esc to pause the clock or reopen this guide."
	}
]

@onready var content_container := \
	$Dimmer/CenterContainer/PanelContainer/MarginContainer/VBoxContainer

@onready var title_label: Label = \
	content_container.get_node("Title")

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
