extends AudioStreamPlayer
# Background music (autoload "Music").
#
# Every area asks for a *context* (play_context) and the context decides which
# song starts:
#
#   menu     tuffmuzyczka     menus, settings, authors, cutscene (repeats)
#   coop     tuffmuzyczka     the coop; restarts every time the game (re)starts
#   outside  FoundInTheWorld  the overworld
#   deep     LostInTheWorld   apple-tree crown and the lake floor
#   silent   (nothing)        the cutscene
#
# When a song ends the next one in ORDER takes over (the menu just repeats its
# song). Leaving a context remembers where its song was, so coming back to it
# resumes the song instead of starting over. Moving between two contexts that
# use the same song (menu -> cutscene, korona -> dno) never interrupts it.

const PATHS := {
	"tuff": "res://assets/tuffmuzyczka.wav",
	"found": "res://assets/FoundInTheWorld.wav",
	"lost": "res://assets/LostInTheWorld.wav",
}
const ORDER := ["tuff", "found", "lost"]      # what plays after a song ends
const CONTEXT_SONG := {
	"menu": "tuff",
	"coop": "tuff",
	"outside": "found",
	"deep": "lost",
}
const SILENT := "silent"                 # no music at all (the cutscene)
const RESTART_CONTEXTS := ["coop"]    # always start the song from the beginning
const REPEAT_CONTEXTS := ["menu"]     # repeat the same song when it ends

var context := ""
var track := ""
var positions := {}     # song -> seconds, where it was when we left it
var cache := {}         # song -> loaded AudioStreamWAV

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # the music keeps playing in the pause menu
	bus = &"Music"  # bus is created by the Settings autoload (volume slider, UC_03)
	finished.connect(_on_finished)
	play_context("menu")

func play_context(new_context: String) -> void:
	if new_context == SILENT:
		if playing and track != "":
			positions[track] = 0.0   # the next time this song starts from the beginning
		stop()
		track = ""
		context = SILENT
		return
	if not CONTEXT_SONG.has(new_context):
		push_warning("Music: unknown context '%s'" % new_context)
		return
	if new_context == context and playing:
		return
	var restart: bool = new_context in RESTART_CONTEXTS and new_context != context
	context = new_context
	var wanted: String = CONTEXT_SONG[new_context]
	if playing and track == wanted and not restart:
		return  # same song, keep it going
	if playing and track != "":
		positions[track] = get_playback_position()
	_start(wanted, 0.0 if restart else float(positions.get(wanted, 0.0)))

func _start(song: String, from_position: float) -> void:
	track = song
	stream = _load_song(song)
	play(from_position)

func _load_song(song: String) -> AudioStream:
	if not cache.has(song):
		var loaded := load(PATHS[song]) as AudioStream
		if loaded is AudioStreamWAV:
			# no looping inside the file: the `finished` signal moves on to the next song
			(loaded as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
		cache[song] = loaded
	return cache[song]

func _on_finished() -> void:
	positions[track] = 0.0
	var next := track
	if not context in REPEAT_CONTEXTS:
		next = ORDER[(ORDER.find(track) + 1) % ORDER.size()]
	_start(next, 0.0)
