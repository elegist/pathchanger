extends Area2D

onready var sprite = $Sprite
onready var static_body = $StaticBody2D
onready var respawn_timer = $RespawnTimer
onready var animation_player = $AnimationPlayer

func _ready() -> void:
	animation_player.play("idle")

func _on_BreakingPlatform_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		animation_player.play("break")
		yield(animation_player, "animation_finished")
		sprite.visible = false
		static_body.set_collision_layer_bit(2, false)
		set_collision_layer_bit(2, false)
		respawn_timer.start()


func _on_RespawnTimer_timeout() -> void:
	sprite.visible = true
	animation_player.play("respawn")
	yield(animation_player, "animation_finished")
	static_body.set_collision_layer_bit(2, true)
	set_collision_layer_bit(2, true)
	animation_player.play("idle")
