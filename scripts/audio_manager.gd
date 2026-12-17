extends Node
# AudioManager autoload: pooled SFX players + looping music player.

const SFX_PATHS := {
	"shoot": "res://assets/sfx/sfx_shoot.ogg",
	"hit": "res://assets/sfx/sfx_hit.ogg",
	"asteroid": "res://assets/sfx/sfx_asteroid.ogg",
	"fighter": "res://assets/sfx/sfx_fighter.ogg",
	"powerup": "res://assets/sfx/sfx_powerup.ogg",
	"ui": "res://assets/sfx/sfx_ui.ogg",
}

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _music_name := ""

func _ready() -> void:
	for k: String in SFX_PATHS:
		_streams[k] = load(SFX_PATHS[k])
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -7.0
	add_child(_music)
	_music.finished.connect(_music.play)

func sfx(sfx_name: String, volume_db := 0.0) -> void:
	if not _streams.has(sfx_name):
		return
	for p in _players:
		if not p.playing:
			p.stream = _streams[sfx_name]
			p.volume_db = volume_db
			p.play()
			return
	_players[0].stream = _streams[sfx_name]
	_players[0].volume_db = volume_db
	_players[0].play()

func music(music_name: String) -> void:
	if _music_name == music_name:
		return
	_music_name = music_name
	var path := "res://assets/music/%s.ogg" % music_name
	if not ResourceLoader.exists(path):
		_music.stop()
		return
	_music.stream = load(path)
	_music.play()

func stop_music() -> void:
	_music_name = ""
	_music.stop()
