@tool
class_name ApplicationsButtonStylized
extends Control

const COLOR_DEFAULT := Color(0.985, 1.0, 0.0, 1.0)
const COLOR_HOVERED := Color(0.0, 0.0, 0.0, 1.0)
const OFFSET_DEFAULT := Vector2(0.0, -2.0)
const OFFSET_HOVERED := Vector2(8.0, -5.0)
const ROT_DEFAULT_DEG := -3.0
const ROT_HOVERED_DEG := -5.25

@export var button_text: String = "Click me!":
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
		_set_hover_state(0.0)


func _apply_properties() -> void:
	if not is_node_ready():
		return
	if _label:
		_label.text = button_text


func _on_hover(is_hovered: bool) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	var target := 1.0 if is_hovered else 0.0
	var current := float(_mat.get_shader_parameter("hovered")) if _mat else 0.0
	_tween.tween_method(_set_hover_state, current, target, 0.2)


func _set_hover_state(t: float) -> void:
	if _mat:
		_mat.set_shader_parameter("hovered", t)
	if _label:
		_label.add_theme_color_override("font_color", COLOR_DEFAULT.lerp(COLOR_HOVERED, t))
		_label.pivot_offset = _label.size * 0.5
		_label.rotation_degrees = lerpf(ROT_DEFAULT_DEG, ROT_HOVERED_DEG, t)
		_label.position = OFFSET_DEFAULT.lerp(OFFSET_HOVERED, t)
