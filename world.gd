extends Node2D
class_name WorldGenerator
@export var terrain_thresholds: Array = [0, 0.3, 0.35, 0.4, 0.5, 0.7, 0.85]
@export var chunk_size := Vector2i(16, 16)      # 修复Vector2i初始化
@export var tile_size := 8                      
@export var load_radius := 3                    
var terrain:Array=[]

# 统一使用FastNoiseLite的正确名称（修复第38、40行）
var noise :FastNoiseLite= FastNoiseLite.new()
var country_noise := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()

# 添加map_size声明（修复116、117行）
@export var map_size := Vector2i(240, 135)
var terrain_data:Array=[{}]
# 运行时数据
var active_chunks := {}
var countries := []
var player_last_chunk := Vector2i(-999, -999)

func _ready() -> void:
	rng.seed = Time.get_unix_time_from_system()
	rng.state=-Time.get_unix_time_from_system()
	print(rng.randi())
	noise.noise_type=FastNoiseLite.TYPE_PERLIN
	noise.seed=rng.randi()
	$terrain.generate_terrain(noise,map_size,tile_size,terrain_thresholds)
	terrain_data=$terrain.get_terrain_data()



func hieght_to_terrain(hieght)->TerrainBit.TERRAIN_TYPE:
	var a=[TerrainBit.TERRAIN_TYPE.DEEP_SEA,
	TerrainBit.TERRAIN_TYPE.SEA,
	TerrainBit.TERRAIN_TYPE.SAND,
	TerrainBit.TERRAIN_TYPE.GRASS,
	TerrainBit.TERRAIN_TYPE.FOREST,
	TerrainBit.TERRAIN_TYPE.MOUNTAIN,
	TerrainBit.TERRAIN_TYPE.SNOW_MOUNTAIN]
	for i in terrain_thresholds.size():
		if hieght>=terrain_thresholds[i]:
			if i==terrain_thresholds.size():
				return a[i]
			elif hieght<terrain_thresholds[i+1] :
				return a[i]
	return TerrainBit.TERRAIN_TYPE.DEEP_SEA
#region 国家生成系统
func generate_countries(count: int) -> void:
	var points := generate_voronoi_points(count)
	# ...其余代码...

func generate_voronoi_points(count: int) -> Array:
	var points := []
	for i in count:
		# 修复Vector2i的初始化（第91行）
		points.append(Vector2(
			rng.randi_range(0, map_size.x * tile_size),
			rng.randi_range(0, map_size.y * tile_size)
		))
	return points
#endregion
