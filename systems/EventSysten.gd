extends Node
class_name EventSystem

# 事件信号定义
signal game_event_triggered(event_name: String, event_data)

# 单例实例
static var instance: EventSystem

func _ready():
	if instance != null:
		push_error("Multiple EventSystem instances detected!")
		queue_free()
		return
	instance = self

# 触发事件
static func emit_event(event_name: String, event_data = null) -> void:
	if instance:
		instance.game_event_triggered.emit(event_name, event_data)
	else:
		push_error("EventSystem instance not found when emitting event: " + event_name)

# 连接事件监听
static func connect_event(event_name: String, callable: Callable) -> void:
	if instance:
		instance.game_event_triggered.connect(
			func(name: String, data):
				if name == event_name:
					callable.call(data),
		CONNECT_ONE_SHOT
		)
	else:
		push_error("EventSystem instance not found when connecting event: " + event_name)
