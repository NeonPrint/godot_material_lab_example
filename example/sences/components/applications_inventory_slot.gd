@tool
class_name ApplicationsInventorySlot
extends Control

@export var slot_material: ShaderMaterial:
	set(value):
		slot_material = value
		_apply_material()

@onready var _frame: ColorRect = %Frame

var _mat: ShaderMaterial
var _is_equipped: bool = false
var _hover_tween: Tween
var _equip_tween: Tween


func _ready() -> void:
	_apply_material()
	if not Engine.is_editor_hint():
		if _frame and _frame.material is ShaderMaterial:
			_mat = _frame.material.duplicate() as ShaderMaterial
			_frame.material = _mat
		mouse_entered.connect(_on_hover.bind(true))
		mouse_exited.connect(_on_hover.bind(false))


func _apply_material() -> void:
	if not is_node_ready():
		return
	if _frame and slot_material:
		_frame.material = slot_material


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_is_equipped = not _is_equipped
		_on_equip(_is_equipped)


func _on_hover(is_hovered: bool) -> void:
	if _mat == null:
		return
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween()
	var current := float(_mat.get_shader_parameter("is_hovered"))
	var target := 1.0 if is_hovered else 0.0
	_hover_tween.tween_method(func(v: float) -> void: _mat.set_shader_parameter("is_hovered", v), current, target, 0.15)


func _on_equip(equipped: bool) -> void:
	if _mat == null:
		return
	if _equip_tween:
		_equip_tween.kill()
	_equip_tween = create_tween()
	var current := float(_mat.get_shader_parameter("is_active"))
	var target := 1.0 if equipped else 0.0
	_equip_tween.tween_method(func(v: float) -> void: _mat.set_shader_parameter("is_active", v), current, target, 0.2)
