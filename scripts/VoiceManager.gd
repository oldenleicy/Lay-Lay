extends Node

signal heard_text(text: String)
signal partial_text(text: String)
signal listening_changed(active: bool)
signal voice_status(message: String)
signal voice_error(message: String)

var listening := false
var plugin = null
var plugin_name := "LayLayVoice"
var use_plugin := false

func _ready() -> void:
	_detect_plugin()
	if use_plugin:
		_connect_plugin_signals()
		voice_status.emit("Voz offline pronta (plugin Android).")
	else:
		if OS.get_name() == "Android":
			voice_status.emit("Plugin de voz não encontrado. Use o campo de texto ou instale o plugin Vosk.")
		else:
			voice_status.emit("No PC use o campo de texto para testar comandos.")

func _detect_plugin() -> void:
	if Engine.has_singleton(plugin_name):
		plugin = Engine.get_singleton(plugin_name)
		use_plugin = plugin != null
		return
	# Some setups may use a different name
	for name in ["GodotVosk", "Vosk", "LayLayVoice"]:
		if Engine.has_singleton(name):
			plugin = Engine.get_singleton(name)
			plugin_name = name
			use_plugin = true
			return

func _connect_plugin_signals() -> void:
	if plugin == null:
		return
	# Godot Android plugin v2 signals
	if plugin.has_signal("on_final_result"):
		plugin.connect("on_final_result", Callable(self, "_on_final_result"))
	if plugin.has_signal("on_partial_result"):
		plugin.connect("on_partial_result", Callable(self, "_on_partial_result"))
	if plugin.has_signal("on_error"):
		plugin.connect("on_error", Callable(self, "_on_voice_error"))
	if plugin.has_signal("on_ready"):
		plugin.connect("on_ready", Callable(self, "_on_voice_ready"))

func is_available() -> bool:
	return use_plugin

func start_listening() -> void:
	if listening:
		return
	if not use_plugin:
		voice_status.emit("Voz offline indisponível neste dispositivo. Digite o comando abaixo.")
		voice_error.emit("Plugin de voz não disponível")
		return
	# Request permission on Android
	if OS.get_name() == "Android":
		if not OS.request_permission("RECORD_AUDIO"):
			# request_permission returns false when already not granted in some cases; continue
			pass
	var ok := true
	if plugin.has_method("startListening"):
		var model_path := _get_model_path()
		plugin.call("startListening", "pt", model_path)
	elif plugin.has_method("start_listening"):
		plugin.call("start_listening")
	elif plugin.has_method("listen"):
		plugin.call("listen")
	else:
		ok = false
		voice_error.emit("Plugin de voz sem método startListening.")
	if ok:
		listening = true
		listening_changed.emit(true)
		voice_status.emit("Ouvindo... fale com a Lay Lay!")

func stop_listening() -> void:
	if not listening:
		return
	if plugin != null:
		if plugin.has_method("stopListening"):
			plugin.call("stopListening")
		elif plugin.has_method("stop_listening"):
			plugin.call("stop_listening")
		elif plugin.has_method("stop"):
			plugin.call("stop")
	listening = false
	listening_changed.emit(false)
	voice_status.emit("Microfone parado.")

func toggle_listening() -> void:
	if listening:
		stop_listening()
	else:
		start_listening()

func _get_model_path() -> String:
	# Model should be placed in res://assets/vosk-model/pt or copied to user://
	var res_path := "res://assets/vosk-model/pt"
	if DirAccess.dir_exists_absolute(res_path):
		return res_path
	var user_path := "user://vosk-model/pt"
	if DirAccess.dir_exists_absolute(user_path):
		return user_path
	# Android plugin may resolve its own default
	return ""

func _on_final_result(text: String) -> void:
	var cleaned := str(text).strip_edges()
	if cleaned == "":
		return
	partial_text.emit(cleaned)
	heard_text.emit(cleaned)
	# auto-stop after a final result for push-to-talk UX
	stop_listening()

func _on_partial_result(text: String) -> void:
	var cleaned := str(text).strip_edges()
	if cleaned != "":
		partial_text.emit(cleaned)

func _on_voice_error(msg: String) -> void:
	listening = false
	listening_changed.emit(false)
	voice_error.emit(str(msg))
	voice_status.emit("Erro de voz: " + str(msg))

func _on_voice_ready() -> void:
	voice_status.emit("Modelo de voz carregado. Pronto para ouvir.")

# Manual injection (text field / tests)
func submit_text(text: String) -> void:
	var cleaned := text.strip_edges()
	if cleaned == "":
		return
	heard_text.emit(cleaned)
