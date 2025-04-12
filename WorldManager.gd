# res://scripts/world_manager.gd
extends Node2D
class_name WorldManager

@export var terrain_config: TerrainConfig
@export var world_config: WorldConfig
@export var country_config: CountryConfig

@onready var state_machine: GameStateManager = $GameStateManager
@onready var terrain: TerrainGenerator = $TerrainGenerator
@onready var countries: CountryManager = $CountryManager

var _current_year := 1
var _current_month := 1

func _ready():
	initialize_world()

func initialize_world():
	var world_seed = Time.get_unix_time_from_system()
	terrain.initialize(world_seed)
	countries.generate_initial_countries(world_seed)

func advance_time():
	_current_month += 1
	if _current_month > 12:
		_current_month = 1
		_current_year += 1
	
	_update_economy()
	_update_military()
	_update_diplomacy()

func _update_economy():
	for country in countries.get_active_countries():
		country.update_economy()

func _update_military():
	for country in countries.get_active_countries():
		country.update_military()

func _update_diplomacy():
	countries.resolve_diplomatic_relations()
