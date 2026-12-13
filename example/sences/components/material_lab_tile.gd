@tool
class_name MaterialLabTile
extends PanelContainer

@export_multiline var effect_name: String = "Name on two long lines":
	set(value):
		effect_name = value
		_apply_properties()

@export var effect_material: Material:
	set(value):
		effect_material = value
		_apply_properties()

@onready var _image_effect: ColorRect = %ImageEffect
@onready var _text_name: Label = %TextName


func _ready() -> void:
	_apply_properties()


func _apply_properties() -> void:
	if not is_node_ready():
		return
	if _text_name:
		_text_name.text = effect_name
	if _image_effect:
		_image_effect.material = effect_material
