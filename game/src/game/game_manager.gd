extends Node

const ENGINE_CARTRIDGE_ID := 10
const DISPLAY_SETTINGS_PATH := "user://display_settings.cfg"

var game_data: Dictionary
var credits: int
var inventory_capacity: int
var inventory_used: int
var inventory: Array[int] = []
var upgrade_levels: Array[int] = []

var mouse_sensitivity: float = 0.005
var fullscreen_enabled := false

signal inventory_changed(used: int, capacity: int)
signal credits_changed(current_credits: int)
signal upgrade_purchased(upgrade_id: int, new_level: int)
signal mouse_sensitivity_changed(new_sensitivity: float)


func _ready() -> void:
	game_data = GameData.data()
	reset_run()
	_load_display_settings()


func reset_run() -> void:
	credits = game_data["initial_values"]["starting_credits"]
	inventory_capacity = game_data["initial_values"]["starting_capacity"]
	inventory_used = 0
	inventory.clear()
	upgrade_levels.resize(game_data["upgrades"].size())
	upgrade_levels.fill(0)

	credits_changed.emit(credits)
	inventory_changed.emit(inventory_used, inventory_capacity)


func get_salvage_data(salvage_id: int) -> Dictionary:
	var salvage_items = game_data["salvage_items"]
	var data := {}

	if salvage_id >= 0 and salvage_id < salvage_items.size():
		data = salvage_items[salvage_id]

	return data


func try_add_salvage(salvage_id: int) -> bool:
	var salvage_data = get_salvage_data(salvage_id)

	if salvage_data.is_empty():
		return false

	var item_size: int = salvage_data["inventory_size"]

	if item_size + inventory_used > inventory_capacity:
		return false

	inventory.append(salvage_id)
	inventory_used += item_size
	inventory_changed.emit(inventory_used, inventory_capacity)
	return true


func can_recycle_salvage(salvage_id: int) -> bool:
	return salvage_id != ENGINE_CARTRIDGE_ID


func recycle_inventory() -> bool:
	var kept_items: Array[int] = []
	var kept_capacity := 0
	var payout := 0

	for salvage_id in inventory:
		var item := get_salvage_data(salvage_id)

		if can_recycle_salvage(salvage_id):
			payout += int(item["credit_value"])
		else:
			kept_items.append(salvage_id)
			kept_capacity += int(item["inventory_size"])

	if kept_items.size() == inventory.size():
		return false

	inventory = kept_items
	inventory_used = kept_capacity
	credits += payout

	credits_changed.emit(credits)
	inventory_changed.emit(inventory_used, inventory_capacity)
	return true


func try_purchase_upgrade(upgrade_id: int) -> bool:
	var upgrades = game_data["upgrades"]

	if upgrade_id < 0 or upgrade_id >= upgrades.size():
		return false

	var upgrade_data = upgrades[upgrade_id]
	var upgrade_costs = upgrade_data["costs"]
	var current_level: int = upgrade_levels[upgrade_id]

	if current_level >= upgrade_costs.size():
		return false

	var cost: int = upgrade_costs[current_level]

	if credits < cost:
		return false

	credits -= cost
	upgrade_levels[upgrade_id] += 1
	var upgrade_effect: String = upgrade_data.get("effect", "")

	if upgrade_effect == "inventory_capacity":
		var amount: int = upgrade_data.get("amount_per_level", 0)
		inventory_capacity += amount

	credits_changed.emit(credits)
	inventory_changed.emit(inventory_used, inventory_capacity)
	upgrade_purchased.emit(upgrade_id, upgrade_levels[upgrade_id])

	return true


func set_mouse_sensitivity(new_sensitivity: float) -> void:
	mouse_sensitivity = clampf(new_sensitivity, 0.001, 0.020)
	mouse_sensitivity_changed.emit(mouse_sensitivity)


func set_fullscreen(enabled: bool) -> void:
	fullscreen_enabled = enabled
	_apply_display_settings()

	var preferences := ConfigFile.new()
	preferences.set_value("display", "fullscreen", fullscreen_enabled)

	if preferences.save(DISPLAY_SETTINGS_PATH) != OK:
		push_warning("Could not save display settings.")


func _load_display_settings() -> void:
	var preferences := ConfigFile.new()

	if preferences.load(DISPLAY_SETTINGS_PATH) == OK:
		fullscreen_enabled = bool(
			preferences.get_value("display", "fullscreen", false)
		)

	_apply_display_settings()


func _apply_display_settings() -> void:
	if fullscreen_enabled:
		get_window().mode = Window.MODE_FULLSCREEN
	else:
		get_window().mode = Window.MODE_WINDOWED


func get_upgrade_level(upgrade_name: String) -> int:
	var upgrades: Array = game_data["upgrades"]

	for index in range(upgrades.size()):
		if upgrades[index].get("id", "") == upgrade_name:
			return upgrade_levels[index]

	return 0


func has_upgrade(upgrade_name: String) -> bool:
	return get_upgrade_level(upgrade_name) > 0


func consume_engine_cartridge() -> bool:
	var index := inventory.find(ENGINE_CARTRIDGE_ID)

	if index == -1:
		return false

	var item := get_salvage_data(ENGINE_CARTRIDGE_ID)
	inventory.remove_at(index)
	inventory_used -= int(item["inventory_size"])
	inventory_changed.emit(inventory_used, inventory_capacity)
	return true
