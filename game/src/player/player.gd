extends CharacterBody3D

var input_direction: Vector2
var speed: float = 8.0
var hold_target: Node = null
var hold_progress: float = 0.0

@export var mouse_sensitivity: float = 0.005
@export var acceleration: float = 35.0
@export var jump_velocity: float = 4.5

@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var interaction_raycast = $Head/Camera3D/InteractionRaycast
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
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))

	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if hud.is_menu_open():
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	input_direction = Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_direction.x, 0, input_direction.y)).normalized()

	var mobility_level := GameManager.get_upgrade_level("movement_speed")
	var target_velocity = direction * speed * (1.0 + 0.08 * mobility_level)
	var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)

	if is_on_floor():
		if direction:
			horizontal_velocity = horizontal_velocity.move_toward(
				target_velocity,
				acceleration * delta
			)
		else:
			horizontal_velocity = horizontal_velocity.move_toward(
				Vector3.ZERO,
				acceleration * delta
			)

		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.z

	move_and_slide()

	if not interaction_raycast.is_colliding():
		hud.hideui()
		hold_target = null
		hold_progress = 0.0
		return

	var aimed_target := interaction_raycast.get_collider() as Node

	if aimed_target == null or not aimed_target.has_method("interact"):
		hud.hideui()
		hold_target = null
		hold_progress = 0.0
		return

	if aimed_target.is_in_group("salvageable"):
		handle_salvage_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("recycler"):
		handle_recycler_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("replicator"):
		handle_replicator_interaction(aimed_target, delta)
	elif aimed_target.is_in_group("repair_console"):
		handle_repair_interaction(aimed_target, delta)
	else:
		hud.hideui()
		hold_target = null
		hold_progress = 0.0


func handle_salvage_interaction(aimed_target: Node, delta: float) -> void:
	var interaction_message := "Hold E to dismantle"
	var tool_id: String = aimed_target.call("get_required_tool")
	var tool_level := GameManager.get_upgrade_level(tool_id)

	if not tool_id.is_empty():
		if tool_level == 0:
			hold_target = null
			hold_progress = 0.0
			hud.showui("Requires %s" % tool_id.capitalize(), 0.0)
			return

		if tool_id == "power_drill":
			interaction_message = "Hold E to unbolt"
		else:
			interaction_message = "Hold E to cut free"
	elif aimed_target.is_in_group("pickupable"):
		interaction_message = "Hold E to pick up"

	if aimed_target != hold_target:
		hold_target = aimed_target
		hold_progress = 0.0

	var dismantle_time := maxf(float(hold_target.get("dismantle_time")), 0.01)
	if tool_id == "power_drill" or tool_id == "angle_grinder":
		if tool_level == 2:
			dismantle_time *= 0.8
		elif tool_level >= 3:
			dismantle_time *= 0.65

	if Input.is_action_pressed("interact"):
		hold_progress += delta
	else:
		hold_progress = 0.0

	var progress_percent := (hold_progress / dismantle_time) * 100.0
	hud.showui(_with_visor_info(aimed_target, interaction_message), progress_percent)

	if hold_progress < dismantle_time:
		return

	var completed_target := hold_target
	hold_target = null
	hold_progress = 0.0

	var was_salvaged: bool = completed_target.call("interact")

	if was_salvaged:
		hud.hideui()


func _with_visor_info(target: Node, prompt: String) -> String:
	if not GameManager.has_upgrade("price_visor"):
		return prompt

	var salvage_id := int(target.get("salvage_id"))
	var item := GameManager.get_salvage_data(salvage_id)

	if item.is_empty():
		return prompt

	var value_text := "Reserved for repair"
	if GameManager.can_recycle_salvage(salvage_id):
		value_text = "%d credits" % int(item["credit_value"])

	return "%s · %s · %d space\n%s" % [
		item["display_name"], value_text, int(item["inventory_size"]), prompt
	]


func handle_recycler_interaction(aimed_target: Node, delta: float) -> void:
	if aimed_target != hold_target:
		hold_target = aimed_target
		hold_progress = 0.0

	var recycle_time: float = aimed_target.get("recycle_time")

	if Input.is_action_pressed("interact"):
		hold_progress += delta
	else:
		hold_progress = 0.0

	var progress_percent := (hold_progress / recycle_time) * 100.0
	hud.showui("Hold E to recycle salvage", progress_percent)

	if hold_progress < recycle_time:
		return

	var completed_target := hold_target
	hold_target = null
	hold_progress = 0.0
	hud.hideui()

	completed_target.call("interact", hud)


func handle_replicator_interaction(aimed_target: Node, delta: float) -> void:
	if aimed_target != hold_target:
		hold_target = aimed_target
		hold_progress = 0.0

	var replicate_time: float = aimed_target.get("replicate_time")

	if Input.is_action_pressed("interact"):
		hold_progress += delta
	else:
		hold_progress = 0.0

	var progress_percent := (hold_progress / replicate_time) * 100.0
	hud.showui("Hold E to purchase upgrades", progress_percent)

	if hold_progress < replicate_time:
		return

	var completed_target := hold_target
	hold_target = null
	hold_progress = 0.0
	hud.hideui()

	completed_target.call("interact", hud)


func _on_mouse_sensitivity_changed(new_sensitivity: float) -> void:
	mouse_sensitivity = new_sensitivity


func handle_repair_interaction(target: Node, delta: float) -> void:
	if target.get("repaired"):
		hold_target = null
		hold_progress = 0.0
		hud.showui("Ship already repaired", 0.0)
		return

	if not GameManager.inventory.has(GameManager.ENGINE_CARTRIDGE_ID):
		hold_target = null
		hold_progress = 0.0
		hud.showui("Requires Engine Service Cartridge", 0.0)
		return

	if hold_target != target:
		hold_target = target
		hold_progress = 0.0

	var repair_time := maxf(float(target.get("repair_time")), 0.01)

	if Input.is_action_pressed("interact"):
		hold_progress += delta
	else:
		hold_progress = 0.0

	hud.showui(
		"Hold E to install cartridge",
		minf(hold_progress / repair_time, 1.0) * 100.0
	)

	if hold_progress < repair_time:
		return

	hold_target = null
	hold_progress = 0.0

	if target.call("interact"):
		hud.open_win_menu()
