extends PanelContainer

const SIZE := 192
const SAVE_PATH := "user://walnut_face.png"
const DEFAULT_FACE = preload("res://assets/menu/man_face.png")

@export var brush: GradientTexture2D
@export var replace_pixels: BlitMaterial

var drawable_texture: DrawableTexture2D
var last_point := Vector2i.ZERO

@export var drawing_canvas: TextureRect
@onready var face: MeshInstance3D = $"../../Roller/Walnut/FaceDecal"

func _ready() -> void:
	drawable_texture = DrawableTexture2D.new()
	drawable_texture.setup(SIZE, SIZE, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT, false)
	drawing_canvas.texture = drawable_texture

	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_texture = drawable_texture
	face.material_override = material
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var saved := Image.load_from_file(SAVE_PATH) if FileAccess.file_exists(SAVE_PATH) else null
	if saved and not saved.is_empty():
		if saved.detect_alpha() == Image.ALPHA_NONE:
			saved.convert(Image.FORMAT_RGBA8)
			for y in saved.get_height():
				for x in saved.get_width():
					var ink := 1.0 - saved.get_pixel(x, y).r
					saved.set_pixel(x, y, Color(0, 0, 0, ink))
		load_face(ImageTexture.create_from_image(saved))
	else:
		reset_face()

func toggle() -> void:
	if visible:
		var image := drawable_texture.get_image()
		if image == null or image.save_png(SAVE_PATH) != OK:
			$Tools/Buttons/SaveStatus.text = "Could not save"
			return
	$Tools/Buttons/SaveStatus.text = "K to save"
	visible = not visible

func draw_on_canvas(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		last_point = Vector2i(event.position)
		paint_at(last_point)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var point := Vector2i(event.position)
		for pixel in Geometry2D.bresenham_line(last_point, point):
			paint_at(pixel)
		last_point = point

func paint_at(pos: Vector2) -> void:
	var brush_size = Vector2i(brush.width, brush.height)
	var top_left = Vector2i(pos - (brush_size / 2.0))
	var rect = Rect2i(top_left, brush_size)
	drawable_texture.blit_rect(rect, brush)

func clear_face() -> void:
	load_face(null)

func reset_face() -> void:
	load_face(DEFAULT_FACE)

func load_face(texture: Texture2D) -> void:
	var color := Color.WHITE if texture else Color.TRANSPARENT
	drawable_texture.blit_rect(Rect2i(0, 0, SIZE, SIZE), texture, color, 0, replace_pixels)
