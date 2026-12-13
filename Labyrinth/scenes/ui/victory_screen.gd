extends CanvasLayer


func _ready() -> void:
	layer = 10

	var background := ColorRect.new()
	background.color = Color(0.04, 0.07, 0.05, 0.76)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(400, 270)
	panel.add_theme_stylebox_override("panel", _make_panel_style())
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)

	var eyebrow := _make_label("ЛАБИРИНТ ПРОЙДЕН", 12, Color(0.91, 0.83, 0.48))
	content.add_child(eyebrow)

	var title := _make_label("Победа!", 32, Color(0.97, 0.96, 0.84))
	content.add_child(title)

	var description := _make_label("Ты нашёл выход из лабиринта.", 16, Color(0.82, 0.88, 0.77))
	content.add_child(description)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 4
	content.add_child(spacer)

	var retry_button := _make_button("Новый лабиринт", true)
	retry_button.pressed.connect(_on_retry_pressed)
	content.add_child(retry_button)

	var meadow_button := _make_button("Вернуться на луг", false)
	meadow_button.pressed.connect(_on_meadow_pressed)
	content.add_child(meadow_button)
	retry_button.grab_focus()


func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.2, 0.15, 0.98)
	style.border_color = Color(0.68, 0.78, 0.42, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 28
	style.content_margin_top = 24
	style.content_margin_right = 28
	style.content_margin_bottom = 24
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 12
	return style


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 42)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color(0.97, 0.96, 0.84))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.34, 0.46, 0.24) if primary else Color(0.21, 0.31, 0.24)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.43, 0.56, 0.29) if primary else Color(0.28, 0.4, 0.3)
	button.add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.27, 0.38, 0.19) if primary else Color(0.16, 0.25, 0.19)
	button.add_theme_stylebox_override("pressed", pressed)
	return button


func _on_retry_pressed() -> void:
	GameWorld._load_level("randomforest")
	_restore_player()
	queue_free()


func _on_meadow_pressed() -> void:
	GameWorld._load_level("meadow")
	_restore_player()
	queue_free()


func _restore_player() -> void:
	if GameWorld.player:
		GameWorld.player.velocity = Vector2.ZERO
		GameWorld.player.set_physics_process(true)
