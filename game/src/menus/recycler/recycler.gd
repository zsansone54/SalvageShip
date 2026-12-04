extends StaticBody3D

@export var recycle_time: float = 0.5

func interact(hud: CanvasLayer) -> void:
	var animation := find_child("AnimationPlayer", true, false) as AnimationPlayer
	hud.open_recycler_menu(animation)
