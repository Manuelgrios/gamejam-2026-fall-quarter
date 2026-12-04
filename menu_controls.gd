extends CanvasLayer

const COOL_FILTER = preload("res://cool_filter.tres")
const GRAYSCALE_FILTER = preload("res://grayscale_filter.tres")

@export var camera_filters: Array[ShaderMaterial] = [COOL_FILTER]

var filter: ShaderMaterial
var face_editor_was_open := false

@onready var screen_effect = $ScreenEffect
@onready var screen_texture: TextureRect = $ScreenTexture
@onready var debug_menu: PanelContainer = $DebugMenu
@onready var paused_label: Label = $Paused
@onready var face_editor = $FaceEditor
@onready var camera = $"../Camera3D"

func _ready() -> void:
	var choices: OptionButton = $DebugMenu/Options/Filter
	choices.add_item("Off")
	for effect in camera_filters:
		choices.add_item(effect.resource_name)
	filter = screen_effect.effect_material
	choices.selected = camera_filters.find(filter) + 1

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		update_pause_menu()
	elif get_tree().paused:
		return
	elif event.is_action_pressed("debug_menu"):
		debug_menu.visible = not debug_menu.visible
	elif event.is_action_pressed("edit_face"):
		face_editor.toggle()
	else:
		return
	get_viewport().set_input_as_handled()

func update_pause_menu() -> void:
	var paused := get_tree().paused
	paused_label.visible = paused
	debug_menu.hide()

	if paused:
		face_editor_was_open = face_editor.visible
		face_editor.hide()
		screen_texture.hide()
		filter = screen_effect.effect_material
		screen_effect.effect_material = GRAYSCALE_FILTER
	else:
		face_editor.visible = face_editor_was_open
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
