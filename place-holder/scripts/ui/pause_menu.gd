extends CanvasLayer
# Autoload "PauseMenu": Esc during the game opens Wznów / Ustawienia / Wyjdź.
# The game is paused while it is open. Works only inside the playable rooms (not on
# the menu screens, in the cutscene, while a room change fades or on the game-over
# screen). "Wyjdź" closes the game, like "Wyjdź" in the main menu.

var list: Control             # the Wznów / Ustawienia / Wyjdź screen
var settings_view: SettingsView
var settings_item: MenuItem

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS   # keeps running while the game is paused
	visible = false

func is_open() -> bool:
	return visible

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if settings_view != null:
		get_viewport().set_input_as_handled()
		settings_view.close()
	elif visible:
		get_viewport().set_input_as_handled()
		resume()
	elif _can_pause():
		get_viewport().set_input_as_handled()
		open()

func _can_pause() -> bool:
	return get_tree().current_scene is RoomBase \
			and not GameState.dead \
			and not RoomManager.transitioning

func open() -> void:
	list = Control.new()
	list.size = MenuStyle.VIEW_SIZE
	MenuStyle.add_backdrop(list)
	MenuStyle.add_title(list, "Pauza")
	var resume_item := MenuStyle.add_item(list, "Wznów", MenuStyle.ITEM_TOPS[0], resume)
	settings_item = MenuStyle.add_item(list, "Ustawienia", MenuStyle.ITEM_TOPS[1], _open_settings)
	MenuStyle.add_item(list, "Wyjdź", MenuStyle.ITEM_TOPS[2], _quit)
	add_child(list)
	visible = true
	get_tree().paused = true
	resume_item.grab_focus()

func resume() -> void:
	if settings_view != null:
		settings_view.queue_free()
		settings_view = null
	if list != null:
		list.queue_free()
		list = null
	visible = false
	get_tree().paused = false

func _open_settings() -> void:
	list.visible = false
	settings_view = SettingsView.new()
	settings_view.closed.connect(_on_settings_closed)
	add_child(settings_view)

func _on_settings_closed() -> void:
	settings_view.queue_free()
	settings_view = null
	list.visible = true
	settings_item.grab_focus()

func _quit() -> void:
	get_tree().quit()
