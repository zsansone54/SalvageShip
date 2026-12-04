extends StaticBody3D

@export var replicate_time: float = 0.5

func interact(hud: CanvasLayer) -> void:
	var animation := find_child("AnimationPlayer", true, false) as AnimationPlayer
	hud.open_replicator_menu(animation)
