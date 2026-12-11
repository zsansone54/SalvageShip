extends StaticBody3D

@export_enum("power_drill", "angle_grinder")
var required_tool: String = "power_drill"

@export var clear_time: float = 1.5


func interact() -> bool:
	if not GameManager.has_upgrade(required_tool):
		return false

	queue_free()
	return true
