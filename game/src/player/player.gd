extends CharacterBody3D

var input_direction: Vector2
var speed: float = 8.0
var hold_target: Node = null
var hold_progress: float = 0.0

@export var mouse_sensitivity: float = 0.005
@export var acceleration: float = 35.0
@export var jump_velocity: float = 4.5

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_raycast: RayCast3D = $Head/Camera3D/InteractionRaycast
@onready var hud = $Hud
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight


func _ready() -> void:
	mouse_sensitivity = GameManager.mouse_sensitivity
	GameManager.mouse_sensitivity_changed.connect(_on_mouse_sensitivity_changed)

	flashlight.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.hideui()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		hud.toggle_pause_menu()
		get_viewport().set_input_as_handled()
		return

	if hud.is_menu_open():
		return

	if event.is_action_pressed("flashlight"):
		if GameManager.has_upgrade("flashlight"):
			flashlight.visible = not flashlight.visible
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))

	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if hud.is_menu_open():
		_reset_hold()
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	input_direction = Input.get_vector("left", "right", "up", "down")
	var direction := (
		head.transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)
	).normalized()

	var mobility_level: int = GameManager.get_upgrade_level("movement_speed")
	var target_velocity := direction * speed * (1.0 + 0.08 * mobility_level)
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)

	if is_on_floor():
		horizontal_velocity = horizontal_velocity.move_toward(
			target_velocity,
			acceleration * delta
		)
		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.z

	move_and_slide()

	var aimed_target := interaction_raycast.get_collider() as Node

	if not is_instance_valid(aimed_target) or not aimed_target.has_method("interact"):
		_reset_hold()
		hud.hideui()
		return

	if aimed_target.is_in_group("ship_door_button"):
		_reset_hold()
		hud.showui(str(aimed_target.call("get_prompt")), 0.0)
		if Input.is_action_just_pressed("interact"):
			aimed_target.call("interact")
	elif aimed_target.is_in_group("tool_barrier"):
		handle_barrier_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("salvageable"):
		handle_salvage_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("recycler"):
		handle_recycler_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("replicator"):
		handle_replicator_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("repair_console"):
		handle_repair_interaction(aimed_target, delta)
	else:
		_reset_hold()
		hud.hideui()


func _reset_hold() -> void:
	hold_target = null
	hold_progress = 0.0


func _hold_interact(target: Node, delta: float, duration: float, prompt: String) -> bool:
	if hold_target != target:
		hold_target = target
		hold_progress = 0.0

	if Input.is_action_pressed("interact"):
		hold_progress += delta
	else:
		hold_progress = 0.0

	var hold_time := maxf(duration, 0.01)
	var progress_percent := minf(hold_progress / hold_time, 1.0) * 100.0
	hud.showui(prompt, progress_percent)

	if hold_progress < hold_time:
		return false

	_reset_hold()
	return true


func handle_salvage_interaction(target: Node, delta: float) -> void:
	var interaction_message := "Hold E to dismantle"
	var tool_id: String = target.call("get_required_tool")
	var tool_level: int = GameManager.get_upgrade_level(tool_id)

	if not tool_id.is_empty():
		if tool_level == 0:
			_reset_hold()
			hud.showui("Requires %s" % tool_id.capitalize(), 0.0)
			return

		if tool_id == "power_drill":
			interaction_message = "Hold E to unbolt"
		else:
			interaction_message = "Hold E to cut free"
	elif target.is_in_group("pickupable"):
		interaction_message = "Hold E to pick up"

	var salvage_id: int = target.get("salvage_id")
	var item: Dictionary = GameManager.get_salvage_data(salvage_id)
	var item_size: int = item.get("inventory_size", 0)
	var free_space: int = GameManager.inventory_capacity - GameManager.inventory_used

	if item_size > free_space:
		_reset_hold()

		var warning := "Not enough space: needs %d, %d free. Visit the Recycler." % [
			item_size, free_space
		]
		if free_space <= 0:
			warning = "Backpack full — recycle salvage to make room."

		hud.showui(warning, 0.0)
		return
	var dismantle_time: float = target.get("dismantle_time")

	if tool_id == "power_drill" or tool_id == "angle_grinder":
		if tool_level == 2:
			dismantle_time *= 0.8
		elif tool_level >= 3:
			dismantle_time *= 0.65

	var prompt := _with_visor_info(target, interaction_message)
	if not _hold_interact(target, delta, dismantle_time, prompt):
		return

	var was_salvaged: bool = target.call("interact")
	if was_salvaged:
		hud.hideui()


func _with_visor_info(target: Node, prompt: String) -> String:
	if not GameManager.has_upgrade("price_visor"):
		return prompt

	var salvage_id: int = target.get("salvage_id")
	var item: Dictionary = GameManager.get_salvage_data(salvage_id)

	if item.is_empty():
		return prompt

	var value_text := "Reserved for repair"
	if GameManager.can_recycle_salvage(salvage_id):
		value_text = "%d credits" % int(item["credit_value"])

	return "%s · %s · %d space\n%s" % [
		item["display_name"],
		value_text,
		int(item["inventory_size"]),
		prompt
	]


func handle_barrier_interaction(target: Node, delta: float) -> void:
	var tool_id: String = target.get("required_tool")

	if not GameManager.has_upgrade(tool_id):
		_reset_hold()
		hud.showui("Requires %s" % tool_id.capitalize(), 0.0)
		return

	var clear_time: float = target.get("clear_time")
	var prompt := "Hold E to unbolt barrier"

	if tool_id == "angle_grinder":
		prompt = "Hold E to cut grille"

	if not _hold_interact(target, delta, clear_time, prompt):
		return

	if target.call("interact"):
		hud.hideui()


func handle_recycler_interaction(target: Node, delta: float) -> void:
	var recycle_time: float = target.get("recycle_time")

	if not _hold_interact(target, delta, recycle_time, "Hold E to recycle salvage"):
		return

	hud.hideui()
	target.call("interact", hud)


func handle_replicator_interaction(target: Node, delta: float) -> void:
	var replicate_time: float = target.get("replicate_time")

	if not _hold_interact(target, delta, replicate_time, "Hold E to purchase upgrades"):
		return

	hud.hideui()
	target.call("interact", hud)


func handle_repair_interaction(target: Node, delta: float) -> void:
	if target.get("repaired"):
		_reset_hold()
		hud.showui("Ship already repaired", 0.0)
		return

	if not GameManager.inventory.has(GameManager.ENGINE_CARTRIDGE_ID):
		_reset_hold()
		hud.showui("Requires Engine Service Cartridge", 0.0)
		return

	var repair_time: float = target.get("repair_time")

	if not _hold_interact(target, delta, repair_time, "Hold E to install cartridge"):
		return

	if target.call("interact"):
		hud.open_win_menu()


func _on_mouse_sensitivity_changed(new_sensitivity: float) -> void:
	mouse_sensitivity = new_sensitivity
