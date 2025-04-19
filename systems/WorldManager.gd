# res://scripts/world_manager.gd
extends Node2D
class_name WorldManager

var terrain_config: TerrainConfig
var world_config: WorldConfig
var county_config: CountyConfig
var  path:String="res://data/GameData.tres"
var data: GameData


@onready var event_system: EventSystem = $EventSystem
@onready var state_machine: GameStateManager = $GameStateManager
@onready var terrain: TerrainGenerator = $TerrainGenerator
@onready var counties: CountyManager = $CountyManager

func _ready():
	if ResourceLoader.exists(path):
		data = load(path) as GameData
	else:
		data = GameData.new()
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
	if data.terrain_data == {}:
		
		initialize_world()
		data.terrain_data = terrain.serialize()
	else :
		terrain.visible = false
		counties.visible = false
		$UIManager/DialogContainer.visible = true
		

	terrain.terrain_clicked.connect(_on_terrain_click)
	state_machine.change_state(GameStateManager.State.UNSTARTED)

var _current_year := 1
var _current_month := 1



func _on_terrain_click(data: Dictionary):
	if not is_instance_valid(terrain):
		return
		
	print(data)
	if data.is_within_bounds:
		var county = counties.get_county_at_position(data.pos_index)
		if county:
			$UIManager.open_county_menu(county)

func regenerate_terrain():
	var world_seed = Time.get_unix_time_from_system()
	var noise = MyCustomNoise.new()
	noise.MCN_set_seed(world_seed)
	
	var map_size = Vector2i(320, 240) if not terrain_config else terrain_config.map_size
	var tile_size = 8 if not terrain_config else terrain_config.tile_size
	var thresholds = [0.0, 0.3, 0.35, 0.4, 0.6, 0.8,0.95] if not terrain_config else terrain_config.thresholds
	var gradient = terrain_config.terrain_gradient if terrain_config else preload("res://resources/textures/terrain_gradient.tres")
	
	terrain.generate_terrain(noise, map_size, tile_size, gradient, terrain, thresholds)
	counties.generate_initial_countries(world_seed, world_config.initial_county_count if world_config else 10)

func initialize_world():
	regenerate_terrain()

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


func _on_confirm_yes_button_pressed() -> void:
	regenerate_terrain()
	$UIManager/DialogContainer.visible = false
	terrain.visible = true
	counties.visible = true
	pass # Replace with function body.


func _on_confirm_no_button_pressed() -> void:
	terrain.deserialize(data.terrain_data)
	$UIManager/DialogContainer.visible = false
	terrain.visible = true
	counties.visible = true

func _input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		save_game()
		get_tree().quit()

func save_game():
	# 保存地形数据
	data.terrain_data = terrain.serialize()
	data.save_to_file()
