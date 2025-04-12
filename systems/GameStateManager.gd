extends Node
class_name GameStateManager

# 游戏状态枚举
enum State {
	INITIALIZING,
	UNSTARTED,
	WILL_START,
	STARTED,
	MAIN_MENU,
	PLAYING,
	PAUSED,
	GAME_OVER,
	QUITTING
}

# 配置资源引用
@export var terrain_config: Resource
@export var world_config: Resource
@export var County_config: Resource

func _ready():
	if instance != null:
		push_error("Multiple GameStateManager instances detected!")
		queue_free()
		return
	instance = self
	EventSystem.connect_event("change_state", _on_state_change_request)
	
	# 验证配置资源
	_validate_config_resources()

# 验证配置资源
func _validate_config_resources():
	if not terrain_config:
		push_error("Terrain config resource not assigned!")
	if not world_config:
		push_error("World config resource not assigned!")
	if not County_config:
		push_warning("County config resource not assigned (optional)")

# 当前游戏状态
var current_state: State = State.INITIALIZING
# 上一个游戏状态
var previous_state: State

# 单例实例
static var instance: GameStateManager

# 请求改变状态
static func change_state(new_state: State) -> void:
	if instance:
		EventSystem.emit_event("change_state", new_state)
	else:
		push_error("GameStateManager instance not found when changing state")

# 处理状态改变请求
func _on_state_change_request(new_state: State) -> void:
	if new_state == current_state:
		return
		
	# 验证状态转换是否合法
	if not _is_valid_transition(new_state):
		push_error("Invalid state transition from %s to %s" % [State.keys()[current_state], State.keys()[new_state]])
		return
		
	# 执行状态改变
	previous_state = current_state
	current_state = new_state
	
	# 触发状态改变事件
	EventSystem.emit_event("state_changed", {
		"previous_state": previous_state,
		"new_state": current_state
	})
	
	# 调用状态处理函数
	_handle_state_change()

# 检查状态转换是否合法
func _is_valid_transition(new_state: State) -> bool:
	match current_state:
		State.INITIALIZING:
			return new_state == State.UNSTARTED
		State.UNSTARTED:
			return new_state in [State.WILL_START, State.MAIN_MENU]
		State.WILL_START:
			return new_state == State.STARTED
		State.STARTED:
			return new_state == State.MAIN_MENU
		State.MAIN_MENU:
			return new_state in [State.PLAYING, State.QUITTING]
		State.PLAYING:
			return new_state in [State.PAUSED, State.GAME_OVER]
		State.PAUSED:
			return new_state in [State.PLAYING, State.MAIN_MENU]
		State.GAME_OVER:
			return new_state in [State.MAIN_MENU, State.QUITTING]
		_:
			return false

# 状态处理函数
func _handle_state_change():
	match current_state:
		State.UNSTARTED:
			show_main_menu()
		State.STARTED:
			show_game_ui()
		State.WILL_START:
			show_setup_ui()

func show_main_menu():
	# 清除现有UI
	_clear_ui()
	# 加载主菜单
	var main_menu = preload("res://scenes/ui/MainMenu.tscn").instantiate()
	get_tree().root.add_child(main_menu)

func show_game_ui():
	# 清除现有UI
	_clear_ui()
	# 加载游戏UI
	var game_ui = preload("res://scenes/ui/GameUI.tscn").instantiate()
	get_tree().root.add_child(game_ui)

func show_setup_ui():
	# 清除现有UI
	_clear_ui()
	# 加载设置UI
	var setup_ui = preload("res://scenes/ui/SetupUI.tscn").instantiate()
	get_tree().root.add_child(setup_ui)

# 清除所有UI节点
func _clear_ui():
	for child in get_tree().root.get_children():
		if child is Control:
			child.queue_free()
