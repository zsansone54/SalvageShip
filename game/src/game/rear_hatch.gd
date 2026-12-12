extends Node3D

const CLIP := &"hatch_open"

@export var starts_open: bool = false

@onready var _animation := $RearHatch.find_child("AnimationPlayer", true, false) as AnimationPlayer
@onready var _blocker: CollisionShape3D = $ClosedBlocker/CollisionShape3D
@onready var _doorway: Area3D = $DoorwaySensor
@onready var _sfx: AudioStreamPlayer3D = $HydraulicSFX

var _is_open := false
var _target_open := false
var _moving := false


func _ready() -> void:
	if _animation == null or not _animation.has_animation(CLIP):
		push_warning("RearHatchKit: GLB must be imported with the hatch_open animation.")
		return
	_animation.animation_finished.connect(_on_animation_finished)
	_is_open = starts_open
	if starts_open:
		_animation.play(CLIP)
		_animation.seek(_animation.get_animation(CLIP).length, true)
		_animation.pause()
		_blocker.set_deferred("disabled", true)


func get_prompt() -> String:
	if _animation == null or not _animation.has_animation(CLIP):
		return "Hatch unavailable"
	if _moving:
		return "Hatch moving..."
	if _is_open and _doorway_occupied():
		return "Step clear of the hatch to close it"
	return "Press E to close hatch" if _is_open else "Press E to open hatch"


func toggle_hatch() -> bool:
	if _moving or _animation == null or not _animation.has_animation(CLIP):
		return false
	if _is_open and _doorway_occupied():
		return false
	_target_open = not _is_open
	_moving = true
	# Leave the ramp intact. Block the threshold during movement.
	_blocker.set_deferred("disabled", false)
	_animation.stop()
	if _target_open:
		_animation.play(CLIP)
	else:
		_animation.play_backwards(CLIP)
	_sfx.play()
	return true


func _doorway_occupied() -> bool:
	for body in _doorway.get_overlapping_bodies():
		if body is CharacterBody3D:
			return true
	return false


func _on_animation_finished(animation_name: StringName) -> void:
	if not _moving or animation_name != CLIP:
		return
	_is_open = _target_open
	_moving = false
	_blocker.set_deferred("disabled", _is_open)
