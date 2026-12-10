extends StaticBody3D

@export var dismantle_time: float = 1.5
@export var salvage_id: int = 0


func get_required_tool() -> String:
	var item := GameManager.get_salvage_data(salvage_id)
	return str(item.get("required_tool", ""))


func interact() -> bool:
	var tool_id := get_required_tool()
	if not tool_id.is_empty() and not GameManager.has_upgrade(tool_id):
		return false

	var added := GameManager.try_add_salvage(salvage_id)
	if added:
		queue_free()

	return added
