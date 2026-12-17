extends Node2D

@onready var laylay: LayLay = $LayLay
@onready var ball: Node2D = $Ball
@onready var hoop_target: Marker2D = $HoopTarget
@onready var ball_home: Marker2D = $BallHome

func _ready() -> void:
	GameManager.register_scene(self, "court")
	if ball and ball_home:
		ball.global_position = ball_home.global_position

func command_pick_ball() -> bool:
	if ball == null or laylay == null:
		return false
	if laylay.has_ball:
		return true
	var target_x = ball.global_position.x - 40
	await laylay.walk_to(target_x, 0.8)
	laylay.pick_up_ball(ball)
	return true

func command_dunk() -> bool:
	if laylay == null:
		return false
	if not laylay.has_ball:
		var ok = await command_pick_ball()
		if not ok:
			return false
		await get_tree().create_timer(0.2).timeout
	var target = hoop_target.global_position if hoop_target else Vector2(1080, 300)
	await laylay.do_dunk(ball, target)
	await get_tree().create_timer(0.3).timeout
	_reset_ball()
	return true

func _reset_ball() -> void:
	if ball == null or ball_home == null:
		return
	if laylay != null and laylay.has_ball:
		return
	if ball.get_parent() != self:
		ball.reparent(self)
	var t := create_tween()
	t.tween_property(ball, "global_position", ball_home.global_position, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
