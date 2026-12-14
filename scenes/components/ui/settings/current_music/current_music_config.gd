class_name CurrentMusicSelector
extends VBoxContainer

@export var previous_button: BaseButton
@export var next_button: BaseButton
@export var music_label: Label

var current: SongData

func enable_interaction():
	mouse_filter = Control.MOUSE_FILTER_PASS
	
	var show_buttons = can_chosse()
	previous_button.visible = show_buttons
	next_button.visible = show_buttons

func disable_interaction():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	previous_button.visible = false
	next_button.visible = false

func refresh_display():
	if current == null:
		music_label.text = "None"
	else:
		music_label.text = "{0} - {1}".format([current.display_name, current.creator])
	
	if can_chosse():
		enable_interaction()
	else:
		disable_interaction()

func refresh_info():
	current = GlobalAudioSystem.get_current_song()
	refresh_display()

func can_chosse() -> bool:
	return GlobalAudioSystem.is_player_choice and not GlobalAudioSystem.is_song_override

func next():
	if not can_chosse():
		return
	
	var available_songs = ProgressManager.ordered_unlocked_songs
	var idx = available_songs.find(current)
	idx = idx if idx >= 0 else -1
	
	idx = (idx + 1) % len(available_songs)
	
	GlobalAudioSystem.set_player_song(available_songs[idx])
	refresh_info()

func previous():
	if not can_chosse():
		return
	
	var available_songs = ProgressManager.ordered_unlocked_songs
	var idx = available_songs.find(current)
	idx = idx if idx >= 0 else -1
	
	idx = (idx - 1) % len(available_songs)
	
	GlobalAudioSystem.set_player_song(available_songs[idx])
	refresh_info()
