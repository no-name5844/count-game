extends Resource
class_name TerrainConfig

@export var height_scale: float = 100.0
@export var terrain_gradient: Gradient=preload("res://resources/textures/terrain_gradien.tres")
@export var noise_settings: Dictionary = {
	"octaves": 4,
	"period": 200.0,
	"persistence": 0.5
}
