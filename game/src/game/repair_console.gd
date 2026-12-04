extends StaticBody3D

@export var repair_time: float = 1.0

@onready var installed_cartridge: Node3D = $InstalledCartridge

var repaired := false


func _ready() -> void:
	installed_cartridge.hide()


func interact() -> bool:
	if repaired:
		return false

	if not GameManager.consume_engine_cartridge():
		return false

	repaired = true
	installed_cartridge.show()
	return true
