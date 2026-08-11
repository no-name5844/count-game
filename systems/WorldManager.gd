# WorldManager.gd
# 世界管理系统，负责游戏世界的整体管理和协调
# 主要功能包括：
# - 世界初始化和配置加载
# - 地形生成和更新
# - 游戏时间推进
# - 经济/军事/外交系统更新
# - 游戏数据保存和加载

extends Node2D
class_name WorldManager

# 配置 ======================================================

# 地形配置资源
var terrain_config: TerrainConfig
# 世界配置资源
var world_config: WorldConfig
# 县配置资源
var county_config: CountyConfig
# 游戏数据保存路径
var path:String="res://data/GameData.tres"
# 游戏数据实例
var data: GameData

# 子系统引用 ================================================

# 事件系统实例
@onready var event_system: EventSystem = $EventSystem
# 游戏状态机实例
@onready var state_machine: GameStateManager = $GameStateManager
# 地形生成器实例
@onready var terrain: TerrainGenerator = $TerrainGenerator
# 县管理系统实例
@onready var counties: CountyManager = $CountyManager

# 生命周期 ==================================================

# 场景就绪时初始化
func _ready():
	# 加载或创建游戏数据
	if ResourceLoader.exists(path):
		data = load(path) as GameData
	else:
		data = GameData.new()
	
	# 加载配置资源
	terrain_config = load("res://config/TerrainConfig.tres") as TerrainConfig
	world_config = load("res://config/WorldConfig.tres") as WorldConfig
	county_config = load("res://config/CountyConfig.tres") as CountyConfig
	
	# 配置加载失败处理
	if not terrain_config:
		push_error("Failed to load TerrainConfig")
		terrain_config = TerrainConfig.new()
	if not world_config:
		push_error("Failed to load WorldConfig") 
		world_config = WorldConfig.new()
	if not county_config:
		push_error("Failed to load CountyConfig")
		county_config = CountyConfig.new()
		
	# 子系统验证
	assert(event_system != null, "EventSystem实例未找到")
	
	# 初始化世界
	if data.terrain_data == {}:
		initialize_world()
		data.terrain_data = terrain.serialize()
	else:
		# 加载已有游戏时的UI处理
		terrain.visible = false
		counties.visible = false
		$UIManager/DialogContainer.visible = true
	
	# 信号连接
	terrain.terrain_clicked.connect(_on_terrain_click)
	state_machine.change_state(GameStateManager.State.UNSTARTED)

# 游戏状态 =================================================

# 当前年份
var _current_year := 1
# 当前月份
var _current_month := 1

# 地形交互 =================================================

# 地形点击事件处理
# @param data 包含点击位置等信息的字典
func _on_terrain_click(data: Dictionary):
	if not is_instance_valid(terrain):
		return
		
	print(data)
	if data.get("is_within_bounds", false):
		var county = counties.get_county_at_position(data.pos_index)
		if county:
			$UIManager.open_county_menu(county)

# 世界生成 =================================================

# 重新生成地形
func regenerate_terrain():
	# 使用当前时间作为随机种子
	var world_seed = Time.get_unix_time_from_system()
	var noise = MyCustomNoise.new()
	noise.MCN_set_seed(world_seed)
	
	# 获取配置参数或使用默认值
	var map_size = Vector2i(320, 240) if not terrain_config else terrain_config.map_size
	var tile_size = 8 if not terrain_config else terrain_config.tile_size
	var thresholds = [0.0, 0.3, 0.35, 0.4, 0.6, 0.8,0.95] if not terrain_config else terrain_config.thresholds
	var gradient = terrain_config.terrain_gradient if terrain_config else preload("res://resources/textures/terrain_gradient.tres")
	
	# 生成地形和初始县
	terrain.generate_terrain(noise, map_size, tile_size, gradient, terrain, thresholds)
	counties.generate_initial_countries(world_seed, world_config.initial_county_count if world_config else 10)

# 初始化世界
func initialize_world():
	regenerate_terrain()

# 时间系统 =================================================

# 推进游戏时间
func advance_time():
	_current_month += 1
	if _current_month > 12:
		_current_month = 1
		_current_year += 1
	
	# 更新各系统
	_update_economy()
	_update_military()
	_update_diplomacy()

# 更新经济系统
func _update_economy():
	for county in counties.get_active_counties():
		county.update_economy()

# 更新军事系统
func _update_military():
	for county in counties.get_active_counties():
		county.update_military()

# 更新外交关系
func _update_diplomacy():
	counties.resolve_diplomatic_relations()

# UI交互 ==================================================

# 确认按钮按下处理
func _on_confirm_yes_button_pressed() -> void:
	regenerate_terrain()
	$UIManager/DialogContainer.visible = false
	terrain.visible = true
	counties.visible = true

# 取消按钮按下处理
func _on_confirm_no_button_pressed() -> void:
	terrain.deserialize(data.terrain_data)
	$UIManager/DialogContainer.visible = false
	terrain.visible = true
	counties.visible = true

# 输入处理 =================================================

# 处理输入事件
func _input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		save_game()
		get_tree().quit()

# 数据持久化 ===============================================

# 保存游戏数据
func save_game():
	# 保存地形数据
	data.terrain_data = terrain.serialize()
	data.save_to_file()
