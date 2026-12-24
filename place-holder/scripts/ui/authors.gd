extends Control
# UC_04 - Sala autorów (hall of fame). Hover a figure to see the author's name.
# Nicknames are not filled in (the specification does not list any) - add them
# to the strings below if you want them to show up.

const AUTHORS := [
	{"name": "Franciszek Banaszkiewicz", "color": Color(0.9, 0.6, 0.2)},
	{"name": "Filip Kaczmarek", "color": Color(0.3, 0.7, 0.9)},
	{"name": "Jakub Markowski", "color": Color(0.5, 0.85, 0.4)},
	{"name": "Wiktoria Plewa", "color": Color(0.9, 0.4, 0.7)},
]

const FIGURES_X := 262.0       # left edge of the first figure
const FIGURE_STEP := 58.0
const FIGURE_Y := 122.0        # top of the body
const HOVER_LIFT := 3.0

var name_label: Label

func _ready() -> void:
	GameState.visible = false   # no HP bar on the menu screens
	size = MenuStyle.VIEW_SIZE
	MenuStyle.add_backdrop(self, false)   # no picture card: the figures stand there instead
	MenuStyle.add_title(self, "Sala autorów")

	for i in AUTHORS.size():
		_add_figure(i, AUTHORS[i])

	name_label = MenuStyle.add_label(self, "", Rect2(236, 196, 260, 24), 16, HORIZONTAL_ALIGNMENT_CENTER)

	var back := MenuStyle.add_item(self, "Wyjdź", MenuStyle.ITEM_TOPS[3], _on_exit)
	back.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_exit()

func _add_figure(index: int, author: Dictionary) -> void:
	var figure := Control.new()   # hover area = body + head
	figure.position = Vector2(FIGURES_X + index * FIGURE_STEP, FIGURE_Y)
	figure.size = Vector2(32, 56)
	figure.mouse_filter = Control.MOUSE_FILTER_STOP
	figure.mouse_entered.connect(_on_figure_hover.bind(figure, author["name"]))
	figure.mouse_exited.connect(_on_figure_leave.bind(figure))
	add_child(figure)

	_add_box(figure, Rect2(0, 0, 32, 56), author["color"])              # body
	_add_box(figure, Rect2(6, -22, 20, 20), Color(0.95, 0.85, 0.7))     # head

# a filled rectangle with a 1px dark outline
func _add_box(parent: Control, rect: Rect2, color: Color) -> void:
	var outline := ColorRect.new()
	outline.color = MenuStyle.INK
	outline.position = rect.position - Vector2(1, 1)
	outline.size = rect.size + Vector2(2, 2)
	outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(outline)
	var fill := ColorRect.new()
	fill.color = color
	fill.position = rect.position
	fill.size = rect.size
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(fill)

func _on_figure_hover(figure: Control, author_name: String) -> void:
	name_label.text = author_name
	figure.position.y = FIGURE_Y - HOVER_LIFT

func _on_figure_leave(figure: Control) -> void:
	name_label.text = ""
	figure.position.y = FIGURE_Y

func _on_exit() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
