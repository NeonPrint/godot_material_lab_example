@tool
class_name MaterialLabModularTile
extends PanelContainer

@export_multiline var tile_text: String = "Name on two long lines":
	set(value):
		tile_text = value
		_apply_properties()

@export var tile_width: float = 180.0:
	set(value):
		tile_width = value
		_apply_properties()

@export var tile_height: float = 224.0:
	set(value):
		tile_height = value
		_apply_properties()

@onready var _text_name: Label = %TextName


func _ready() -> void:
	_apply_properties()


func _apply_properties() -> void:
	custom_minimum_size = Vector2(tile_width, tile_height)
	if not is_node_ready():
		return
	if _text_name:
		_text_name.text = tile_text
