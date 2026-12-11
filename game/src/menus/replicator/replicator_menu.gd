extends Control

@onready var slide_container = $CenterContainer
@onready var credits_label: Label = $CenterContainer/Panel/MarginContainer/VBoxContainer/CreditsLabel
@onready var upgrade_purchase_list: VBoxContainer = $CenterContainer/Panel/MarginContainer/VBoxContainer/UpgradeScroll/UpgradePurchaseList
@onready var close_button: Button = $CenterContainer/Panel/MarginContainer/VBoxContainer/CloseButton

var station_animation: AnimationPlayer
var is_closing := false
var level_labels: Array[Label] = []
var purchase_buttons: Array[Button] = []


func _ready() -> void:
	hide()
	close_button.pressed.connect(close_menu)
	GameManager.credits_changed.connect(_on_credits_changed)
	_build_upgrade_rows()


func open_menu(animation: AnimationPlayer = null) -> void:
	if visible or is_closing:
		return

	station_animation = animation
	refresh_menu()
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	await get_tree().process_frame
	if visible and not is_closing:
		slide_container.slide_in()


func close_menu() -> void:
	if not visible or is_closing:
		return

	is_closing = true
	var close_tween: Tween = slide_container.slide_out()
	await close_tween.finished

	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	is_closing = false


func _build_upgrade_rows() -> void:
	var upgrades: Array = GameManager.game_data["upgrades"]

	for upgrade_id in range(upgrades.size()):
		var upgrade: Dictionary = upgrades[upgrade_id]
		var row := VBoxContainer.new()
		upgrade_purchase_list.add_child(row)

		var name_label := Label.new()
		name_label.text = upgrade["display_name"]
		name_label.add_theme_font_size_override("font_size", 26)
		row.add_child(name_label)

		var description_label := Label.new()
		description_label.text = upgrade.get("description", "")
		description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description_label.modulate = Color(0.8, 0.8, 0.8)
		row.add_child(description_label)

		var details := HBoxContainer.new()
		row.add_child(details)

		var level_label := Label.new()
		level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_child(level_label)
		level_labels.append(level_label)

		var button := Button.new()
		button.custom_minimum_size = Vector2(160, 44)
		button.pressed.connect(_on_purchase_button_pressed.bind(upgrade_id))
		details.add_child(button)
		purchase_buttons.append(button)

		if upgrade_id < upgrades.size() - 1:
			row.add_child(HSeparator.new())


func refresh_menu() -> void:
	credits_label.text = "Credits: %d" % GameManager.credits
	var upgrades: Array = GameManager.game_data["upgrades"]

	for upgrade_id in range(upgrades.size()):
		var costs: Array = upgrades[upgrade_id]["costs"]
		var level: int = GameManager.upgrade_levels[upgrade_id]
		var button := purchase_buttons[upgrade_id]

		if costs.size() == 1:
			level_labels[upgrade_id].text = "Unlocked" if level > 0 else "Not purchased"
		else:
			level_labels[upgrade_id].text = "Level %d / %d" % [level, costs.size()]

		if level >= costs.size():
			button.text = "Owned" if costs.size() == 1 else "Max Level"
			button.disabled = true
		else:
			var cost: int = costs[level]
			button.text = "%d Credits" % cost
			button.disabled = GameManager.credits < cost


func _on_purchase_button_pressed(upgrade_id: int) -> void:
	if is_closing or not GameManager.try_purchase_upgrade(upgrade_id):
		return

	if is_instance_valid(station_animation):
		station_animation.stop()
		station_animation.play("replicate")
		_play_station_sfx()


func _on_credits_changed(_current_credits: int) -> void:
	if visible:
		refresh_menu()

func _play_station_sfx() -> void:
	var node: Node = station_animation
	while node != null:
		var sfx := node.get_node_or_null("CycleSFX") as AudioStreamPlayer3D
		if sfx != null:
			sfx.stop()
			sfx.play()
			return
		node = node.get_parent()
