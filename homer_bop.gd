extends AnimatedSprite3D

@export_range(0.25, 4.0, 0.05) var sway_speed := 1.0

var pulse: Tween
var sway: Tween
var sway_direction := 1.0

@onready var rest_tilt := rotation.z

func toggle_homer(enabled: bool) -> void:
	visible = enabled
	if enabled:
		play()
	else:
		pause()

func bop() -> void:
	if not visible:
		return
	if pulse:
		pulse.kill()
	if sway:
		sway.kill()

	scale = Vector3.ONE * (1.0 + 0.09 * GameSettings.bop)
	pulse = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pulse.tween_property(self, "scale", Vector3.ONE, 0.22)

	var tilt := rest_tilt + sway_direction * 0.09 * GameSettings.bop
	sway_direction = -sway_direction
	sway = create_tween().set_speed_scale(sway_speed)
	sway.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sway.tween_property(self, "rotation:z", tilt, 0.28)
	sway.tween_property(self, "rotation:z", rest_tilt, 0.34)
