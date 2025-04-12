class_name WorldConfigResource
extends Resource

@export var world_seed: int = 0
@export var chunk_size: Vector2i = Vector2i(16, 16)
@export var tile_size: int = 8
@export var initial_county_count: int = 20
@export var default_county_settings: CountyConfig
@export var terrain_data: TerrainDataResource
