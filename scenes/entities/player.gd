extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D

@export var max_look_angle: float = 0.1
@export var look_smoothness: float = 8.0

var base_rotation: Vector3

func _ready() -> void:
	base_rotation = camera.rotation

func _process(delta: float) -> void:
	var viewport_size = get_viewport().get_visible_rect().size
	var mouse_pos = get_viewport().get_mouse_position()

	var offset_x = (mouse_pos.x - viewport_size.x / 2.0) / (viewport_size.x / 2.0)
	var offset_y = (mouse_pos.y - viewport_size.y / 2.0) / (viewport_size.y / 2.0)

	offset_x = clamp(offset_x, -1.0, 1.0)
	offset_y = clamp(offset_y, -1.0, 1.0)

	var target_rotation = base_rotation + Vector3(-offset_y * max_look_angle, -offset_x * max_look_angle, 0.0)

	camera.rotation.x = lerp_angle(camera.rotation.x, target_rotation.x, look_smoothness * delta)
	camera.rotation.y = lerp_angle(camera.rotation.y, target_rotation.y, look_smoothness * delta)
