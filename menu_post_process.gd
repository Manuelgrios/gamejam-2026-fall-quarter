@tool
extends ColorRect

@export var effect_material: ShaderMaterial:
	set(value):
		effect_material = value
		material = value
		visible = value != null and value.shader != null
