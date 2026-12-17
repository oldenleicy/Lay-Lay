extends Node

signal mission_changed(mission: Dictionary)
signal mission_progress(mission: Dictionary, current: int, target: int)
signal mission_completed(mission: Dictionary, reward_message: String)
signal all_missions_completed()

var missions: Array = []
var current_mission: Dictionary = {}

func _ready() -> void:
	_load_missions()
	_refresh_current_mission()

func _load_missions() -> void:
	missions = []
	var path := "res://data/missions.json"
	if not FileAccess.file_exists(path):
		push_warning("missions.json não encontrado")
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary and parsed.has("missions"):
		missions = parsed["missions"]

func _refresh_current_mission() -> void:
	var idx := int(SaveManager.data.get("mission_index", 0))
	if idx >= 0 and idx < missions.size():
		current_mission = missions[idx]
	else:
		current_mission = {}
	emit_signal("mission_changed", current_mission)

func get_current_mission() -> Dictionary:
	return current_mission

func get_progress_text() -> String:
	if current_mission.is_empty():
		return "Todas as missões concluídas! Jogo livre."
	var mid := str(current_mission.get("id", ""))
	var target := int(current_mission.get("target", 1))
	var current := SaveManager.get_mission_progress(mid)
	return "%s (%d/%d)" % [str(current_mission.get("title", "Missão")), min(current, target), target]

func report_event(event_name: String) -> void:
	# update stats
	if SaveManager.data.get("stats", {}).has(event_name):
		SaveManager.increment_stat(event_name)

	if current_mission.is_empty():
		return
	var mission_event := str(current_mission.get("event", ""))
	if mission_event != event_name:
		return
	var mid := str(current_mission.get("id", ""))
	if SaveManager.is_mission_completed(mid):
		return
	var current := SaveManager.get_mission_progress(mid) + 1
	var target := int(current_mission.get("target", 1))
	SaveManager.set_mission_progress(mid, current)
	emit_signal("mission_progress", current_mission, current, target)
	if current >= target:
		_complete_current_mission()

func _complete_current_mission() -> void:
	if current_mission.is_empty():
		return
	var mid := str(current_mission.get("id", ""))
	var reward: Dictionary = current_mission.get("reward", {})
	var msg := str(reward.get("message", "Missão completa!"))

	# apply rewards
	for cmd in reward.get("unlock_commands", []):
		SaveManager.unlock_command(str(cmd))
	for scn in reward.get("unlock_scenes", []):
		SaveManager.unlock_scene(str(scn))

	SaveManager.mark_mission_completed(mid)
	emit_signal("mission_completed", current_mission, msg)

	_refresh_current_mission()
	if current_mission.is_empty():
		emit_signal("all_missions_completed")
