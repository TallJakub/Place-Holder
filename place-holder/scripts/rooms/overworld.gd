extends RoomBase
# Overworld - everything that happens after leaving the coop, on one big map
# (assets/fullmap.png, 1000x750, scrolling camera). It replaces the old
# dwor / jablon / woda / polana rooms:
#
#   Dwór     yard at the right edge, where the coop exit is (start)   (UC_06)
#   Ścieżki  path network with the roundabout on the west bank
#   Jabłoń   apple tree top-right; the trunk leads up to the crown  (UC_08 -> korona, UC_11)
#   Jezioro  the pond: swimming, oxygen, R = gills; its deep spot    (UC_09 -> dno, UC_12)
#            leads to the lake floor
#   Polana   light-green clearing at the bottom with the plants     (UC_10)
#
# The river is solid: the player can cross it ONLY at the bridge (east branch)
# and at the ford on the main river (~600, 595, where the NPC stands). The pond is swimmable.

const MAP_TEXTURE := preload("res://assets/fullmap.png")
const MAP_SIZE := Vector2(1000, 750)
const APPLE_TEXTURE := preload("res://assets/japko_pickup.png")
const NPC_IDLE := preload("res://assets/angrybird.png")
const NPC_TALK := preload("res://assets/angrybirdmowi.png")
const BLUEBERRY_TEXTURE := preload("res://assets/borufki_pickup.png")

const SPAWN := Vector2(940, 555)                  # next to the coop exit (right edge)
const COOP_TALK := Rect2(962, 535, 38, 40)
const TREE_CLIMB := Rect2(880, 168, 80, 36)
const DEEP_SPOT := Rect2(682, 420, 36, 28)        # inside the pond (player feet are ~9px below his origin)

# NPC standing in the ford (red dot on the sketch)
const NPC_POS := Vector2(604, 614)
const NPC_SCALE := 0.28
const NPC_ZONE := Rect2(556, 566, 96, 92)      # walk in here and he speaks
const NPC_TALK_FRAME_TIME := 0.15              # beak open / closed while speaking
const NPC_LINES := ["* W tym miejscu nurt rzeki jest słaby, możesz spokojnie przejść na drugą stronę."]

const SWIM_SPEED := 65.0
const OXYGEN_DRAIN := 5.0       # per second -> ~20 s of air
const OXYGEN_REFILL := 40.0     # per second, out of the water
const SUFFOCATE_DAMAGE := 5     # HP per second at 0 oxygen
const PROMPT_DELAY := 1.0       # seconds in water before the R prompt shows

var camera: Camera2D
var water_overlaps := 0
var swimming := false
var walk_speed := 100.0
var oxygen := 100.0
var suffocate_timer := 0.0
var swim_time := 0.0
var prompt_visible := false
var prompt_tween: Tween

var npc: Sprite2D
var npc_tween: Tween
var npc_zone_active := false

var current_zone := ""
var banner: Label
var banner_tween: Tween

var oxygen_root: Control
var bar_fill: ColorRect
var bar_label: Label
var r_prompt: Label

func _music_context() -> String:
	return "outside"

func _room_size() -> Vector2:
	return MAP_SIZE

func _bg_color() -> Color:
	return Color(0.37, 0.82, 0.2)

func _player_start() -> Vector2:
	return SPAWN

func _build() -> void:
	var map := Sprite2D.new()
	map.texture = MAP_TEXTURE
	map.centered = false
	map.z_index = -9
	add_child(map)

	_build_ui()
	_build_coop()
	_build_tree()
	_build_water()
	_build_clearing()
	_build_river_npc()
	_build_zones()

func _ready() -> void:
	super()
	walk_speed = float(player.get("speed"))
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_SIZE.x)
	camera.limit_bottom = int(MAP_SIZE.y)
	add_child(camera)
	camera.global_position = player.global_position
	camera.make_current()

# --- building ----------------------------------------------------------------
func _add_solid_polygon(points: Array) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionPolygon2D.new()
	shape.polygon = PackedVector2Array(points)
	body.add_child(shape)
	add_child(body)

func _build_coop() -> void:
	add_text("Kurnik ►", Vector2(944, 520), 8)
	var zone := add_interact(COOP_TALK)
	zone.interacted.connect(_on_coop_interacted)

func _on_coop_interacted() -> void:
	DialogueBox.show_text(["* Nie ma po co wracać do kurnika."])

func _build_tree() -> void:
	_add_solid_polygon(OverworldData.TRUNK)
	add_text("▲ Wejście na drzewo (Spacja)", Vector2(838, 206), 8, Color(1, 1, 0.6))
	var climb := add_interact(TREE_CLIMB)
	climb.interacted.connect(_on_climb)

	# apples on the branches (tongue only)
	for pos in [Vector2(905, 125), Vector2(845, 95), Vector2(965, 100)]:
		add_child(Pickup.create("apple", pos, Color(0.9, 0.1, 0.1), true, 10.0, APPLE_TEXTURE))
	# apples on the ground
	for pos in [Vector2(790, 175), Vector2(850, 215), Vector2(955, 210)]:
		add_child(Pickup.create("apple", pos, Color(0.9, 0.15, 0.15), false, 10.0, APPLE_TEXTURE))

func _on_climb() -> void:
	DialogueBox.show_text(["* Wspinasz się na jabłoń..."])
	await DialogueBox.closed
	RoomManager.change_room(KORONA, Vector2(60, 140))

func _build_water() -> void:
	# the river is a wall; the only gaps are the bridge and the ford
	for points in OverworldData.RIVER:
		_add_solid_polygon(points)

	# the pond is swimmable (oxygen, gills)
	var area := Area2D.new()
	var shape := CollisionPolygon2D.new()
	shape.polygon = PackedVector2Array(OverworldData.POND)
	area.add_child(shape)
	area.body_entered.connect(_on_water_entered)
	area.body_exited.connect(_on_water_exited)
	add_child(area)

	# deep spot in the pond -> lake floor (UC_12)
	add_text("Głębiny ▼", Vector2(672, 386), 8)
	add_door(DEEP_SPOT, DNO, Vector2(56, 128), Color(0, 0, 0, 0))

func _build_river_npc() -> void:
	npc = Sprite2D.new()
	npc.texture = NPC_IDLE
	npc.position = NPC_POS
	npc.scale = Vector2(NPC_SCALE, NPC_SCALE)
	npc.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(npc)
	add_solid(NPC_POS + Vector2(-11, -6), Vector2(22, 15))   # he stands in the shallows
	var zone := add_area(NPC_ZONE)
	zone.body_entered.connect(_on_npc_zone_entered)
	zone.body_exited.connect(_on_npc_zone_exited)

func _on_npc_zone_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or npc_zone_active or GameState.river_npc_talked:
		return
	npc_zone_active = true
	_set_npc_talking(true)
	DialogueBox.show_text(NPC_LINES)
	await DialogueBox.closed
	_set_npc_talking(false)
	GameState.river_npc_talked = true   # never opens again (also after leaving the map and coming back)

func _on_npc_zone_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		npc_zone_active = false

func _set_npc_talking(talking: bool) -> void:
	if npc_tween:
		npc_tween.kill()
		npc_tween = null
	npc.texture = NPC_IDLE
	if talking:
		npc_tween = create_tween().set_loops()
		npc_tween.tween_callback(npc.set_texture.bind(NPC_TALK))
		npc_tween.tween_interval(NPC_TALK_FRAME_TIME)
		npc_tween.tween_callback(npc.set_texture.bind(NPC_IDLE))
		npc_tween.tween_interval(NPC_TALK_FRAME_TIME)

func _build_clearing() -> void:
	# plants are not labelled on purpose (see polana.gd / Pickup)
	add_child(Pickup.create("blueberry", Vector2(680, 700), Color(0.2, 0.2, 0.85), false, 20.0, BLUEBERRY_TEXTURE))
	add_child(Pickup.create("fly_agaric", Vector2(730, 722), Color(0.9, 0.1, 0.1)))
	add_child(Pickup.create("aloe", Vector2(780, 690), Color(0.45, 0.95, 0.55)))
	add_child(Pickup.create("flower", Vector2(830, 720), Color(1.0, 0.6, 0.8)))
	add_child(Pickup.create("nettle", Vector2(880, 692), Color(0.08, 0.45, 0.12)))

func _build_zones() -> void:
	_add_zone(Rect2(740, 440, 260, 200), "Dwór")
	_add_zone(Rect2(0, 160, 540, 480), "Ścieżki")
	_add_zone(Rect2(620, 640, 330, 110), "Polana")
	_add_zone(Rect2(700, 0, 300, 330), "Jabłoń")
	_add_zone(Rect2(650, 395, 110, 80), "Jezioro")

func _add_zone(rect: Rect2, zone_name: String) -> void:
	var zone := add_area(rect)
	zone.body_entered.connect(_on_zone_entered.bind(zone_name))

func _on_zone_entered(body: Node2D, zone_name: String) -> void:
	if not body.is_in_group("player") or zone_name == current_zone:
		return
	current_zone = zone_name
	if banner_tween:
		banner_tween.kill()
	banner.text = zone_name
	banner.modulate.a = 1.0
	banner_tween = banner.create_tween()
	banner_tween.tween_interval(1.5)
	banner_tween.tween_property(banner, "modulate:a", 0.0, 0.8)

# --- HUD (screen space) -------------------------------------------------------
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	banner = Label.new()
	banner.position = Vector2(0, 8)
	banner.size = Vector2(512, 24)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.modulate.a = 0.0
	banner.add_theme_font_size_override("font_size", 16)
	banner.add_theme_color_override("font_color", Color.WHITE)
	banner.add_theme_color_override("font_outline_color", Color.BLACK)
	banner.add_theme_constant_override("outline_size", 3)
	layer.add_child(banner)

	oxygen_root = Control.new()
	oxygen_root.visible = false
	layer.add_child(oxygen_root)

	var border := ColorRect.new()
	border.color = Color.WHITE
	border.position = Vector2(156, 238)
	border.size = Vector2(200, 12)
	oxygen_root.add_child(border)

	var inner := ColorRect.new()
	inner.color = Color(0.05, 0.05, 0.1)
	inner.position = Vector2(2, 2)
	inner.size = Vector2(196, 8)
	border.add_child(inner)

	bar_fill = ColorRect.new()
	bar_fill.color = Color(0.3, 0.8, 1.0)
	bar_fill.position = Vector2(2, 2)
	bar_fill.size = Vector2(196, 8)
	border.add_child(bar_fill)

	bar_label = Label.new()
	bar_label.position = Vector2(156, 222)
	bar_label.size = Vector2(200, 14)
	bar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar_label.add_theme_font_size_override("font_size", 9)
	bar_label.add_theme_color_override("font_outline_color", Color.BLACK)
	bar_label.add_theme_constant_override("outline_size", 3)
	oxygen_root.add_child(bar_label)

	r_prompt = Label.new()
	r_prompt.text = "R"
	r_prompt.position = Vector2(0, 90)
	r_prompt.size = Vector2(512, 60)
	r_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_prompt.add_theme_font_size_override("font_size", 48)
	r_prompt.add_theme_color_override("font_color", Color(1, 1, 0.4))
	r_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	r_prompt.add_theme_constant_override("outline_size", 6)
	r_prompt.visible = false
	layer.add_child(r_prompt)

# --- water / oxygen (UC_09) ---------------------------------------------------
func _on_water_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		water_overlaps += 1

func _on_water_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		water_overlaps = maxi(water_overlaps - 1, 0)

func _process(delta: float) -> void:
	if player == null:
		return
	camera.global_position = player.global_position
	if GameState.dead:
		return

	var in_water := water_overlaps > 0
	if in_water != swimming:
		_set_swimming(in_water)

	if in_water:
		if GameState.gills:
			oxygen = 100.0
		else:
			oxygen = maxf(oxygen - OXYGEN_DRAIN * delta, 0.0)
			swim_time += delta
			if swim_time >= PROMPT_DELAY and not prompt_visible:
				_show_r_prompt()
			if oxygen <= 0.0:
				suffocate_timer += delta
				if suffocate_timer >= 1.0:
					suffocate_timer = 0.0
					GameState.damage(SUFFOCATE_DAMAGE)
		_update_oxygen_ui()
	else:
		oxygen = minf(oxygen + OXYGEN_REFILL * delta, 100.0)

func _set_swimming(value: bool) -> void:
	swimming = value
	player.set("speed", SWIM_SPEED if value else walk_speed)
	oxygen_root.visible = value
	if not value:
		swim_time = 0.0
		suffocate_timer = 0.0
		_hide_r_prompt()

func _show_r_prompt() -> void:
	prompt_visible = true
	r_prompt.visible = true
	r_prompt.modulate.a = 1.0
	prompt_tween = r_prompt.create_tween().set_loops()
	prompt_tween.tween_property(r_prompt, "modulate:a", 0.2, 0.5)
	prompt_tween.tween_property(r_prompt, "modulate:a", 1.0, 0.5)

func _hide_r_prompt() -> void:
	prompt_visible = false
	r_prompt.visible = false
	if prompt_tween:
		prompt_tween.kill()
		prompt_tween = null

func _update_oxygen_ui() -> void:
	if GameState.gills:
		bar_fill.color = Color(0.2, 0.9, 0.7)
		bar_fill.size.x = 196.0
		bar_label.text = "SKRZELA"
	else:
		bar_fill.color = Color(0.3, 0.8, 1.0)
		bar_fill.size.x = 196.0 * oxygen / 100.0
		bar_label.text = "TLEN"

func _unhandled_input(event: InputEvent) -> void:
	if prompt_visible and not GameState.gills and not GameState.dead \
			and InputMap.has_action("breathe") and event.is_action_pressed("breathe"):
		get_viewport().set_input_as_handled()
		GameState.gills = true
		_hide_r_prompt()
		DialogueBox.show_text([
			"* Na szyi otwierają ci się skrzela!",
			"* Możesz oddychać pod wodą.",
		])
