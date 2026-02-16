extends Node
## Pooled SFX playback and BGM with tempo control.

const SFX_POOL_SIZE := 16

var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var bgm_tempo: float = 1.0

func _ready() -> void:
	# Create pooled SFX players
	for i in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = &"Master"  # Use "SFX" bus when audio buses are set up
		add_child(player)
		_sfx_players.append(player)

	# BGM player
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"Master"  # Use "BGM" bus when audio buses are set up
	add_child(_bgm_player)

	# Connect to events for automatic SFX
	EventBus.player_launched.connect(func(_id, _f): play_sfx("launch"))
	EventBus.player_landed_in_pool.connect(func(_id): play_sfx("splash"))
	EventBus.player_dash_hit.connect(func(_a, _v): play_sfx("hit"))
	EventBus.quiz_grading_complete.connect(_on_grading_sfx)


func play_sfx(sfx_name: String) -> void:
	var path := "res://assets/audio/sfx/%s.ogg" % sfx_name
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.play()
			return


func play_bgm(bgm_name: String) -> void:
	var path := "res://assets/audio/bgm/%s.ogg" % bgm_name
	if not ResourceLoader.exists(path):
		return
	_bgm_player.stream = load(path)
	_bgm_player.pitch_scale = bgm_tempo
	_bgm_player.play()


func stop_bgm() -> void:
	_bgm_player.stop()


func set_bgm_tempo(tempo: float) -> void:
	bgm_tempo = tempo
	_bgm_player.pitch_scale = tempo


func _on_grading_sfx(_peer_id: int, result: Resource) -> void:
	match result.verdict:
		"correct":
			play_sfx("correct_ding")
		"entertainment":
			play_sfx("laugh_track")
		"wrong":
			play_sfx("wrong_buzz")
