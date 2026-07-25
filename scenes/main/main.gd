extends Node3D

@onready var item_container: Node3D = $item_container
@onready var item_slots: Node3D = $item_slots

var item_slots_occupation: Array[bool] = [false, false, false]

func _ready() -> void:
	EventBus.add_item.connect(add_item)
	
	GameManager.spawn_item("stake")
	GameManager.spawn_item("stake")
	GameManager.spawn_item("stake")
	
func add_item(item: Item) -> void:
	item_container.add_child(item)
	
	for i in item_slots_occupation.size():
		if not item_slots_occupation[i]:
			item_slots_occupation[i] = true
			item.global_position = item_slots.get_child(i).global_position
			
			break
