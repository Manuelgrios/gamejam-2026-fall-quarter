extends Node3D

const RING_MIN := Vector3(-2, -INF, -2)
const RING_MAX := Vector3(2, INF, 2)

@export var speed := 3.0

func _physics_process(delta: float) -> void:
	var movement_vec2: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var movement: Vector3 = transform.basis * (Vector3(movement_vec2.x, 0, movement_vec2.y))
	position += movement * speed * delta
	position = position.clamp(RING_MIN, RING_MAX)
