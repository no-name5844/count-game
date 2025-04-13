extends Node
class_name SceneManager

signal scene_changed(new_scene)

var current_scene: Node
var scene_stack := []

func change_scene(new_scene: PackedScene):
	# 移除当前场景
	if current_scene:
		current_scene.queue_free()
		scene_stack.pop_back()
	
	# 加载新场景
	current_scene = new_scene.instantiate()
	get_tree().root.add_child(current_scene)
	scene_stack.push_back(current_scene)
	
	# 发送场景变化信号
	scene_changed.emit(current_scene)

func push_scene(new_scene: PackedScene):
	# 暂停当前场景
	if current_scene:
		current_scene.set_process(false)
	
	# 加载叠加场景
	var overlay_scene = new_scene.instantiate()
	get_tree().root.add_child(overlay_scene)
	scene_stack.push_back(overlay_scene)
	current_scene = overlay_scene

func pop_scene():
	if scene_stack.size() > 1:
		# 移除当前场景
		var old_scene = scene_stack.pop_back()
		old_scene.queue_free()
		
		# 恢复上一个场景
		current_scene = scene_stack.back()
		current_scene.set_process(true)
