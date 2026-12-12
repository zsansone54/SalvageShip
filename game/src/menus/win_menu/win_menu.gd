extends Control

@onready var continue_button: Button = \
	$CenterContainer/Panel/MarginContainer/Content/ContinueButton
@onready var main_menu_button: Button = \
	$CenterContainer/Panel/MarginContainer/Content/MainMenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	continue_button.pressed.connect(_continue_exploring)
	main_menu_button.pressed.connect(_return_to_main_menu)


func open_menu() -> void:
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	continue_button.grab_focus()


func _continue_exploring() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _return_to_main_menu() -> void:
	var tree := get_tree()
	var error := tree.change_scene_to_file(
		"res://src/menus/main_menu/main_menu.tscn"
	)
	if error == OK:
		tree.paused = false
	else:
		push_error("Could not open the main menu: %s" % error)
