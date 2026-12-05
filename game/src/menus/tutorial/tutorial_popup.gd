extends Control

signal closed(return_to_pause_menu: bool)

const SETTINGS_PATH := "user://settings.cfg"

const PAGES: Array[Dictionary] = [
	{
		"title": "Your Ship Needs a Part",
		"message": "Your ship is stranded. Recover the Engine Service Cartridge from the cargo ship’s engine room, then bring it back to your cockpit to repair your ship."
	},
	{
		"title": "Pick Up Loose Salvage",
		"message": "Use WASD to move and the mouse to look around. Aim your crosshair at loose salvage and hold E until the progress bar fills. Start with the items aboard your ship. The Salvage counter shows how much backpack space you’ve used."
	},
	{
		"title": "Earn Credits",
		"message": "Aim at the Recycler and hold E to open it. Choose Recycle All to turn ordinary salvage into credits and free up backpack space. If your backpack fills up, recycle what you’re carrying and go back for more."
	},
	{
		"title": "Buy the Plasma Cutter",
		"message": "Hold E at the Replicator to open the upgrade menu. The Plasma Cutter costs 85 credits and is required for the repair. Cargo Expansion gives you more backpack space, and the Helmet Flashlight lights up dark areas. Both are optional. Once you buy the flashlight, press F to toggle it."
	},
	{
		"title": "Recover the Cartridge",
		"message": "Board the cargo ship and find the large engine in the engine room. Look for the amber cartridge near its base. With the Plasma Cutter purchased and two units of backpack space free, aim at the cartridge and hold E to cut it free. The Recycler won’t sell this part."
	},
	{
		"title": "Repair Your Ship",
		"message": "Return to your own ship, go to the cockpit, and hold E at the control console to install the cartridge. Once your ship is repaired, you can keep exploring or return to the main menu. You can reopen this guide from the pause menu."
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
