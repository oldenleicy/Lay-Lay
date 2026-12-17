extends Node

signal log_message(text: String)
signal laylay_say(text: String)
signal command_handled(action: String, success: bool, message: String)
signal scene_change_requested(scene_id: String)

var responses: Dictionary = {}
var current_scene_id: String = "bedroom"
var current_scene_node: Node = null
var laylay: Node = null
var pending_dunk := false

func _ready() -> void:
	randomize()
	_load_responses()
	VoiceManager.heard_text.connect(_on_heard_text)
	VoiceManager.voice_status.connect(func(msg): log_message.emit("[Voz] " + msg))
	VoiceManager.voice_error.connect(func(msg): log_message.emit("[Voz erro] " + msg))
	MissionManager.mission_completed.connect(_on_mission_completed)
	# sync scene from save
	current_scene_id = str(SaveManager.data.get("current_scene", "bedroom"))

func _load_responses() -> void:
	var path := "res://data/responses_pt.json"
	if not FileAccess.file_exists(path):
		responses = {}
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		responses = {}
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		responses = parsed

func register_scene(scene_node: Node, scene_id: String) -> void:
	current_scene_node = scene_node
	current_scene_id = scene_id
	SaveManager.data["current_scene"] = scene_id
	SaveManager.save()

func register_laylay(node: Node) -> void:
	laylay = node

func unregister_laylay(node: Node) -> void:
	if laylay == node:
		laylay = null

func _on_heard_text(text: String) -> void:
	log_message.emit("Você: " + text)
	handle_command_text(text)

func handle_command_text(text: String) -> void:
	var result := CommandRouter.parse(text)
	var action := str(result.get("action", "unknown"))
	var known := bool(result.get("known", false))
	log_message.emit("[Comando] " + action)

	if not known:
		_say_random("unknown")
		command_handled.emit(action, false, "Comando não reconhecido")
		return

	# Check unlock
	if not SaveManager.is_command_unlocked(action):
		_say_random("locked")
		command_handled.emit(action, false, "Comando bloqueado")
		return

	_execute_action(action)

func _execute_action(action: String) -> void:
	match action:
		"greet":
			_say_random("greeting")
			_play_anim("talk")
			MissionManager.report_event("greet")
			command_handled.emit(action, true, "Oi!")

		"jump":
			_say_random("jump")
			_play_anim("jump")
			MissionManager.report_event("jump")
			command_handled.emit(action, true, "Pulo!")

		"dance":
			_say_random("dance")
			_play_anim("dance")
			MissionManager.report_event("dance")
			command_handled.emit(action, true, "Dança!")

		"pick_ball":
			_say_random("pick_ball")
			var ok := await _do_pick_ball()
			if ok:
				MissionManager.report_event("pick_ball")
				command_handled.emit(action, true, "Pegou a bola")
			else:
				command_handled.emit(action, false, "Sem bola na cena")

		"dunk":
			_say_random("dunk")
			var ok := await _do_dunk()
			if ok:
				MissionManager.report_event("dunk")
				command_handled.emit(action, true, "Dunk!")
			else:
				_say_random("no_ball")
				command_handled.emit(action, false, "Não foi possível fazer o dunk")

		"go_court":
			_change_scene("court")

		"go_bedroom":
			_change_scene("bedroom")

		_:
			_say_random("unknown")
			command_handled.emit(action, false, "Ação sem handler")

func _change_scene(scene_id: String) -> void:
	if not SaveManager.is_scene_unlocked(scene_id):
		_say_random("locked")
		command_handled.emit("go_" + scene_id, false, "Cenário bloqueado")
		return
	if scene_id == current_scene_id:
		laylay_say.emit("A gente já está aqui!")
		return
	if scene_id == "court":
		_say_random("go_court")
	elif scene_id == "bedroom":
		_say_random("go_bedroom")
	scene_change_requested.emit(scene_id)

func _play_anim(anim: String) -> void:
	if laylay != null and laylay.has_method("play_action"):
		laylay.call("play_action", anim)

func _do_pick_ball() -> bool:
	if current_scene_node == null:
		return false
	if current_scene_node.has_method("command_pick_ball"):
		return await current_scene_node.command_pick_ball()
	# fallback: try laylay
	if laylay != null and laylay.has_method("pick_ball"):
		return laylay.call("pick_ball")
	return false

func _do_dunk() -> bool:
	if current_scene_node == null:
		return false
	if current_scene_node.has_method("command_dunk"):
		return await current_scene_node.command_dunk()
	return false

func _say_random(key: String) -> void:
	var options = responses.get(key, [])
	var msg := ""
	if options is Array and options.size() > 0:
		msg = str(options[randi() % options.size()])
	else:
		msg = key
	laylay_say.emit(msg)
	_speak_tts(msg)

func say_text(msg: String) -> void:
	laylay_say.emit(msg)
	_speak_tts(msg)

func _speak_tts(text: String) -> void:
	# Use system TTS when available (Android supports it)
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		var voices := DisplayServer.tts_get_voices_for_language("pt")
		var voice_id := ""
		if voices.size() > 0:
			voice_id = str(voices[0])
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(text, voice_id, int(SaveManager.get_setting("volume", 0.8) * 100), 1.0, 1.0)

func _on_mission_completed(_mission: Dictionary, reward_message: String) -> void:
	log_message.emit("[Missão] " + reward_message)
	# small delay so it doesn't overlap too badly
	await get_tree().create_timer(0.8).timeout
	_say_random("mission_complete")
	await get_tree().create_timer(0.6).timeout
	say_text(reward_message)
