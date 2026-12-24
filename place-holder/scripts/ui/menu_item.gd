class_name MenuItem
extends Control
# One entry of the main menu. Selected (keyboard focus or mouse hover) = filled,
# slanted dark shape with orange text; otherwise just an outline with dark text.

signal pressed

const INK := Color(0.078, 0.02, 0.0)          # #140500
const HIGHLIGHT := Color(1.0, 0.627, 0.122)   # #FFA01F
const SLANT := 9.8                            # how far the bottom-right corner is cut in
const FONT_SIZE := 12
const CAP_HEIGHT := 0.7                       # Russo One cap height / em
const TEXT_X := 12.0

var text := ""
var font: Font

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(grab_focus)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit()
	elif event.is_action_pressed("ui_accept"):
		accept_event()
		pressed.emit()

func _draw() -> void:
	var w := size.x
	var h := size.y
	var selected := has_focus()
	if selected:
		var shape := PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w - SLANT, h), Vector2(0, h)])
		draw_colored_polygon(shape, INK)
	else:
		draw_line(Vector2(0, 0.5), Vector2(w, 0.5), INK, 1.0)                        # top
		draw_line(Vector2(0.5, 0), Vector2(0.5, h), INK, 1.0)                        # left
		draw_line(Vector2(0, h - 0.5), Vector2(w - SLANT, h - 0.5), INK, 1.0)        # bottom (shorter)
	var baseline := roundf(h / 2.0 + FONT_SIZE * CAP_HEIGHT / 2.0)
	draw_string(font, Vector2(TEXT_X, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE,
			HIGHLIGHT if selected else INK)
