extends Resource
class_name CountyConfig

# County properties
@export var region_colors: Array[Color] = [
	Color(0.8, 0.2, 0.2),
	Color(0.2, 0.8, 0.2), 
	Color(0.2, 0.2, 0.8)
]
@export var default_relations: Dictionary = {
	"allied": 50,
	"neutral": 0,
	"hostile": -50
}

# County properties
@export var county_name: String = ""
@export var county_color: Color = Color.WHITE
@export var region_data: RegionData
@export var terrain_type: int = 0

func duplicate_config() -> CountyConfig:
	var copy = duplicate() as CountyConfig
	copy.region_data = region_data.duplicate()
	return copy
