extends RigidBody3D

const MOVE_FORCE = 20.0
const MOVE_TORQUE = 5.0

var balance := 0.0
var wobble_angle := 0.0
var look_direction := Vector3.ZERO

@export var wobble_strength := 3.4
@export var steering_strength := 5.0
@export var straight_line_boost := 0.28

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var velocity := Vector2(state.linear_velocity.x, state.linear_velocity.z)
	var speed := velocity.length()
	var forward := velocity.normalized()
	var side := Vector2(-forward.y, forward.x)
	var risk := smoothstep(1.1, 3.8, speed)

	wobble_angle += state.step * speed * 1.7
	update_balance(input.dot(side), risk, state.step)

	var forward_input := maxf(input.dot(forward), 0.0)
	var boost := forward_input * risk * straight_line_boost
	var drift := side * balance * risk * 0.65
	var drag := 0.04 + absf(balance) * risk * 0.095
	if input.is_zero_approx():
		drag += 0.16

	var wishdir := input * (0.32 + boost) + drift - velocity * drag

	var force_vector := (Vector3(wishdir.x, 0, wishdir.y) * MOVE_FORCE).rotated(Vector3.UP, look_direction.y)
	apply_central_force(force_vector)
	var torque_vector := (Vector3(wishdir.y, 0, -wishdir.x) * MOVE_TORQUE).rotated(Vector3.UP, look_direction.y)
	apply_torque(torque_vector)

func update_balance(side_input: float, risk: float, delta: float) -> void:
	var wobble := sin(wobble_angle) * wobble_strength
	var lean := balance * 1.4
	var steering := side_input * steering_strength
	balance += (wobble + lean + steering) * risk * delta
	var recovery := (1.0 - risk) * 3.0
	balance = move_toward(balance, 0.0, recovery * delta)
	balance = clampf(balance, -1.0, 1.0)
