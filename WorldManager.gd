# res://scripts/world_manager.gd
extends Node2D
class_name WorldManager

@export var terrain_config: TerrainConfig
@export var world_config: WorldConfig
@export var County_config: CountyConfig

@onready var state_machine: GameStateManager = $GameStateManager
@onready var terrain: TerrainGenerator = $TerrainGenerator
@onready var counties: CountyManager = $CountyManager

var _current_year := 1
var _current_month := 1

func _ready():
	initialize_world()

func initialize_world():
	var world_seed = Time.get_unix_time_from_system()
	
	# 创建噪声对象
	var noise = FastNoiseLite.new()
	noise.seed = world_seed
	noise.frequency=0.005
	# 从配置获取参数
	var map_size = Vector2i(320, 240) if not terrain_config else terrain_config.map_size
	var tile_size = 8 if not terrain_config else terrain_config.tile_size
	var thresholds = [0.0, 0.3, 0.35, 0.4, 0.6, 0.8,0.95] if not terrain_config else terrain_config.thresholds
	var gradient:Gradient=preload("res://resources/textures/terrain_gradien.tres") if not terrain_config else  terrain_config.terrain_gradient
	# 正确初始化地形
	terrain.generate_terrain(noise, map_size, tile_size,gradient, terrain)
	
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
