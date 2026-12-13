@tool
class_name ApplicationsButtonMinimal
extends Control

@export var button_text: String = "Click me":
	set(value):
		button_text = value
		_apply_properties()

@onready var _bg: ColorRect = %ButtonBackground
@onready var _label: Label = %ButtonLabel

var _mat: ShaderMaterial
var _tween: Tween


func _ready() -> void:
	_apply_properties()
	if not Engine.is_editor_hint():
		if _bg and _bg.material is ShaderMaterial:
			_mat = _bg.material.duplicate() as ShaderMaterial
			_bg.material = _mat
		mouse_entered.connect(_on_hover.bind(true))
		mouse_exited.connect(_on_hover.bind(false))


func _apply_properties() -> void:
	if not is_node_ready():
		return
	if _label:
		_label.text = button_text


func _on_hover(is_hovered: bool) -> void:
	if _mat == null:
		return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	var cur_hover := float(_mat.get_shader_parameter("is_hovered"))
	var cur_vig := float(_mat.get_shader_parameter("vignette_size"))
	var target_hover := 1.0 if is_hovered else 0.0
	var target_vig := 0.6 if is_hovered else 0.0
	_tween.tween_method(func(v: float) -> void: _mat.set_shader_parameter("is_hovered", v), cur_hover, target_hover, 0.2)
	_tween.tween_method(func(v: float) -> void: _mat.set_shader_parameter("vignette_size", v), cur_vig, target_vig, 0.1)
