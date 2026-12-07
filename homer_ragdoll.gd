extends Node3D

const TORSO_HEIGHT := 0.87
const TOUCH_DISTANCE := 0.72

@onready var home := global_position
@onready var skeleton: Skeleton3D = $Model/homer/Skeleton3D
@onready var simulator: PhysicalBoneSimulator3D = skeleton.get_node("Ragdoll")
@onready var torso: PhysicalBone3D = simulator.get_node("Character_Root")

var hiding_spot := Vector3.ZERO

func set_hiding_spot(gif: AnimatedSprite3D, camera: Camera3D) -> void:
	var behind_gif := gif.global_position - camera.global_basis.z * 1.6
	hiding_spot = behind_gif - Vector3.UP * TORSO_HEIGHT
	hide_under_gif()

func emerge() -> void:
	show()
	simulator.physical_bones_start_simulation()
	torso.apply_central_impulse(Vector3(0.45, 0.0, 0.75))
	torso.apply_impulse(Vector3(0, 0, 0.65), Vector3.UP * 0.24)

func approach(walnut: RigidBody3D) -> void:
	flail()
	var start := torso.global_position
	var side := start - walnut.global_position
	side.y = 0.0
	side = side.normalized() * TOUCH_DISTANCE
	var follow := func(weight: float) -> void:
		var touch := walnut.global_position + side - Vector3.UP * 0.25
		carry_ragdoll(arc_position(start, touch, weight))
	var travel := travel_tween()
	travel.tween_method(follow, 0.0, 1.0, 1.1)
	await travel.finished

func retreat() -> void:
	flail()
	var start := torso.global_position
	var behind_gif := hiding_spot + Vector3.UP * TORSO_HEIGHT
	var go_home := func(weight: float) -> void:
		carry_ragdoll(arc_position(start, behind_gif, weight))
	var travel := travel_tween()
	travel.tween_method(go_home, 0.0, 1.0, 1.05)
	travel.tween_method(carry_ragdoll, behind_gif, behind_gif, 0.18)
	travel.tween_callback(hide_under_gif)

func travel_tween() -> Tween:
	var travel := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	travel.set_speed_scale(0.8)
	travel.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return travel

func arc_position(start: Vector3, end: Vector3, weight: float) -> Vector3:
	var lift := minf(start.distance_to(end) * 0.2, 2.4)
	return start.lerp(end, weight) + Vector3.UP * sin(PI * weight) * lift

func flail() -> void:
	torso.apply_impulse(Vector3(0.0, 0.2, 1.2), Vector3.UP * 0.28)
	var left: PhysicalBone3D = simulator.get_node("Elbow_L")
	var right: PhysicalBone3D = simulator.get_node("Elbow_R")
	left.apply_central_impulse(Vector3(0.0, 1.2, 0.4))
	right.apply_central_impulse(Vector3(0.0, -0.7, -0.5))

func carry_ragdoll(target: Vector3) -> void:
	var shift := target - torso.global_position
	global_position = Vector3(target.x, home.y, target.z)
	for body: PhysicalBone3D in simulator.get_children():
		body.global_position += shift

func hide_under_gif() -> void:
	hide()
	simulator.physical_bones_stop_simulation()
	skeleton.reset_bone_poses()
	for body in simulator.get_children():
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
	global_position = hiding_spot
