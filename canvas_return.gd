extends CanvasLayer

@onready var controls = $"../PostProcess"
@onready var cover: ColorRect = $Cover

func _ready() -> void:
	controls.face_editor.visibility_changed.connect(update_button)
	$MainMenu.pressed.connect(return_to_menu)

func update_button() -> void:
	$MainMenu.visible = controls.face_editor.visible and not cover.visible

func return_to_menu() -> void:
	if cover.visible or not controls.save_faces():
		return
	var tree := get_tree()
	cover.show()
	$MainMenu.hide()
	reparent(tree.root)
	tree.root.set_disable_input(true)
	var rise := create_tween()
	rise.tween_property(cover, "anchor_top", 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await rise.finished
	await RenderingServer.frame_post_draw
	tree.change_scene_to_file("res://main_menu.tscn")
	await tree.scene_changed
	await RenderingServer.frame_post_draw
	var fade := create_tween()
	fade.tween_property(cover, "modulate:a", 0.0, 0.4)
	await fade.finished
	tree.root.set_disable_input(false)
	queue_free()
