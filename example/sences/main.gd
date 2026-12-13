@tool
class_name MaterialLabMain
extends Control

@export_range(0, 8, 1) var active_tab_index: int = 0:
	set(value):
		active_tab_index = clampi(value, 0, 8)
		_apply_active_tab()

@onready var _tabs_box: HBoxContainer = %HorizontalBoxTabs
@onready var _pages_container: Control = %Pages

var _tab_buttons: Array[MaterialLabSectionButton] = []


func _ready() -> void:
	_collect_tabs()
	_prepare_embedded_pages()
	_apply_active_tab()


func select_tab(index: int) -> void:
	active_tab_index = index


func _collect_tabs() -> void:
	_tab_buttons.clear()
	if _tabs_box == null:
		return
	for child in _tabs_box.get_children():
		if child is MaterialLabSectionButton:
			var btn := child as MaterialLabSectionButton
			_tab_buttons.append(btn)
			if not Engine.is_editor_hint():
				if not btn.tab_button_clicked.is_connected(_on_tab_button_clicked):
					btn.tab_button_clicked.connect(_on_tab_button_clicked)


func _prepare_embedded_pages() -> void:
	if _pages_container == null:
		return
	for child in _pages_container.get_children():
		if not (child is Control):
			continue
		var bg := child.get_node_or_null("Background")
		if bg is CanvasItem:
			(bg as CanvasItem).visible = false
		var page_margin := child.get_node_or_null("PageMargin")
		if page_margin is MarginContainer:
			var pm := page_margin as MarginContainer
			pm.add_theme_constant_override("margin_left", 0)
			pm.add_theme_constant_override("margin_top", 0)
			pm.add_theme_constant_override("margin_right", 0)
			pm.add_theme_constant_override("margin_bottom", 0)


func _on_tab_button_clicked(index: int) -> void:
	select_tab(index)


func _apply_active_tab() -> void:
	if not is_node_ready():
		return
	if _tab_buttons.is_empty():
		_collect_tabs()
	for btn in _tab_buttons:
		btn.set_is_active(btn.tab_index == active_tab_index)
	if _pages_container != null:
		var count := _pages_container.get_child_count()
		for i in range(count):
			var page := _pages_container.get_child(i)
			if page is CanvasItem:
				(page as CanvasItem).visible = (i == active_tab_index)
