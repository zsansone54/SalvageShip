extends Control

signal tutorial_requested


@onready var slide_container = $CenterContainer

@onready var resume_button: Button = \
	$CenterContainer/Panel/MarginContainer/VBoxContainer/ButtonRow/ResumeButton

@onready var options_button: Button = \
	$CenterContainer/Panel/MarginContainer/VBoxContainer/ButtonRow/OptionsButton

@onready var tutorial_button: Button = \
	$CenterContainer/Panel/MarginContainer/VBoxContainer/ButtonRow/TutorialButton

@onready var return_to_menu_button: Button = \
	$CenterContainer/Panel/MarginContainer/VBoxContainer/ButtonRow/ReturnToMenuButton

@onready var settings_menu = $SettingsMenu


var is_closing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

	resume_button.pressed.connect(close_menu)
	options_button.pressed.connect(_on_options_button_pressed)
	tutorial_button.pressed.connect(_on_tutorial_button_pressed)
	return_to_menu_button.pressed.connect(
		_on_return_to_menu_button_pressed
	)


func open_menu() -> void:
	if visible or is_closing:
		return

	show()

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	slide_container.slide_in()
	resume_button.grab_focus()


func close_menu() -> void:
	if not visible or is_closing:
		return

	is_closing = true

	var close_tween: Tween = slide_container.slide_out()
	await close_tween.finished

	hide()

	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	is_closing = false


func hide_for_tutorial() -> void:
	# Do not unpause when switching from the pause menu to the tutorial.
	hide()


func reopen_after_tutorial() -> void:
	# The game should remain paused while returning to the pause menu.
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	show()
	slide_container.slide_in()
	tutorial_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return

	if settings_menu.visible:
		return

	if event.is_action_pressed("pause"):
		close_menu()
		get_viewport().set_input_as_handled()


func _on_options_button_pressed() -> void:
	if is_closing:
		return

	settings_menu.open_menu()


func _on_tutorial_button_pressed() -> void:
	if is_closing:
		return

	tutorial_requested.emit()


func _on_return_to_menu_button_pressed() -> void:
	if is_closing:
		return

	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(
		"res://src/menus/main_menu/main_menu.tscn"
	)
