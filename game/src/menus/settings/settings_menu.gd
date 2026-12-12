extends Control


@onready var slide_container: Control = $CenterContainer
@onready var sensitivity_label: Label = $CenterContainer/Panel/MarginContainer/VBoxContainer/MouseSensitivityLabel
@onready var sensitivity_slider: HSlider = $CenterContainer/Panel/MarginContainer/VBoxContainer/MouseSensitivitySlider
@onready var fullscreen_checkbox: CheckBox = $CenterContainer/Panel/MarginContainer/VBoxContainer/CheckBox
@onready var back_button: Button = $CenterContainer/Panel/MarginContainer/VBoxContainer/BackButton
@onready var rows: VBoxContainer = $CenterContainer/Panel/MarginContainer/VBoxContainer

const AUDIO_SETTINGS := "user://audio_settings.cfg"
const AUDIO_CONTROLS := {
	"Music": ["Music", "Music", 50.0],
	"SFX": ["SoundEffects", "Sound Effects", 100.0],
}

var is_closing := false
var _audio_changed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

	sensitivity_slider.value_changed.connect(
		_on_sensitivity_slider_value_changed
	)
	fullscreen_checkbox.toggled.connect(_on_fullscreen_toggled)
	back_button.pressed.connect(close_menu)

	var preferences := ConfigFile.new()
	preferences.load(AUDIO_SETTINGS)

	for bus_name: String in AUDIO_CONTROLS:
		var info: Array = AUDIO_CONTROLS[bus_name]
		var slider := rows.get_node(info[0] + "Slider") as HSlider
		var value := clampf(
			float(preferences.get_value("audio", bus_name, info[2])),
			0.0,
			100.0
		)

		slider.set_value_no_signal(value)
		_apply_audio_value(value, bus_name)
		slider.value_changed.connect(_on_audio_changed.bind(bus_name))


func open_menu() -> void:
	if visible:
		return

	sensitivity_slider.set_value_no_signal(GameManager.mouse_sensitivity)
	update_sensitivity_label(GameManager.mouse_sensitivity)

	fullscreen_checkbox.set_pressed_no_signal(
		get_window().mode in [
			Window.MODE_FULLSCREEN,
			Window.MODE_EXCLUSIVE_FULLSCREEN
		]
	)

	for bus_name: String in AUDIO_CONTROLS:
		var info: Array = AUDIO_CONTROLS[bus_name]
		var index := AudioServer.get_bus_index(bus_name)

		if index < 0:
			continue

		var value := 0.0

		if not AudioServer.is_bus_mute(index):
			value = roundf(
				db_to_linear(AudioServer.get_bus_volume_db(index)) * 100.0
			)

		var slider := rows.get_node(info[0] + "Slider") as HSlider
		slider.set_value_no_signal(value)
		_update_audio_label(value, bus_name)

	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	slide_container.slide_in()


func close_menu() -> void:
	if not visible or is_closing:
		return

	is_closing = true
	_save_audio_settings()

	var close_tween = slide_container.slide_out()
	await close_tween.finished

	hide()
	is_closing = false


func _on_sensitivity_slider_value_changed(value: float) -> void:
	GameManager.set_mouse_sensitivity(value)
	update_sensitivity_label(value)


func update_sensitivity_label(value: float) -> void:
	sensitivity_label.text = "Mouse Sensitivity: %.3f" % value


func _on_fullscreen_toggled(enabled: bool) -> void:
	GameManager.set_fullscreen(enabled)


func _on_audio_changed(value: float, bus_name: String) -> void:
	_apply_audio_value(value, bus_name)
	_audio_changed = true


func _apply_audio_value(value: float, bus_name: String) -> void:
	var index := AudioServer.get_bus_index(bus_name)

	if index >= 0:
		AudioServer.set_bus_mute(index, value <= 0.0)
		AudioServer.set_bus_volume_db(
			index,
			linear_to_db(maxf(0.001, value / 100.0))
		)

	_update_audio_label(value, bus_name)


func _update_audio_label(value: float, bus_name: String) -> void:
	var info: Array = AUDIO_CONTROLS[bus_name]
	var label := rows.get_node(info[0] + "Label") as Label
	label.text = "%s: %d%%" % [info[1], roundi(value)]


func _save_audio_settings() -> void:
	if not _audio_changed:
		return

	var preferences := ConfigFile.new()

	for bus_name: String in AUDIO_CONTROLS:
		var info: Array = AUDIO_CONTROLS[bus_name]
		var slider := rows.get_node(info[0] + "Slider") as HSlider
		preferences.set_value("audio", bus_name, slider.value)

	if preferences.save(AUDIO_SETTINGS) != OK:
		push_warning("Could not save audio settings.")
		return

	_audio_changed = false
