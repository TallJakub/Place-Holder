class_name MenuSlider
extends Control
# Volume slider in the menu style: an entry (outline / filled when selected) with
# the label and the percentage on top and a bar below. Left/Right or the mouse
# change the value (0..1).

signal value_changed(value: float)

const INK := Color(0.078, 0.02, 0.0)
const HIGHLIGHT := Color(1.0, 0.627, 0.122)
const FONT_SIZE := 12
const CAP_HEIGHT := 0.7
const SLANT_RATIO := 0.363     # same slant as MenuItem (9.8 / 27)
const TEXT_X := 12.0
const STEP := 0.05

var text := ""
var font: Font
var value := 0.5
var dragging := false

func set_value(new_value: float) -> void:
	new_value = clampf(snappedf(new_value, STEP), 0.0, 1.0)
	if is_equal_approx(new_value, value):
		return
	value = new_value
	queue_redraw()
	value_changed.emit(value)

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(grab_focus)

func _track() -> Rect2:
	var slant := size.y * SLANT_RATIO
	return Rect2(TEXT_X, size.y - 13.0, size.x - slant - 10.0 - TEXT_X, 5.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if event.pressed:
			_set_from_mouse(event.position.x)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		_set_from_mouse(event.position.x)
		accept_event()
	elif event.is_action_pressed("ui_left", true):
		set_value(value - STEP)
		accept_event()
	elif event.is_action_pressed("ui_right", true):
		set_value(value + STEP)
		accept_event()

func _set_from_mouse(x: float) -> void:
	var track := _track()
	set_value((x - track.position.x) / track.size.x)

func _draw() -> void:
	var w := size.x
	var h := size.y
	var slant := h * SLANT_RATIO
	var selected := has_focus()
	var color := HIGHLIGHT if selected else INK
	if selected:
		draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w - slant, h), Vector2(0, h)]), INK)
	else:
		draw_line(Vector2(0, 0.5), Vector2(w, 0.5), INK, 1.0)
		draw_line(Vector2(0.5, 0), Vector2(0.5, h), INK, 1.0)
		draw_line(Vector2(0, h - 0.5), Vector2(w - slant, h - 0.5), INK, 1.0)

	var baseline := roundf(15.0 + FONT_SIZE * CAP_HEIGHT / 2.0)
	var track := _track()
	draw_string(font, Vector2(TEXT_X, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)
	draw_string(font, Vector2(TEXT_X, baseline), "%d%%" % roundi(value * 100.0),
			HORIZONTAL_ALIGNMENT_RIGHT, track.size.x, FONT_SIZE, color)
	draw_rect(Rect2(track.position + Vector2(0.5, 0.5), track.size - Vector2(1, 1)), color, false, 1.0)
	draw_rect(Rect2(track.position, Vector2(track.size.x * value, track.size.y)), color)
