extends Node2D
class_name LayLay

signal action_finished(action: String)

const TEX_IDLE := preload("res://assets/characters/laylay/laylay_idle.svg")
const TEX_DYNAMIC := preload("res://assets/characters/laylay/laylay_dynamic.svg")

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite
@onready var ball_anchor: Marker2D = $BallAnchor
@onready var speech_bubble: Label = $SpeechBubble

var has_ball := false
var base_position: Vector2
var is_busy := false

func _ready() -> void:
	base_position = global_position
	GameManager.register_laylay(self)
	if speech_bubble:
		speech_bubble.visible = false
	play_idle()

func _exit_tree() -> void:
	GameManager.unregister_laylay(self)

func play_action(action_name: String) -> void:
	match action_name:
		"jump":
			await do_jump()
		"dance":
			await do_dance()
		"talk":
			await do_talk()
		"pick_ball":
			pass
		"dunk":
			pass
		_:
			play_idle()

func set_pose(pose: String) -> void:
	if sprite == null:
		return
	if pose == "dynamic":
		sprite.texture = TEX_DYNAMIC
	else:
		sprite.texture = TEX_IDLE

func play_idle() -> void:
	set_pose("idle")
	if anim and anim.has_animation("idle"):
		anim.play("idle")
	else:
		# simple idle tween
		var t := create_tween()
		t.tween_property(sprite, "scale", Vector2(1.0, 1.02), 0.4)
		t.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.4)

func do_talk() -> void:
	if is_busy:
		return
	is_busy = true
	if anim and anim.has_animation("talk"):
		anim.play("talk")
		await anim.animation_finished
	else:
		var t := create_tween()
		t.tween_property(sprite, "rotation_degrees", -4.0, 0.1)
		t.tween_property(sprite, "rotation_degrees", 4.0, 0.1)
		t.tween_property(sprite, "rotation_degrees", 0.0, 0.1)
		await t.finished
	is_busy = false
	play_idle()

func do_jump() -> void:
	if is_busy:
		return
	is_busy = true
	set_pose("dynamic")
	var start_y := position.y
	var t := create_tween()
	t.tween_property(self, "position:y", start_y - 120, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sprite, "scale", Vector2(0.95, 1.08), 0.2)
	t.tween_property(self, "position:y", start_y, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(sprite, "scale", Vector2(1.05, 0.95), 0.1)
	t.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.1)
	await t.finished
	is_busy = false
	play_idle()
	action_finished.emit("jump")

func do_dance() -> void:
	if is_busy:
		return
	is_busy = true
	set_pose("dynamic")
	var t := create_tween()
	for i in range(4):
		var dir := -1.0 if i % 2 == 0 else 1.0
		t.tween_property(sprite, "rotation_degrees", 8.0 * dir, 0.12)
		t.parallel().tween_property(self, "position:y", position.y - 10, 0.12)
		t.tween_property(self, "position:y", base_position.y, 0.12)
	t.tween_property(sprite, "rotation_degrees", 0.0, 0.1)
	await t.finished
	is_busy = false
	play_idle()
	action_finished.emit("dance")

func walk_to(target_global_x: float, duration: float = 0.8) -> void:
	set_pose("dynamic")
	var t := create_tween()
	t.tween_property(self, "global_position:x", target_global_x, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# little bob
	var bob := create_tween()
	bob.set_loops(int(duration / 0.2))
	bob.tween_property(sprite, "position:y", -6, 0.1)
	bob.tween_property(sprite, "position:y", 0, 0.1)
	await t.finished
	bob.kill()
	sprite.position.y = 0
	set_pose("idle")
	base_position = global_position

func pick_up_ball(ball: Node2D) -> void:
	if ball == null:
		return
	has_ball = true
	ball.reparent(self)
	ball.position = ball_anchor.position
	ball.z_index = 5

func do_dunk(ball: Node2D, hoop_target: Vector2) -> void:
	if is_busy:
		return
	is_busy = true
	set_pose("dynamic")
	# move to hoop
	var start := global_position
	await walk_to(hoop_target.x - 70, 0.7)
	# jump up
	var jump_t := create_tween()
	jump_t.tween_property(self, "global_position:y", hoop_target.y + 40, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	jump_t.parallel().tween_property(sprite, "scale", Vector2(0.95, 1.08), 0.2)
	await jump_t.finished
	# throw ball to hoop
	if ball != null and has_ball:
		ball.reparent(get_parent())
		var throw_t := create_tween()
		throw_t.tween_property(ball, "global_position", hoop_target, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await throw_t.finished
		# drop ball down
		var drop := create_tween()
		drop.tween_property(ball, "global_position:y", start.y + 70, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		await drop.finished
		has_ball = false
	# land
	var land := create_tween()
	land.tween_property(self, "global_position", start, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	land.parallel().tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.2)
	await land.finished
	base_position = global_position
	is_busy = false
	play_idle()
	action_finished.emit("dunk")

func show_speech(text: String) -> void:
	if speech_bubble == null:
		return
	speech_bubble.text = text
	speech_bubble.visible = true
	speech_bubble.modulate.a = 1.0
	var t := create_tween()
	t.tween_interval(2.5)
	t.tween_property(speech_bubble, "modulate:a", 0.0, 0.4)
	t.tween_callback(func(): speech_bubble.visible = false)
