extends Node

@export var song_player: AudioStreamPlayer
@export var fade_time: float

@export var override_player: AudioStreamPlayer
@export var player_player: AudioStreamPlayer
@export var stream1_player: AudioStreamPlayer
@export var stream2_player: AudioStreamPlayer
var current_stream_is_one: bool = true
var current_stream_player: AudioStreamPlayer:
	get: return stream1_player if current_stream_is_one else stream2_player
var other_stream_player: AudioStreamPlayer:
	get: return stream2_player if current_stream_is_one else stream1_player

var current_player: AudioStreamPlayer
var tween

var auto_playlist: Array[SongData]
var current_playlist_idx: int = 0
var current_playlist_song: SongData:
	get: return auto_playlist[current_playlist_idx]

var song_override: SongData = null
var player_song: SongData = null

var is_player_choice: bool: 
	get: return player_song != null
var is_song_override: bool:
	get: return song_override != null

signal music_mode_changed


func set_current_player(player: AudioStreamPlayer):
	if player == current_player:
		return
	
	var old = current_player
	
	current_player = player
	player.volume_linear = 0
	player.play()
	
	if tween != null:
		tween.kill()
	
	tween = create_tween().set_parallel()
	if old != null:
		tween.tween_property(old, "volume_linear", 0.0, fade_time)
	
	tween.tween_property(player, "volume_linear", 1.0, fade_time)
	tween.chain().tween_callback(func(): tween = null)
	
	print("set as current: ", player.name)
	
	
	music_mode_changed.emit()

func set_player_song(song: SongData):
	player_song = song
	
	player_player.stream = song.audio
	player_player.play()
	
	if not is_song_override:
		set_current_player(player_player)

func clear_player_song():
	player_song = null
	if current_player != player_player:
		return
	
	set_current_player(current_stream_player)

func set_playlist(songs: Array[SongData], can_same := false):
	if not can_same and is_same_playlist(songs,auto_playlist):
		return
	
	auto_playlist = songs
	
	current_playlist_idx = 0

	if not is_player_choice and not is_song_override:
		play_as_stream(auto_playlist[current_playlist_idx])

func play_as_stream(song: SongData):
	var audio = song.audio
	
	print("play as stream: ", audio)
	other_stream_player.stream = audio
	set_current_player(other_stream_player)
	current_stream_is_one = not current_stream_is_one


func override_song(song: SongData) -> void:
	song_override = song
	
	override_player.stream = song.audio
	override_player.play()
	
	set_current_player(override_player)

func stop_override() -> void:
	song_override = null
	if current_player != override_player:
		return
	
	set_current_player(player_player if player_song != null else current_stream_player)

func is_same_playlist(p1: Array[SongData], p2: Array[SongData]) -> bool:
	if p1.size() != p2.size():
		return false
	
	for i in range(0, len(p1)):
		if p1[i] != p2[i]:
			return false
	
	return true

func get_current_song() -> SongData:
	if is_song_override:
		return song_override
	
	if is_player_choice:
		return player_song
	
	if not current_stream_player.playing:
		return null
	
	var clip_stream = current_stream_player.stream
	
	for data in auto_playlist:
		if data.audio == clip_stream:
			return data
	return null


func _physics_process(_delta: float) -> void:
	if is_player_choice or is_song_override:
		return
	
	var stream = current_stream_player.stream
	var time_complete = stream.get_length()
	var time_passed = current_stream_player.get_playback_position()
	
	if time_complete - time_passed <= fade_time:
		if tween == null:
			current_playlist_idx = (current_playlist_idx + 1) % len(auto_playlist)
			play_as_stream(auto_playlist[current_playlist_idx])
