extends Node

const VOICE_COUNT := 8
const BUS_NAME := &"SFX"

var _players: Array[AudioStreamPlayer] = []
var _voice_cursor := 0
var _last_msec_by_id: Dictionary = {}
var _last_frame_by_id: Dictionary = {}

func _ready() -> void:
	_ensure_bus()
	for index in range(VOICE_COUNT):
		var player := AudioStreamPlayer.new()
		player.name = "Voice%d" % index
		player.bus = BUS_NAME
		player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		add_child(player)
		_players.append(player)

func play_custom(id: String, stream: AudioStream, volume_db := -6.0, cooldown_msec := 65) -> bool:
	if id.is_empty() or stream == null:
		return false
	_ensure_bus()
	var cue_id := StringName("custom_" + id)
	var now := Time.get_ticks_msec()
	if now - int(_last_msec_by_id.get(cue_id, -1000)) < maxi(0, cooldown_msec):
		return false
	var frame := Engine.get_process_frames()
	if int(_last_frame_by_id.get(cue_id, -1)) == frame:
		return false
	_last_msec_by_id[cue_id] = now
	_last_frame_by_id[cue_id] = frame
	if _players.is_empty():
		return false
	var player := _players[_voice_cursor]
	player.stop()
	player.stream = stream
	player.pitch_scale = 1.0
	player.volume_db = clampf(volume_db, -24.0, 0.0)
	player.play()
	_voice_cursor = (_voice_cursor + 1) % _players.size()
	return true

func set_sfx_volume(value: float) -> void:
	if not is_finite(value):
		return
	_ensure_bus()
	var bus_index := AudioServer.get_bus_index(BUS_NAME)
	var volume := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.001)))
	AudioServer.set_bus_mute(bus_index, volume <= 0.0)

func sfx_volume() -> float:
	_ensure_bus()
	var bus_index := AudioServer.get_bus_index(BUS_NAME)
	return 0.0 if AudioServer.is_bus_mute(bus_index) else clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_index)), 0.0, 1.0)

func stop_all() -> void:
	for player in _players:
		player.stop()
		player.stream = null

func _ensure_bus() -> void:
	var bus_index := AudioServer.get_bus_index(BUS_NAME)
	if bus_index < 0:
		AudioServer.add_bus()
		bus_index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_index, BUS_NAME)
	if AudioServer.get_bus_send(bus_index) != &"Master":
		AudioServer.set_bus_send(bus_index, &"Master")
