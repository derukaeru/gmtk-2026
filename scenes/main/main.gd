extends Node3D

@onready var stopwatch_container: Node3D = $stopwatch_container
@onready var stopwatch_animation: AnimationPlayer = $stopwatch_container/AnimationPlayer
@onready var hand_pivot: Node3D = $stopwatch_container/stopwatch/hand_pivot

@onready var item_container: Node3D = $item_container
@onready var item_slots: Node3D = $item_slots

var dracula_sabotages: Array = []
var item_slots_occupation: Array[bool] = [false, false, false]

func _ready() -> void:
	EventBus.add_item.connect(add_item)
	GameManager.spawn_item_hand()

func add_item(item: Item) -> void:
	item_container.add_child(item)
	
	for i in item_slots_occupation.size():
		if not item_slots_occupation[i]:
			item_slots_occupation[i] = true
			item.global_position = item_slots.get_child(i).global_position
			break

func stopwatch_hover() -> void:
	stopwatch_animation.play("show")

func stopwatch_unhover() -> void:
	stopwatch_animation.play_backwards("show")

func set_timer(time: float) -> void:
	pass
