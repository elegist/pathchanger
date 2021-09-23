extends Particles2D

signal emitted()

func _ready() -> void:
	yield(get_tree().create_timer(lifetime), "timeout")
	emit_signal("emitted")


func _on_Dust_emitted() -> void:
	queue_free()
