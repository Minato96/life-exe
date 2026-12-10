extends Node

## Local-only sound and haptic feedback. Never blocks gameplay; gracefully
## no-ops if an asset is missing or audio is disabled.

var _players: Dictionary = {}
var _music: AudioStreamPlayer
var _music_started := false


func _ready() -> void:
	for sound in ["click", "success", "cash", "event", "error"]:
		var path := "res://assets/audio/%s.ogg" % sound
		if ResourceLoader.exists(path):
			var player := AudioStreamPlayer.new()
			player.stream = load(path)
			player.volume_db = -8.0
			add_child(player)
			_players[sound] = player
	var music_path := "res://assets/audio/ambient_loop.ogg"
	if ResourceLoader.exists(music_path):
		_music = AudioStreamPlayer.new()
		var stream: AudioStream = load(music_path)
		if stream is AudioStreamOggVorbis:
			stream.loop = true
		_music.stream = stream
		_music.volume_db = -24.0
		add_child(_music)


func play(sound: String) -> void:
	var game := get_node_or_null("/root/Game")
	if game != null and game.state != null and not bool(game.state.meta().get("sound", true)):
		return
	if _players.has(sound):
		var player: AudioStreamPlayer = _players[sound]
		player.play()
	elif sound == "achievement" and _players.has("success"):
		var fallback: AudioStreamPlayer = _players["success"]
		fallback.play()


func music_enabled(enabled: bool) -> void:
	if _music == null:
		return
	var game := get_node_or_null("/root/Game")
	if game != null and game.state != null and not bool(game.state.meta().get("music", true)):
		enabled = false
	if enabled and not _music.playing:
		_music.play()
		_music_started = true
	elif not enabled and _music.playing:
		_music.stop()


func haptic(ms: int = 18) -> void:
	var game := get_node_or_null("/root/Game")
	if game != null and game.state != null and not bool(game.state.meta().get("haptics", true)):
		return
	Input.vibrate_handheld(ms)
