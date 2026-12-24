class_name SettingsView
extends Control
# UC_03 - the settings screen itself (music volume, sound-effects volume, confirm).
# Used by the settings scene (opened from the main menu) and by the pause menu.
# Emits `closed` after saving; the host decides where to go next.

signal closed

var music_slider: MenuSlider
var sfx_slider: MenuSlider

func _ready() -> void:
	size = MenuStyle.VIEW_SIZE
	MenuStyle.add_backdrop(self)
	MenuStyle.add_title(self, "Ustawienia")

	music_slider = _add_slider("Głośność muzyki", 89.0, Settings.music_volume)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider = _add_slider("Głośność efektów", 136.0, Settings.sfx_volume)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	MenuStyle.add_item(self, "Potwierdź", MenuStyle.ITEM_TOPS[3], close)
	music_slider.grab_focus()

func _add_slider(text: String, top: float, value: float) -> MenuSlider:
	var slider := MenuSlider.new()
	slider.text = text
	slider.font = MenuStyle.FONT
	slider.value = value
	slider.position = Vector2(MenuStyle.LEFT, top)
	slider.size = Vector2(200, 40)
	add_child(slider)
	return slider

func _on_music_changed(value: float) -> void:
	Settings.music_volume = value
	Settings.apply()

func _on_sfx_changed(value: float) -> void:
	Settings.sfx_volume = value
	Settings.apply()

func close() -> void:
	Settings.save_settings()
	closed.emit()
