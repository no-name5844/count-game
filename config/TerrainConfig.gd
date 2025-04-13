class_name TerrainConfig
extends Resource

@export var map_size: Vector2i = Vector2i(320, 240)
@export var tile_size: int = 8
@export var height_scale: float = 100.0
@export var terrain_gradient: Gradient
@export var noise_settings: Dictionary = {
	"octaves": 4,
	"period": 200.0,
	"persistence": 0.5
}
@export var thresholds:Array=[0.0, 0.3, 0.35, 0.4, 0.6, 0.8,0.95] 
