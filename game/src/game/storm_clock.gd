extends Node

signal expired

const STORM_SECONDS := 600
const MAIN_MENU := "res://src/menus/main_menu/main_menu.tscn"

var lost := false
var _started := false
var _timer: Timer
var _label: Label
var _last_second := -1


func setup(top_hud: Control) -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE

	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 28)
	top_hud.add_child(_label)
	_show_time(ceili(STORM_SECONDS))

	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timeout)
	add_child(_timer)
	set_process(false)


func start() -> void:
	if _started:
		return

	_started = true
	_timer.start(STORM_SECONDS)
	set_process(true)


func stop_for_win() -> void:
	_timer.stop()
	set_process(false)
	_label.text = "Ship repaired"


func _process(_delta: float) -> void:
	_show_time(ceili(_timer.time_left))


func _show_time(seconds: int) -> void:
	if seconds == _last_second:
		return

	_last_second = seconds
	var minutes := floori(seconds / 60.0)
	_label.text = "Sandstorm in %02d:%02d" % [minutes, seconds % 60]

	if seconds <= 60:
		_label.modulate = Color(1.0, 0.66, 0.24)


func _on_timeout() -> void:
	lost = true
	set_process(false)
	_show_time(0)
	expired.emit()
	_show_loss_menu()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _show_loss_menu() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0.05, 0.025, 0.01, 0.88)
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.z_index = 120
	get_parent().add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", preload("res://assets/ui/loss_panel.tres"))
	panel.custom_minimum_size = Vector2(460, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var title := Label.new()
	title.text = "Sandstorm Hit"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	var title_strip := StyleBoxFlat.new()
	title_strip.bg_color = Color("#343C49")
	title_strip.content_margin_top = 8.0
	title_strip.content_margin_bottom = 8.0
	title.add_theme_stylebox_override("normal", title_strip)
	content.add_child(title)

	var message := Label.new()
	message.text = "Your ship was not repaired in time."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_color_override("font_color", Color("#182537"))
	content.add_child(message)

	var retry := Button.new()
	retry.text = "Retry"
	retry.pressed.connect(_retry)
	content.add_child(retry)

	var menu := Button.new()
	menu.text = "Return to Main Menu"
	menu.pressed.connect(_return_to_main_menu)
	content.add_child(menu)
	retry.grab_focus()


func _retry() -> void:
	var tree := get_tree()
	GameManager.reset_run()
	var result := tree.reload_current_scene()

	if result == OK:
		tree.paused = false
	else:
		push_error("Could not restart the run: %s" % result)


func _return_to_main_menu() -> void:
	var tree := get_tree()
	var result := tree.change_scene_to_file(MAIN_MENU)

	if result == OK:
		tree.paused = false
	else:
		push_error("Could not open the main menu: %s" % result)
