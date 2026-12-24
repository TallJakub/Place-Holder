extends Control
# UC_01 - Menu: Graj / Ustawienia / Autorzy / Wyjdź
# Layout follows the "Menu główne" mockup (2560x1440), fitted to the 512x256 view:
# orange gradient, title + four slanted entries on the left, picture card on the right.
# The shared look lives in menu_style.gd.

func _ready() -> void:
	Music.play_context("menu")
	GameState.visible = false   # no HP bar on the menu screens (the mockup has none)
	size = MenuStyle.VIEW_SIZE

	MenuStyle.add_backdrop(self)
	MenuStyle.add_title(self, "Place holder")

	var play := MenuStyle.add_item(self, "Graj", MenuStyle.ITEM_TOPS[0], _on_play)
	MenuStyle.add_item(self, "Ustawienia", MenuStyle.ITEM_TOPS[1], _on_settings)
	MenuStyle.add_item(self, "Autorzy", MenuStyle.ITEM_TOPS[2], _on_authors)
	MenuStyle.add_item(self, "Wyjdź", MenuStyle.ITEM_TOPS[3], _on_quit)
	play.grab_focus()

func _on_play() -> void:
	GameState.visible = true
	GameState.reset()
	RoomManager.has_spawn = false
	get_tree().change_scene_to_file("res://scenes/cutscene.tscn")

func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")

func _on_authors() -> void:
	get_tree().change_scene_to_file("res://scenes/authors.tscn")

func _on_quit() -> void:
	get_tree().quit()
