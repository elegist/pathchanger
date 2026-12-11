extends Area2D

const PLATFORM_LAYER := 3

var _is_broken := false

@onready var sprite: Sprite2D = $Sprite
@onready var static_body: StaticBody2D = $StaticBody2D
@onready var respawn_timer: Timer = $RespawnTimer
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	animation_player.play("idle")


func _on_BreakingPlatform_body_entered(body: Node2D) -> void:
	if _is_broken or not body.is_in_group("player"):
		return
	_is_broken = true
	animation_player.play("break")
	await animation_player.animation_finished
	sprite.visible = false
	static_body.set_collision_layer_value(PLATFORM_LAYER, false)
	respawn_timer.start()


func _on_RespawnTimer_timeout() -> void:
	sprite.visible = true
	animation_player.play("respawn")
	await animation_player.animation_finished
	static_body.set_collision_layer_value(PLATFORM_LAYER, true)
	animation_player.play("idle")
	_is_broken = false
