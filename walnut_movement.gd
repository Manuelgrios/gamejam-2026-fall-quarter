extends RigidBody3D

const MOVE_FORCE = 20.0
const MOVE_TORQUE = 5.0

var hits_taken := 0
var spin := 0.0
var turn_sum := 0.0
var previous_input := Vector2.ZERO
var turn_idle := 0.0
var hit_lock := 0.0
var brake_on_hit := false

var second_player := false
var balance := 0.0
var wobble_angle := 0.0
var look_direction := Vector3.ZERO

@export var wobble_strength := 3.4
@export var steering_strength := 5.0
@export var straight_line_boost := 0.28

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if second_player:
		input = Input.get_vector("p2_left", "p2_right", "p2_forward", "p2_back")
	if brake_on_hit:
		var slowed := Vector2(state.linear_velocity.x, state.linear_velocity.z).limit_length(2.0)
		state.linear_velocity = Vector3(slowed.x, state.linear_velocity.y, slowed.y)
		state.angular_velocity.y = 0.0
		brake_on_hit = false
	update_spin(input, state.step)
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

	var drive := (forward + input * 0.8).normalized() if speed > 1.0 else input
	if speed < 14.0:
		wishdir += drive * absf(spin) * 2.8
	if not is_zero_approx(spin):
		state.angular_velocity.y = move_toward(state.angular_velocity.y, spin * 30.0, state.step * 85.0)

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

func update_spin(input: Vector2, delta: float) -> void:
	hit_lock = maxf(0.0, hit_lock - delta)
	if hit_lock > 0.0:
		return
	turn_idle += delta
	if turn_idle > 0.35:
		previous_input = Vector2.ZERO
		turn_sum = 0.0
		spin = move_toward(spin, 0.0, delta * 0.6)
	if input.is_zero_approx() or input == previous_input:
		return
	var angle := previous_input.angle_to(input) if not previous_input.is_zero_approx() else 0.0
	previous_input = input
	turn_idle = 0.0
	if absf(angle) > PI * 0.55:
		turn_sum = 0.0
		return
	if angle * turn_sum < 0.0:
		turn_sum = 0.0
	turn_sum += angle
	if absf(turn_sum) >= TAU - 0.01:
		spin = clampf(spin + signf(turn_sum) * 0.5, -1.0, 1.0)
		turn_sum = 0.0

func cancel_spin(lock_time: float) -> void:
	spin = 0.0
	turn_sum = 0.0
	turn_idle = 0.0
	previous_input = Vector2.ZERO
	hit_lock = lock_time
	brake_on_hit = true
