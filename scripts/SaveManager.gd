extends Node

const SAVE_PATH := "user://save.json"

var data: Dictionary = {}

const DEFAULT_DATA := {
	"unlocked_commands": ["greet"],
	"unlocked_scenes": ["bedroom"],
	"current_scene": "bedroom",
	"mission_index": 0,
	"mission_progress": {},
	"completed_missions": [],
	"settings": {
		"volume": 0.8,
		"wake_name": "lay lay",
		"mic_enabled": true
	},
	"stats": {
		"greet": 0,
		"jump": 0,
		"dance": 0,
		"pick_ball": 0,
		"dunk": 0
	}
}

func _ready() -> void:
	load_save()

func load_save() -> void:
	data = DEFAULT_DATA.duplicate(true)
	if not FileAccess.file_exists(SAVE_PATH):
		save()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		_merge_defaults(data, parsed)
	file.close()

func _merge_defaults(base: Dictionary, loaded: Dictionary) -> void:
	for key in loaded.keys():
		if base.has(key) and base[key] is Dictionary and loaded[key] is Dictionary:
			_merge_defaults(base[key], loaded[key])
		else:
			base[key] = loaded[key]

func save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Não foi possível salvar o progresso.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func is_command_unlocked(cmd: String) -> bool:
	return cmd in data.get("unlocked_commands", [])

func unlock_command(cmd: String) -> void:
	var arr: Array = data.get("unlocked_commands", [])
	if cmd not in arr:
		arr.append(cmd)
		data["unlocked_commands"] = arr
		save()

func is_scene_unlocked(scene_id: String) -> bool:
	return scene_id in data.get("unlocked_scenes", [])

func unlock_scene(scene_id: String) -> void:
	var arr: Array = data.get("unlocked_scenes", [])
	if scene_id not in arr:
		arr.append(scene_id)
		data["unlocked_scenes"] = arr
		save()

func get_mission_progress(mission_id: String) -> int:
	var prog: Dictionary = data.get("mission_progress", {})
	return int(prog.get(mission_id, 0))

func set_mission_progress(mission_id: String, value: int) -> void:
	if not data.has("mission_progress"):
		data["mission_progress"] = {}
	data["mission_progress"][mission_id] = value
	save()

func mark_mission_completed(mission_id: String) -> void:
	var completed: Array = data.get("completed_missions", [])
	if mission_id not in completed:
		completed.append(mission_id)
		data["completed_missions"] = completed
	# advance mission index
	data["mission_index"] = int(data.get("mission_index", 0)) + 1
	save()

func is_mission_completed(mission_id: String) -> bool:
	return mission_id in data.get("completed_missions", [])

func increment_stat(stat: String) -> int:
	if not data.has("stats"):
		data["stats"] = {}
	var v := int(data["stats"].get(stat, 0)) + 1
	data["stats"][stat] = v
	save()
	return v

func get_setting(key: String, default_value = null):
	return data.get("settings", {}).get(key, default_value)

func set_setting(key: String, value) -> void:
	if not data.has("settings"):
		data["settings"] = {}
	data["settings"][key] = value
	save()

func reset_progress() -> void:
	data = DEFAULT_DATA.duplicate(true)
	save()
