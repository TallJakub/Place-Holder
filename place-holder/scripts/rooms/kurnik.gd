extends RoomBase
# UC_05 - Kurnik. Starting location.
# Kaczka architekt hammers away (mlotek1 <-> mlotek2). When the player comes
# close she turns around (obrot), gets angry (obrotzla), and then runs the
# player out of the coop (bieg1 <-> bieg2), pecking him (-10 HP) on the way out.
# There is no other way out of the coop: the only exit is being driven out by her.

const DUCK_POS := Vector2(380, 120)
const DUCK_SCALE := 0.5
const PECK_DAMAGE := 10

const HAMMER_FRAMES := [
	preload("res://assets/kaczka_architekt/kaczkaarchitektmlotek1.png"),
	preload("res://assets/kaczka_architekt/kaczkaarchitektmlotek2.png"),
]
const RUN_FRAMES := [
	preload("res://assets/kaczka_architekt/kaczkaarchitektbieg1.png"),
	preload("res://assets/kaczka_architekt/kaczkaarchitektbieg2.png"),
]
const TURN_FRAME := preload("res://assets/kaczka_architekt/kaczkaarchitektobrot.png")
const ANGRY_FRAME := preload("res://assets/kaczka_architekt/kaczkaarchitektobrotzla.png")

const HAMMER_FRAME_TIME := 0.35   # seconds per hammer frame
const RUN_FRAME_TIME := 0.12      # seconds per running frame
const TURN_TIME := 0.7            # seconds she stays on obrot, then on obrotzla
const RUN_SPEED := 260.0          # px/s while chasing / pushing the player out
const RUN_SPRITES_FACE_RIGHT := true   # bieg1/bieg2 are drawn facing right; flipped so she runs LEFT to the exit
const EXIT_POS := Vector2(40, 130)     # where the player ends up, in front of the door
const BEHIND_OFFSET := Vector2(36, 0)  # the duck runs this far behind (right of) the player

var expelled := false
var duck: Sprite2D
var anim_tween: Tween
var quack_tween: Tween
var quack_label: Label
var name_label: Label

func _bg_color() -> Color:
	return Color(0.72, 0.58, 0.35)

func _player_start() -> Vector2:
	return Vector2(90, 190)

func _title() -> String:
	return "Kurnik"

func _music_context() -> String:
	return "coop"

func _build() -> void:
	add_rect(Vector2(40, 150), Vector2(120, 80), Color(0.85, 0.75, 0.4), -5)
	add_rect(Vector2(300, 30), Vector2(160, 60), Color(0.85, 0.75, 0.4), -5)

	# Kaczka architekt
	duck = Sprite2D.new()
	duck.position = DUCK_POS
	duck.scale = Vector2(DUCK_SCALE, DUCK_SCALE)
	duck.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(duck)
	add_solid(DUCK_POS + Vector2(-18, 6), Vector2(36, 20))   # invisible body
	_play_frames(HAMMER_FRAMES, HAMMER_FRAME_TIME)

	name_label = add_text("Kaczka architekt", DUCK_POS + Vector2(-44, -52), 9)
	quack_label = add_text("KWA!", DUCK_POS + Vector2(-14, -68), 12, Color(1, 0.9, 0.3))
	quack_label.visible = false

	quack_tween = create_tween().set_loops()
	quack_tween.tween_interval(2.0)
	quack_tween.tween_callback(quack_label.set_visible.bind(true))
	quack_tween.tween_interval(0.6)
	quack_tween.tween_callback(quack_label.set_visible.bind(false))

	var zone := add_area(Rect2(DUCK_POS - Vector2(70, 70), Vector2(140, 140)))
	zone.body_entered.connect(_on_duck_zone_entered)

# --- sprite animation ---------------------------------------------------------
# Cycles through `frames` forever, `interval` seconds each.
func _play_frames(frames: Array, interval: float) -> void:
	_stop_frames()
	anim_tween = create_tween().set_loops()
	for frame in frames:
		anim_tween.tween_callback(duck.set_texture.bind(frame))
		anim_tween.tween_interval(interval)

func _stop_frames() -> void:
	if anim_tween:
		anim_tween.kill()
		anim_tween = null

# --- the expulsion -----------------------------------------------------------
func _on_duck_zone_entered(body: Node2D) -> void:
	if expelled or not body.is_in_group("player"):
		return
	expelled = true
	_expel(body)

func _expel(player_body: Node2D) -> void:
	# freeze the player for the cutscene
	if player_body.has_method("show_idle"):
		player_body.call("show_idle")
	player_body.set_physics_process(false)
	player_body.set_process_unhandled_input(false)
	quack_tween.kill()
	quack_label.visible = false
	name_label.visible = false

	# 1) she turns around, then gets angry
	_stop_frames()
	duck.flip_h = false
	duck.texture = TURN_FRAME
	await get_tree().create_timer(TURN_TIME, false).timeout
	duck.texture = ANGRY_FRAME
	await get_tree().create_timer(TURN_TIME, false).timeout

	DialogueBox.show_text(["* KWAAAA!"])
	await DialogueBox.closed

	# 2) she runs up behind the player...
	duck.flip_h = RUN_SPRITES_FACE_RIGHT
	_play_frames(RUN_FRAMES, RUN_FRAME_TIME)
	var behind := player_body.global_position + BEHIND_OFFSET
	var dash := create_tween()
	dash.tween_property(duck, "position", behind, maxf(duck.position.distance_to(behind) / RUN_SPEED, 0.1))
	await dash.finished

	# 3) ...and drives him to the exit
	var duration := maxf(player_body.global_position.distance_to(EXIT_POS) / RUN_SPEED, 0.1)
	var push := create_tween().set_parallel(true)
	push.tween_property(player_body, "global_position", EXIT_POS, duration)
	push.tween_property(duck, "position", EXIT_POS + BEHIND_OFFSET, duration)
	await push.finished
	_stop_frames()

	GameState.damage(PECK_DAMAGE)
	if not GameState.dead:
		RoomManager.change_room(OVERWORLD, Vector2(940, 560))
