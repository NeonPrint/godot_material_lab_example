@tool
class_name MaterialLabSectionButton
extends Button

signal tab_button_clicked(tab_index: int)

const PILL_RADIUS := 28

@export var button_name: String = "SECTION":
	set(value):
		button_name = value
		_apply_properties()

@export var tab_index: int = 0

@export var is_tab_active: bool = false:
	set(value):
		is_tab_active = value
		_apply_style()

@export var active_color: Color = Color(0.14117648, 0.1764706, 0.2627451, 1.0):
	set(value):
		active_color = value
		_apply_style()

@export var inactive_color: Color = Color(0.28627452, 0.61960787, 0.9490196, 1.0):
	set(value):
		inactive_color = value
		_apply_style()

@export var hover_color: Color = Color(0.0, 0.88235295, 1.0, 1.0):
	set(value):
		hover_color = value
		_apply_style()

@onready var _label: Label = %ButtonText

var _hover_tween: Tween
var _style_normal: StyleBoxFlat
var _style_hover: StyleBoxFlat
var _style_pressed: StyleBoxFlat
var _style_focus: StyleBoxEmpty


func _ready() -> void:
	_ensure_styles()
	_apply_properties()
	_apply_style()
	if not Engine.is_editor_hint():
		pressed.connect(_on_pressed)
		mouse_entered.connect(_on_hovered)
		mouse_exited.connect(_on_unhovered)


func set_is_active(active: bool) -> void:
	is_tab_active = active


func _ensure_styles() -> void:
	if _style_normal != null:
		return
	_style_normal = _make_pill_style(inactive_color)
	_style_hover = _make_pill_style(hover_color)
	_style_pressed = _make_pill_style(active_color)
	_style_focus = StyleBoxEmpty.new()
	add_theme_stylebox_override("normal", _style_normal)
	add_theme_stylebox_override("hover", _style_hover)
	add_theme_stylebox_override("pressed", _style_pressed)
	add_theme_stylebox_override("focus", _style_focus)


func _make_pill_style(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left = PILL_RADIUS
	sb.corner_radius_top_right = PILL_RADIUS
	sb.corner_radius_bottom_right = PILL_RADIUS
	sb.corner_radius_bottom_left = PILL_RADIUS
	sb.content_margin_left = 16.0
	sb.content_margin_top = 0.0
	sb.content_margin_right = 16.0
	sb.content_margin_bottom = 0.0
	return sb


func _apply_properties() -> void:
	if not is_node_ready():
		return
	if _label:
		_label.text = button_name


func _apply_style() -> void:
	if not is_node_ready():
		return
	_ensure_styles()
	if is_tab_active:
		_style_normal.bg_color = active_color
		_style_hover.bg_color = active_color.lerp(hover_color, 0.12)
		_style_pressed.bg_color = active_color
	else:
		_style_normal.bg_color = inactive_color
		_style_hover.bg_color = hover_color
		_style_pressed.bg_color = active_color


func _on_pressed() -> void:
	tab_button_clicked.emit(tab_index)


func _on_hovered() -> void:
	if _label == null:
		return
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(_label, "position:y", -4.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(_label, "position:y", -2.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_unhovered() -> void:
	if _label == null:
		return
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(_label, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
