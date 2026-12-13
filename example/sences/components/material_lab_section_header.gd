@tool
class_name MaterialLabSectionHeader
extends PanelContainer

@export var title_text: String = "SECTION":
	set(value):
		title_text = value
		_apply_properties()

@onready var _title: Label = %Title


func _ready() -> void:
	_apply_properties()


func _apply_properties() -> void:
	if not is_node_ready():
		return
	if _title:
		_title.text = title_text
