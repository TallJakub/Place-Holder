class_name MenuStyle
extends RefCounted
# Shared look of every menu screen (main menu, settings, authors, pause):
# orange gradient, Russo One font, title on the left, picture card on the right.
# Layout numbers are in the 512x256 view and follow the "Menu główne" mockup.

const FONT := preload("res://assets/fonts/RussoOne-Regular.ttf")
const BACKGROUND := preload("res://assets/menu/menu_bg.png")
const CARD := preload("res://assets/menu/menu_card.png")

const INK := Color(0.078, 0.02, 0.0)          # #140500
const HIGHLIGHT := Color(1.0, 0.627, 0.122)   # #FFA01F

const VIEW_SIZE := Vector2(512, 256)
const LEFT := 36.0
const TITLE_SIZE := 25
const ITEM_SIZE := Vector2(149, 27)
const ITEM_TOPS := [89.0, 122.0, 156.0, 189.0]   # y of the 1st..4th entry
const CARD_RECT := Rect2(266, 10, 236, 236)      # card + its baked shadow

# Gradient background (+ the picture card unless with_card is false).
static func add_backdrop(parent: Control, with_card: bool = true) -> void:
	parent.add_child(_texture_rect(BACKGROUND, Rect2(Vector2.ZERO, VIEW_SIZE)))
	if with_card:
		parent.add_child(_texture_rect(CARD, CARD_RECT))

static func _texture_rect(texture: Texture2D, rect: Rect2) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	# expand_mode must be set BEFORE size, otherwise the texture size clamps the rect
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_SCALE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	node.position = rect.position
	node.size = rect.size
	return node

static func add_title(parent: Control, text: String) -> Label:
	var title := Label.new()
	title.text = text
	title.position = Vector2(LEFT, 40)
	title.add_theme_font_override("font", FONT)
	title.add_theme_font_size_override("font_size", TITLE_SIZE)
	title.add_theme_color_override("font_color", INK)
	parent.add_child(title)
	return title

static func add_item(parent: Control, text: String, top: float, callback: Callable) -> MenuItem:
	var item := MenuItem.new()
	item.text = text
	item.font = FONT
	item.position = Vector2(LEFT, top)
	item.size = ITEM_SIZE
	item.pressed.connect(callback)
	parent.add_child(item)
	return item

static func add_label(parent: Control, text: String, rect: Rect2, font_size: int,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = align
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	parent.add_child(label)
	return label
