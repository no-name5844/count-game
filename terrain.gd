extends Node2D
class_name TerrainBit
#region 新建代码区域

@export var terrain_thresholds: Array = [0, 0.3, 0.35, 0.4, 0.6, 0.8, 0.95]

enum TERRAIN_TYPE {
	DEEP_SEA,
	SEA,
	SAND,
	GRASS,
	FOREST,
	MOUNTAIN,
	SNOW_MOUNTAIN
}

# 颜色常量
const DEEP_SEA_COLOR := Color("#1a237e")
const SEA_COLOR := Color("#1976d2")
const SAND_COLOR := Color("#ffe082")
const GRASS_COLOR := Color("#7cb342")
const FOREST_COLOR := Color("#2e7d32")
const MOUNTAIN_COLOR := Color("#757575")
const SNOW_MOUNTAIN_COLOR := Color("#fafafa")

const COLOR_MAP := {
	DEEP_SEA_COLOR: TERRAIN_TYPE.DEEP_SEA,
	SEA_COLOR: TERRAIN_TYPE.SEA,
	SAND_COLOR: TERRAIN_TYPE.SAND,
	GRASS_COLOR: TERRAIN_TYPE.GRASS,
	FOREST_COLOR: TERRAIN_TYPE.FOREST,
	MOUNTAIN_COLOR: TERRAIN_TYPE.MOUNTAIN,
	SNOW_MOUNTAIN_COLOR: TERRAIN_TYPE.SNOW_MOUNTAIN
}

const TERRAIN_COLORS := {
	TERRAIN_TYPE.DEEP_SEA: DEEP_SEA_COLOR,
	TERRAIN_TYPE.SEA: SEA_COLOR,
	TERRAIN_TYPE.SAND: SAND_COLOR,
	TERRAIN_TYPE.GRASS: GRASS_COLOR,
	TERRAIN_TYPE.FOREST: FOREST_COLOR,
	TERRAIN_TYPE.MOUNTAIN: MOUNTAIN_COLOR,
	TERRAIN_TYPE.SNOW_MOUNTAIN: SNOW_MOUNTAIN_COLOR
}

var color_rect: ColorRect
var button: Button
var terrain_type: TERRAIN_TYPE
#endregion

#region 新建代码区域
func _init(type: TERRAIN_TYPE, pos: Vector2) -> void:
	color_rect = ColorRect.new()
	button = Button.new()
	position = pos
	
	terrain_type = type
	color_rect.color = TERRAIN_COLORS[type]
	color_rect.size = Vector2(8, 8)
	
	button.visible = false
	button.custom_minimum_size = Vector2(8, 8)
	
	add_child(color_rect)
	add_child(button)

static func create(type: TERRAIN_TYPE, pos: Vector2) -> TerrainBit:
	return TerrainBit.new(type, pos)

static func copy_from(existing: TerrainBit) -> TerrainBit:
	return TerrainBit.new(existing.terrain_type, existing.position)

func _get_terrain_name(type: TERRAIN_TYPE) -> String:
	var key = TERRAIN_TYPE.keys()[type]
	return key.capitalize()

signal terrain_type_changed(old_type: TERRAIN_TYPE, new_type: TERRAIN_TYPE)

func set_terrain_type(new_type: TERRAIN_TYPE) -> void:
	var old_type = terrain_type
	terrain_type = new_type
	color_rect.color = TERRAIN_COLORS[new_type]
	emit_signal("terrain_type_changed", old_type, new_type)
#endregion
