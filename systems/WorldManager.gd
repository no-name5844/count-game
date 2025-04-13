# res://scripts/world_manager.gd
extends Node2D
class_name WorldManager

var terrain_config: TerrainConfig
var world_config: WorldConfig
var county_config: CountyConfig




@onready var event_system: EventSystem = $EventSystem
@onready var state_machine: GameStateManager = $GameStateManager
@onready var terrain: TerrainGenerator = $TerrainGenerator
@onready var counties: CountyManager = $CountyManager

func _ready():
	terrain_config = load("res://config/TerrainConfig.tres") as TerrainConfig
	world_config = load("res://config/WorldConfig.tres") as WorldConfig
	county_config = load("res://config/CountyConfig.tres") as CountyConfig
	
	if not terrain_config:
		push_error("Failed to load TerrainConfig")
		terrain_config = TerrainConfig.new()
	if not world_config:
		push_error("Failed to load WorldConfig") 
		world_config = WorldConfig.new()
	if not county_config:
		push_error("Failed to load CountyConfig")
		county_config = CountyConfig.new()
		
	assert(event_system != null, "EventSystem实例未找到")
	if not terrain_config:
		push_error("Using default TerrainConfig")
	if not world_config:
		push_error("Using default WorldConfig")
	if not county_config:
		push_error("Using default CountyConfig")
	initialize_world()
	terrain.terrain_clicked.connect(_on_terrain_click)
	state_machine.change_state(GameStateManager.State.UNSTARTED)

var _current_year := 1
var _current_month := 1



func _on_terrain_click(data: Dictionary):
	print(data)
	if data.is_within_bounds:
		var county = counties.get_county_at_position(data.pos_index)
		if county:
			$UIManager.open_county_menu(county)

func initialize_world():
	var world_seed = Time.get_unix_time_from_system()
	
	# 创建自定义噪声对象
	var noise = MyCustomNoise.new()
	noise.MCN_set_seed(world_seed)
	
	# 从配置获取参数
	var map_size = Vector2i(320, 240) if not terrain_config else terrain_config.map_size
	var tile_size = 8 if not terrain_config else terrain_config.tile_size
	var thresholds = [0.0, 0.3, 0.35, 0.4, 0.6, 0.8,0.95] if not terrain_config else terrain_config.thresholds
	var gradient: Gradient
	if terrain_config and terrain_config.terrain_gradient:
		gradient = terrain_config.terrain_gradient
	else:
		push_warning("Using fallback terrain gradient")
		gradient = preload("res://resources/textures/terrain_gradient.tres")
		if not gradient:
			push_error("Failed to load fallback terrain gradient")
			return
	
	# 使用优化后的地形生成方法
	var world_noise = noise.generate_world_noise(map_size.x, map_size.y)
	terrain.generate_terrain(noise, map_size, tile_size, gradient, terrain, thresholds)
	
	# 打印世界生成统计信息
	print("World generation stats: ", world_noise["stats"])
	# 初始化国家
	var initial_count = 10
	if world_config:
		initial_count = world_config.initial_county_count
	counties.generate_initial_countries(world_seed, initial_count)

func advance_time():
	_current_month += 1
	if _current_month > 12:
		_current_month = 1
		_current_year += 1
	

	_update_economy()
	_update_military()
	_update_diplomacy()

func _update_economy():
	for county in counties.get_active_counties():
		county.update_economy()

func _update_military():
	for county in counties.get_active_counties():
		county.update_military()

func _update_diplomacy():
	counties.resolve_diplomatic_relations()
