extends CanvasLayer

@onready var mission_label: Label = $HUD/TopPanel/Margin/VBox/MissionLabel
@onready var mission_desc_label: Label = $HUD/TopPanel/Margin/VBox/MissionDescLabel
@onready var status_label: Label = $HUD/TopPanel/Margin/VBox/StatusLabel
@onready var log_label: RichTextLabel = $HUD/LogPanel/Margin/VBox/LogText
@onready var heard_label: Label = $HUD/BottomPanel/Margin/VBox/HeardLabel
@onready var input_line: LineEdit = $HUD/BottomPanel/Margin/VBox/HBox/InputLine
@onready var send_button: Button = $HUD/BottomPanel/Margin/VBox/HBox/SendButton
@onready var mic_button: Button = $HUD/BottomPanel/Margin/VBox/HBox/MicButton
@onready var scene_label: Label = $HUD/TopPanel/Margin/VBox/SceneLabel
@onready var speech_label: Label = $HUD/SpeechPanel/Margin/SpeechLabel
@onready var bedroom_button: Button = $HUD/TopPanel/Margin/VBox/SceneButtons/BedroomButton
@onready var court_button: Button = $HUD/TopPanel/Margin/VBox/SceneButtons/CourtButton

var max_log_lines := 12
var log_lines: Array[String] = []

func _ready() -> void:
	GameManager.log_message.connect(_on_log)
	GameManager.laylay_say.connect(_on_laylay_say)
	GameManager.command_handled.connect(_on_command_handled)
	VoiceManager.heard_text.connect(_on_heard)
	VoiceManager.partial_text.connect(_on_partial)
	VoiceManager.listening_changed.connect(_on_listening_changed)
	VoiceManager.voice_status.connect(_on_status)
	MissionManager.mission_changed.connect(_on_mission_changed)
	MissionManager.mission_progress.connect(_on_mission_progress)
	MissionManager.mission_completed.connect(_on_mission_completed)

	send_button.pressed.connect(_on_send_pressed)
	mic_button.pressed.connect(_on_mic_pressed)
	input_line.text_submitted.connect(_on_text_submitted)
	bedroom_button.pressed.connect(func(): GameManager._change_scene("bedroom"))
	court_button.pressed.connect(func(): GameManager._change_scene("court"))

	_refresh_mission()
	_refresh_scene_buttons()
	_on_status("Pronto. Diga \"Lay Lay, oi\" ou digite um comando.")
	_on_laylay_say("Oi! Eu sou a Lay Lay. Vamos brincar?")

func _on_send_pressed() -> void:
	var text := input_line.text.strip_edges()
	if text == "":
		return
	input_line.text = ""
	# show as heard/typed
	heard_label.text = "Você digitou: " + text
	VoiceManager.submit_text(text)

func _on_text_submitted(text: String) -> void:
	input_line.text = text
	_on_send_pressed()

func _on_mic_pressed() -> void:
	VoiceManager.toggle_listening()

func _on_heard(text: String) -> void:
	heard_label.text = "Ouvi: " + text

func _on_partial(text: String) -> void:
	heard_label.text = "Ouvindo: " + text

func _on_listening_changed(active: bool) -> void:
	mic_button.text = "Parar mic" if active else "Falar"
	mic_button.modulate = Color(1.0, 0.6, 0.6) if active else Color(1, 1, 1)

func _on_status(msg: String) -> void:
	status_label.text = msg
	_add_log(msg)

func _on_log(msg: String) -> void:
	_add_log(msg)

func _add_log(msg: String) -> void:
	log_lines.append(msg)
	if log_lines.size() > max_log_lines:
		log_lines = log_lines.slice(log_lines.size() - max_log_lines, log_lines.size())
	log_label.text = "\n".join(log_lines)

func _on_laylay_say(text: String) -> void:
	speech_label.text = "Lay Lay: " + text
	speech_label.visible = true
	# also update laylay node speech bubble
	if GameManager.laylay and GameManager.laylay.has_method("show_speech"):
		GameManager.laylay.show_speech(text)

func _on_command_handled(action: String, success: bool, message: String) -> void:
	var prefix := "✅" if success else "⚠️"
	_add_log(prefix + " " + action + " - " + message)
	_refresh_scene_buttons()

func _refresh_mission() -> void:
	var m: Dictionary = MissionManager.get_current_mission()
	if m.is_empty():
		mission_label.text = "Missão: Jogo livre"
		mission_desc_label.text = "Todas as missões foram concluídas. Continue brincando!"
		return
	var mid := str(m.get("id", ""))
	var target := int(m.get("target", 1))
	var current := mini(SaveManager.get_mission_progress(mid), target)
	mission_label.text = "Missão: %s (%d/%d)" % [str(m.get("title", "")), current, target]
	mission_desc_label.text = str(m.get("description", ""))

func _on_mission_changed(_mission: Dictionary) -> void:
	_refresh_mission()
	_refresh_scene_buttons()

func _on_mission_progress(_mission: Dictionary, _current: int, _target: int) -> void:
	_refresh_mission()

func _on_mission_completed(_mission: Dictionary, _reward_message: String) -> void:
	_refresh_mission()
	_refresh_scene_buttons()

func _refresh_scene_buttons() -> void:
	bedroom_button.disabled = not SaveManager.is_scene_unlocked("bedroom")
	court_button.disabled = not SaveManager.is_scene_unlocked("court")
	court_button.text = "Quadra" if not court_button.disabled else "Quadra"

func on_scene_changed(scene_id: String) -> void:
	scene_label.text = "Cenário: " + ("Quarto" if scene_id == "bedroom" else "Quadra")
	_refresh_scene_buttons()
