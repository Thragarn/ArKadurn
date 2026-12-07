extends CheckButton

@export_group("Switch")
@export var switch_size: Vector2 = Vector2(40, 20)
@export var switch_offset: Vector2 = Vector2.ZERO        ## Nudge the switch if it's misaligned
@export var track_texture: Texture2D                     ## Optional; empty = rounded shape
@export var knob_texture: Texture2D                      ## Optional; empty = circle
@export var track_off_color: Color = Color(0.3, 0.3, 0.3)
@export var track_on_color: Color = Color(0.85, 0.65, 0.3)
@export var knob_color: Color = Color(0.95, 0.95, 0.95)
@export var knob_padding: float = 2.0

@export_group("Animation")
@export var slide_duration: float = 0.18
@export var transition: Tween.TransitionType = Tween.TRANS_CUBIC
@export var easing: Tween.EaseType = Tween.EASE_OUT

@export_group("Tooltip")
@export var tooltip_max_width: float = 250.0
@export var tooltip_margin_left: int = 8
@export var tooltip_margin_top: int = 3
@export var tooltip_margin_right: int = 0
@export var tooltip_margin_bottom: int = 3

var _progress: float = 0.0   # 0 = off, 1 = on
var _tween: Tween
var _track_style := StyleBoxFlat.new()

func _ready() -> void:
	# Replace the built-in switch images with transparent ones of the same size,
	# so the button keeps its layout but we draw the switch ourselves.
	var img := Image.create_empty(int(switch_size.x), int(switch_size.y), false, Image.FORMAT_RGBA8)
	var blank := ImageTexture.create_from_image(img)
	for icon_name in ["checked", "unchecked", "checked_disabled", "unchecked_disabled",
			"checked_mirrored", "unchecked_mirrored", "checked_disabled_mirrored", "unchecked_disabled_mirrored"]:
		add_theme_icon_override(icon_name, blank)

	_track_style.set_corner_radius_all(int(switch_size.y / 2))
	_progress = 1.0 if button_pressed else 0.0
	toggled.connect(_on_toggled)


func _on_toggled(is_on: bool) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(transition).set_ease(easing)
	_tween.tween_method(_set_progress, _progress, 1.0 if is_on else 0.0, slide_duration)


func _set_progress(value: float) -> void:
	_progress = value
	queue_redraw()


func _draw() -> void:
	var right_margin := get_theme_stylebox("normal").content_margin_right
	var rect := Rect2(
		Vector2(size.x - switch_size.x - max(right_margin, 0.0), (size.y - switch_size.y) / 2.0) + switch_offset,
		switch_size)

	# Track
	var track_color := track_off_color.lerp(track_on_color, _progress)
	if track_texture:
		draw_texture_rect(track_texture, rect, false, track_color)
	else:
		_track_style.bg_color = track_color
		draw_style_box(_track_style, rect)

	# Knob
	var d := switch_size.y - knob_padding * 2.0
	var x := lerpf(rect.position.x + knob_padding, rect.end.x - knob_padding - d, _progress)
	var knob_rect := Rect2(x, rect.position.y + knob_padding, d, d)
	if knob_texture:
		draw_texture_rect(knob_texture, knob_rect, false, knob_color)
	else:
		draw_circle(knob_rect.get_center(), d / 2.0, knob_color, true, -1.0, true)


func _make_custom_tooltip(for_text: String) -> Object:
	var label := Label.new()
	label.text = for_text
	label.theme_type_variation = "TooltipLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(tooltip_max_width, 0)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", tooltip_margin_left)
	margin.add_theme_constant_override("margin_top", tooltip_margin_top)
	margin.add_theme_constant_override("margin_right", tooltip_margin_right)
	margin.add_theme_constant_override("margin_bottom", tooltip_margin_bottom)
	margin.add_child(label)

	var panel := PanelContainer.new()
	panel.theme_type_variation = "TooltipPanel"
	panel.add_child(margin)
	return panel
