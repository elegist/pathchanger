extends Node

const SCENE_CHANGE_SIGNAL := &"scene_change_requested"

var _is_changing := false

@onready var _current_scene: Node = $TitleScreen

func _ready() -> void:
	_watch(_current_scene)

func change_scene(scene_path: String) -> void:
	if _is_changing:
		return
	
	var packed := _load_scene(scene_path)
	
	if packed == null:
		return
	
	_is_changing = true
	
	_swap_to.call_deferred(packed)

func _swap_to(packed: PackedScene) -> void:
	var next_scene := packed.instantiate()
	if is_instance_valid(_current_scene):
		remove_child(_current_scene)
		_current_scene.queue_free()
	
	add_child(next_scene)
	_current_scene = next_scene
	_watch(next_scene)
	_is_changing = false 

func _load_scene(scene_path: String) -> PackedScene:
	if scene_path.is_empty():
		push_error("Scene change requested without a target. Set 'Next Scene' in the Inspector.")
		return null
	
	if not ResourceLoader.exists(scene_path, "PackedScene"):
		push_error("Scene change failed: No scene at '%s'." % scene_path)
		return null
	
	var packed := load(scene_path) as PackedScene
	if packed == null or not packed.can_instantiate():
		push_error("Scene change failed: '%s' is not a usable scene." % scene_path)
		return null
	
	return packed

func _watch(scene: Node) -> void:
	if scene.has_signal(SCENE_CHANGE_SIGNAL):
		scene.connect(SCENE_CHANGE_SIGNAL, change_scene)
