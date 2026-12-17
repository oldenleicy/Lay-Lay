extends Node

@onready var world: Node = $World
@onready var ui = $UI

var scene_map := {
	"bedroom": "res://scenes/Bedroom.tscn",
	"court": "res://scenes/Court.tscn"
}

func _ready() -> void:
	GameManager.scene_change_requested.connect(_on_scene_change_requested)
	_load_scene(str(SaveManager.data.get("current_scene", "bedroom")))

func _on_scene_change_requested(scene_id: String) -> void:
	_load_scene(scene_id)

func _load_scene(scene_id: String) -> void:
	if not scene_map.has(scene_id):
		push_warning("Cena desconhecida: " + scene_id)
		return
	if not SaveManager.is_scene_unlocked(scene_id):
		GameManager.say_text("Esse cenário ainda está bloqueado.")
		return
	# clear world
	for child in world.get_children():
		child.queue_free()
	var path: String = scene_map[scene_id]
	var packed = load(path)
	if packed == null:
		push_warning("Não foi possível carregar: " + path)
		return
	var inst = packed.instantiate()
	inst.name = scene_id
	world.add_child(inst)
	GameManager.register_scene(inst, scene_id)
	SaveManager.data["current_scene"] = scene_id
	SaveManager.save()
	if ui and ui.has_method("on_scene_changed"):
		ui.call("on_scene_changed", scene_id)
