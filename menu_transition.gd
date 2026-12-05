extends CanvasLayer

const ARENA := preload("res://battle_arena.tscn")

@onready var cover: ColorRect = $Cover
@onready var button: Button = $"../Menu/Play"

func _ready() -> void:
	button.grab_focus()
	var rows := $"../Menu/Options/Rows"
	rows.get_node("Bop").value = GameSettings.bop
	rows.get_node("Bop").value_changed.connect(func(value: float): GameSettings.bop = value)
	for bus in ["Music", "SFX"]:
		var slider: HSlider = rows.get_node(bus)
		var index := AudioServer.get_bus_index(bus)
		slider.value = AudioServer.get_bus_volume_linear(index)
		slider.value_changed.connect(func(value: float): AudioServer.set_bus_volume_linear(index, value))

func play() -> void:
	if cover.visible:
		return
	button.release_focus()
	$Snapshot.show()
	$Black.show()
	cover.show()
	var shatter := create_tween()
	shatter.tween_property(cover.material, "shader_parameter/fall_progress", 1.0, 0.85).from(0.0)
	await shatter.finished
	cover.material = null
	$Snapshot.hide()
	$Black.hide()
	var tree := get_tree()
	reparent(tree.root)
	await RenderingServer.frame_post_draw
	tree.change_scene_to_packed(ARENA)
	await tree.scene_changed
	await RenderingServer.frame_post_draw
	var reveal := create_tween()
	reveal.tween_property(cover, "anchor_top", 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await reveal.finished
	queue_free()
