extends CanvasLayer

signal player_joined(player: RigidBody3D)

const COOL_FILTER = preload("res://cool_filter.tres")
const GRAYSCALE_FILTER = preload("res://grayscale_filter.tres")

@export var camera_filters: Array[ShaderMaterial] = [COOL_FILTER]

var player_two: RigidBody3D
var filter: ShaderMaterial
var face_editor_was_open := false

@onready var screen_effect = $ScreenEffect
@onready var screen_texture: TextureRect = $ScreenTexture
@onready var debug_menu: PanelContainer = $DebugMenu
@onready var paused_label: Label = $Paused
@onready var right_editor = $RightFaceEditor
@onready var face_editor = $FaceEditor
@onready var camera = $"../Camera3D"

func _ready() -> void:
	face_editor.bind_face($"../Roller/Walnut/FaceDecal")
	var choices: OptionButton = $DebugMenu/Options/Filter
	choices.add_item("Off")
	for effect in camera_filters:
		choices.add_item(effect.resource_name)
	filter = screen_effect.effect_material
	choices.selected = camera_filters.find(filter) + 1

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_viewport().gui_get_focus_owner() is LineEdit:
			return
		get_tree().paused = not get_tree().paused
		update_pause_menu()
	elif get_tree().paused:
		return
	elif player_two == null and is_join_key(event):
		spawn_player_two()
	elif event.is_action_pressed("debug_menu"):
		debug_menu.visible = not debug_menu.visible
	elif event.is_action_pressed("edit_face"):
		if not face_editor.visible or save_faces():
			face_editor.visible = not face_editor.visible
			right_editor.visible = face_editor.visible
	else:
		return
	get_viewport().set_input_as_handled()

func save_faces() -> bool:
	var left_saved: bool = face_editor.save_face()
	var right_saved: bool = right_editor.save_face()
	return left_saved and right_saved

func spawn_player_two() -> void:
	var player_one = $"../Roller"
	player_two = player_one.duplicate()
	player_two.name = "PlayerTwo"
	player_two.set("second_player", true)
	var spawn_x := 1.65 if player_one.position.x <= 0 else -1.65
	player_two.transform = Transform3D(Basis.IDENTITY, Vector3(spawn_x, 0.885, 0))
	player_two.linear_velocity = Vector3.ZERO
	player_two.angular_velocity = Vector3.ZERO
	player_one.add_sibling(player_two)
	right_editor.bind_face(player_two.get_node("Walnut/FaceDecal"))
	player_joined.emit(player_two)

func is_join_key(event: InputEvent) -> bool:
	for action in ["p2_left", "p2_right", "p2_forward", "p2_back"]:
		if event.is_action_pressed(action):
			return true
	return false

func update_pause_menu() -> void:
	var paused := get_tree().paused
	paused_label.visible = paused
	debug_menu.hide()

	if paused:
		face_editor_was_open = face_editor.visible
		face_editor.hide()
		right_editor.hide()
		screen_texture.hide()
		filter = screen_effect.effect_material
		screen_effect.effect_material = GRAYSCALE_FILTER
	else:
		face_editor.visible = face_editor_was_open
		right_editor.visible = face_editor_was_open
		screen_texture.visible = $DebugMenu/Options/Texture.button_pressed
		screen_effect.effect_material = filter

func select_filter(index: int) -> void:
	if index == 0:
		filter = null
	else:
		filter = camera_filters[index - 1]
	screen_effect.effect_material = filter

func toggle_bop(enabled: bool) -> void:
	camera.bop_enabled = enabled
