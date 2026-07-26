extends Node3D

@onready var stopwatch_container: Node3D = $stopwatch/stopwatch_container
@onready var stopwatch_animation: AnimationPlayer = $stopwatch/stopwatch_container/AnimationPlayer
@onready var hand_pivot: Node3D = $stopwatch/stopwatch_container/stopwatch/hand_pivot

@onready var item_container: Node3D = $item_container
@onready var item_slots: Node3D = $item_slots

@onready var item_animation_player: AnimationPlayer = $PlayerItemAnimation
@onready var dracula_animation_player: AnimationPlayer = $DraculaAnimation

var dracula_sabotages: Array = []
var item_slots_occupation: Array[bool] = [false, false, false]

func _ready() -> void:
	EventBus.add_item.connect(add_item)
	EventBus.set_stopwatch.connect(set_timer)
	
	EventBus.player_item_animation.connect(player_item_animation)
	EventBus.dracula_sabotage_animation.connect(dracula_animation)
	EventBus.dracula_take_item.connect(take_item)
	EventBus.remove_item.connect(remove_item)
	
	GameManager.start_game()

func add_item(item: Item) -> void:
	item_container.add_child(item)
	
	for i in item_slots_occupation.size():
		if not item_slots_occupation[i]:
			item_slots_occupation[i] = true
			
			item.item_index = i
			item.global_position = item_slots.get_child(i).global_position
			break

func remove_item(index: int) -> void:
	item_slots_occupation[index] = false

func stopwatch_hover() -> void:
	stopwatch_animation.play("show")

func stopwatch_unhover() -> void:
	stopwatch_animation.play_backwards("show")

func set_timer(time: int) -> void:
	var degrees: float = remap(time, 0, GameManager.DEFAULT_TIME, 0, 265)
	hand_pivot.rotation_degrees.z = degrees

func player_item_animation(item: String) -> void:
	if item == "stake" and not GameManager.can_damage:
		item_animation_player.play("stake_no_damage")
	else:
		item_animation_player.play(item)
	
	await item_animation_player.animation_finished
	EventBus.player_item_animation_ended.emit()

func dracula_animation(sabotage: String) -> void:
	dracula_animation_player.play(sabotage)
	
	await dracula_animation_player.animation_finished
	EventBus.dracula_sabotage_ended.emit()

func take_item() -> void:
	var avail_items: Array[int] = []
	for i in item_slots_occupation.size():
		if item_slots_occupation[i]:
			avail_items.append(i)
	
	if avail_items.size() <= 0:
		return
	EventBus.remove_item.emit(avail_items.pick_random())

func skip_hover() -> void:
	GameManager.ui.set_tooltip("skip turn")

func skip_unhover() -> void:
	GameManager.ui.hide_tooltip()

func skip_input(_camera, event, _event_position, _normal, _shape_idx) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			GameManager.skip_turn()
