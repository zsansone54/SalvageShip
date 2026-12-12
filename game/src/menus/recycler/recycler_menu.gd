extends Control

@onready var slide_container = $CenterContainer
@onready var inventory_list = $CenterContainer/Panel/MarginContainer/VBoxContainer/InventoryList
@onready var total_value_label = $CenterContainer/Panel/MarginContainer/VBoxContainer/TotalValueLabel
@onready var recycle_all_button = $CenterContainer/Panel/MarginContainer/VBoxContainer/ButtonRow/RecycleAllButton
@onready var close_button = $CenterContainer/Panel/MarginContainer/VBoxContainer/ButtonRow/CloseButton

var station_animation: AnimationPlayer
var is_closing := false


func _ready() -> void:
	hide()

	recycle_all_button.pressed.connect(_on_recycle_all_pressed)
	close_button.pressed.connect(close_menu)


func open_menu(animation: AnimationPlayer = null) -> void:
	station_animation = animation
	populate_inventory_list()

	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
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


func populate_inventory_list() -> void:
	for child in inventory_list.get_children():
		inventory_list.remove_child(child)
		child.queue_free()

	var item_counts: Dictionary = {}
	var total_value := 0
	var has_recyclable_items := false

	for salvage_id in GameManager.inventory:
		item_counts[salvage_id] = item_counts.get(salvage_id, 0) + 1

	for salvage_id in item_counts:
		var item_data := GameManager.get_salvage_data(salvage_id)
		var quantity: int = item_counts[salvage_id]
		var details := "Reserved for ship repair"

		if GameManager.can_recycle_salvage(salvage_id):
			var value := int(item_data["credit_value"]) * quantity
			total_value += value
			has_recyclable_items = true
			details = "%d Credits" % value

		var item_label := Label.new()
		item_label.add_theme_color_override("font_color", Color("#182537"))
		item_label.text = "%s (%d) — %s" % [
			item_data["display_name"],
			quantity,
			details
		]
		inventory_list.add_child(item_label)

	if item_counts.is_empty():
		var empty_label := Label.new()
		empty_label.add_theme_color_override("font_color", Color("#182537"))
		empty_label.text = "No salvage stored."
		inventory_list.add_child(empty_label)

	total_value_label.text = "Total Value: %d Credits" % total_value
	recycle_all_button.disabled = not has_recyclable_items


func _on_recycle_all_pressed() -> void:
	if not GameManager.recycle_inventory():
		return

	if is_instance_valid(station_animation):
		station_animation.stop()
		station_animation.play("recycle_once")
		_play_station_sfx()

	populate_inventory_list()
	
func _play_station_sfx() -> void:
	var node: Node = station_animation
	while node != null:
		var sfx := node.get_node_or_null("SFX") as AudioStreamPlayer3D
		if sfx != null:
			sfx.stop()
			sfx.play()
			return
		node = node.get_parent()
