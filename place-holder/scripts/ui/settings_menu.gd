extends SettingsView
# UC_03 - Menu ustawień (scene opened from the main menu). Confirm / Esc = back to UC_01.

func _ready() -> void:
	GameState.visible = false   # no HP bar on the menu screens
	super()
	closed.connect(_on_closed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func _on_closed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
