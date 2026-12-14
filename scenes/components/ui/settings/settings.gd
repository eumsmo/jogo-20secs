class_name SettingsControl
extends Control

@export var music_field: PercentageField
@export var sfx_field: PercentageField

@export var auto_change: CheckBox
@export var current_music: CurrentMusicSelector

@export var continue_holder: Control

var is_inside_game: bool:
	get:
		return is_inside_game
	set(val):
		is_inside_game = val
		continue_holder.visible = val
		continue_holder.mouse_filter = Control.MOUSE_FILTER_PASS if val else Control.MOUSE_FILTER_IGNORE 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	music_field.changed.connect(handle_music_changed)
	sfx_field.changed.connect(handle_sfx_changed)
	auto_change.toggled.connect(handle_auto_change_changed)
	
	_current_music_display_process()
	
	GlobalAudioSystem.music_mode_changed.connect(update_music_config)

func _exit_tree() -> void:
	GlobalAudioSystem.music_mode_changed.disconnect(update_music_config)
	

func update_music_config():
	current_music.refresh_info()

func _current_music_display_process():
	while current_music != null:
		current_music.refresh_info()
		await get_tree().create_timer(1.0).timeout

func handle_music_changed(value: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))

func handle_sfx_changed(value: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Effects"), linear_to_db(value))

func handle_auto_change_changed(value: bool):
	if not value:
		if GlobalAudioSystem.is_song_override:
			var current = ProgressManager.ordered_unlocked_songs[0]
			GlobalAudioSystem.set_player_song(current)
		else:
			var current = GlobalAudioSystem.get_current_song()
			GlobalAudioSystem.set_player_song(current)
	else:
		GlobalAudioSystem.clear_player_song()
	
	current_music.refresh_info()

func open(inside_game: bool = false):
	is_inside_game = inside_game
	visible = true
	mouse_filter = Control.MOUSE_FILTER_PASS


func close():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func continue_pressed():
	close()

func return_pressed():
	close()
	
	if is_inside_game:
		UIManager.instance.intro.finish_game()
