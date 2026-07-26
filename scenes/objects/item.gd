class_name Item extends Area3D

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var blind_sprite: Sprite3D = $blind
@onready var model_container: Node3D = $model_container

var item_index: int = -1
var item_name: String = ""

var spawned: bool = false
var used: bool = false

func _ready() -> void:
	animation.play("spawn")
	await animation.animation_finished
	spawned = true
	
	EventBus.player_blinded.connect(func() -> void: 
		blind_sprite.show()
		model_container.hide()
	)
	EventBus.player_unblind.connect(func() -> void: 
		blind_sprite.hide()
		model_container.show()
	)

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if GameManager.state != GameManager.STATES.PLAYER_TURN: return
	if not spawned: return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			blind_sprite.hide()
			model_container.show()
			
			used = true
			animation.play("pickup")
			GameManager.ui.hide_tooltip()
			await animation.animation_finished
			GameManager.use_item(item_name, item_index)
			queue_free()

func _on_mouse_entered() -> void:
	if GameManager.state != GameManager.STATES.PLAYER_TURN or used: return
	if not spawned: return
	
	animation.play("hover")
	GameManager.ui.set_tooltip(Lang.TOOLTIPS[item_name])

func _on_mouse_exited() -> void:
	if GameManager.state != GameManager.STATES.PLAYER_TURN or used: return
	if not spawned: return
	animation.play_backwards("hover")
	GameManager.ui.hide_tooltip()
