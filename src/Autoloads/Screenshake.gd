extends Node

var intensity = 0.0
var duration = 0.0

enum Type {Random, Sine, Noise}
var type = Type.Random

var noise : OpenSimplexNoise

func _ready() -> void:
	noise = OpenSimplexNoise.new()
	noise.seed = randi()
	noise.octaves = 4
	noise.period = 20
	noise.persistence = 0.8

func start(p_intensity, p_duration, p_type = Type.Random):
	if p_intensity > intensity && p_duration > duration:
		intensity = p_intensity
		duration = p_duration
		type = p_type

func _process(delta: float) -> void:
	if get_tree().current_scene.name == "MainMenu":
		return
	
	var camera = get_tree().current_scene.get_node("Player").get_node("Camera2D")
	
	if duration <= 0:
		camera.offset = Vector2.ZERO
		intensity = 0.0
		duration = 0.0
		return
	
	duration = duration - delta
	
	var offset = Vector2.ZERO
	
	match type:
		Type.Random:
			offset = Vector2(randf(), randf()) * intensity
		Type.Sine:
			offset = Vector2(sin(OS.get_ticks_msec() * 0.03), sin(OS.get_ticks_msec() * 0.03)) * intensity
		Type.Noise:
			var noise_value_x = noise.get_noise_1d(OS.get_ticks_msec() * 0.1)
			var noise_value_y = noise.get_noise_1d(OS.get_ticks_msec() * 0.1 + 100.0)
			offset = Vector2(noise_value_x, noise_value_y) * intensity * 2.0
	
	camera.offset = offset
