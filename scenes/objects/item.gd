class_name Item extends Area3D

@onready var animation: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation.play("spawn")

func _process(_delta: float) -> void:
	pass

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if GameManager.state != GameManager.STATES.PLAYER_TURN: return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			animation.play("pickup")

func _on_mouse_entered() -> void:
	if GameManager.state != GameManager.STATES.PLAYER_TURN: return
	animation.play("hover")

func _on_mouse_exited() -> void:
	if GameManager.state != GameManager.STATES.PLAYER_TURN: return
	animation.play_backwards("hover")
