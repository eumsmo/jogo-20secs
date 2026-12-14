class_name ProgressManager
extends Node

static var progress_markers: Array[ProgressMarker]
static var showing_progress: bool = false

static var unlocked_chapters: Array[LevelInfo]
static var ordered_unlocked_chapters: Array[LevelInfo]:
	get:
		var sorted = unlocked_chapters.duplicate()
		sorted.sort_custom(func(c,d): return c.idx < d.idx)
		return sorted


static var unlocked_songs: Array[SongData]
static var ordered_unlocked_songs: Array[SongData]:
	get:
		var sorted = unlocked_songs.duplicate()
		sorted.sort_custom(func(c,d): return c.idx < d.idx)
		return sorted

static func unlock_chapter(level: LevelInfo):
	if not level.show_in_list:
		return
	
	if not unlocked_chapters.has(level):
		unlocked_chapters.append(level)

static func has_marker(marker: ProgressMarker) -> bool:
	return progress_markers.has(marker)

static func add_marker(marker: ProgressMarker):
	if not progress_markers.has(marker):
		progress_markers.append(marker)

static func count_markers_achieved(level: LevelInfo) -> int:
	var c = 0
	for marker in level.progress:
		if has_marker(marker):
			c += 1
	
	return c

static func percentage() -> int:
	var markers: Array[ProgressMarker]
	for level: LevelInfo in Game.instance.level_scene_relation.keys():
		markers.append_array(level.progress)
	
	var count = len(markers)
	var having = ProgressManager.progress_markers.filter(func(m): return markers.has(m)).size()
	
	return (floori(100 * having / count))

static func add_song(song: SongData) -> bool:
	if not unlocked_songs.has(song):
		print("adding: ", song)
		unlocked_songs.append(song)
		return true
	else:
		return false
