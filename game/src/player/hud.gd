extends CanvasLayer

const STORM_CLOCK = preload("res://src/game/storm_clock.gd")

var storm_clock = STORM_CLOCK.new()

@onready var interaction_label = $InteractionUI/InteractionLabel
@onready var dismantle_progress_bar = $InteractionUI/DismantleProgress
@onready var interaction_ui = $InteractionUI
@onready var credits_label = $TopHud/CreditsLabel
@onready var capacity_label = $TopHud/CapacityLabel

@onready var recycler_menu = $RecyclerMenu
@onready var replicator_menu = $ReplicatorMenu
@onready var pause_menu = $PauseMenu
@onready var tutorial_popup = $TutorialPopup
@onready var win_menu = $WinMenu

func _ready() -> void:
	add_child(storm_clock)
	storm_clock.setup($TopHud)
	storm_clock.expired.connect(hideui)
	pause_menu.tutorial_requested.connect(_open_tutorial_from_pause)
	tutorial_popup.closed.connect(_on_tutorial_closed)

	call_deferred("_open_initial_tutorial")
	hideui()

	update_inventory(GameManager.inventory_used, GameManager.inventory_capacity)
	update_credits(GameManager.credits)

	GameManager.inventory_changed.connect(update_inventory)
	GameManager.credits_changed.connect(update_credits)


func showui(message: String, progress: float) -> void:
	interaction_ui.show()
	interaction_label.text = message
	dismantle_progress_bar.value = progress


func hideui() -> void:
	interaction_ui.hide()
	dismantle_progress_bar.value = 0.0


func update_inventory(used: int, capacity: int) -> void:
	capacity_label.text = "Salvage: %d / %d" % [used, capacity]


func update_credits(current_credits: int) -> void:
	credits_label.text = "C: %d" % current_credits


func open_recycler_menu(animation: AnimationPlayer = null) -> void:
	hideui()
	recycler_menu.open_menu(animation)


func open_replicator_menu(animation: AnimationPlayer = null) -> void:
	hideui()
	replicator_menu.open_menu(animation)


func toggle_pause_menu() -> void:
	if recycler_menu.visible or replicator_menu.visible:
		return

	if pause_menu.visible:
		pause_menu.close_menu()
	else:
		hideui()
		pause_menu.open_menu()


func is_menu_open() -> bool:
	return (
		recycler_menu.visible
		or replicator_menu.visible
		or pause_menu.visible
		or tutorial_popup.visible
		or win_menu.visible
	)

func _open_initial_tutorial() -> void:
	tutorial_popup.open(false)


func _open_tutorial_from_pause() -> void:
	pause_menu.hide_for_tutorial()
	tutorial_popup.open(true)


func _on_tutorial_closed(return_to_pause_menu: bool) -> void:
	if return_to_pause_menu:
		pause_menu.reopen_after_tutorial()
	else:
		storm_clock.start()

func open_win_menu() -> void:
	if storm_clock.lost:
		return

	storm_clock.stop_for_win()
	hideui()
	win_menu.open_menu()
