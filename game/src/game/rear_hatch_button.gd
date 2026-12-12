extends StaticBody3D

@onready var _door: Node = get_parent()
@onready var _plunger := $RearHatchButton.find_child("ButtonPlunger", true, false) as Node3D
@onready var _rest: Vector3 = _plunger.position if _plunger != null else Vector3.ZERO


func get_prompt() -> String:
	return _door.call("get_prompt")


func interact() -> void:
	if not _door.call("toggle_hatch") or _plunger == null:
		return
	var press := create_tween()
	press.tween_property(_plunger, "position", _rest + Vector3(0, 0, .021), .08)
	press.tween_property(_plunger, "position", _rest, .16)
