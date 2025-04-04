extends Node2D
class_name WorldGenerator
const TerrainChunk = preload("res://TerrainChunk.gd")
# 配置参数
@export var chunk_size := Vector2i(16, 16)      # 修复Vector2i初始化
@export var tile_size := 8                      
@export var load_radius := 3                    
@export var terrain_gradient : Gradient        
@export var country_colors : Gradient          

# 统一使用FastNoiseLite的正确名称（修复第38、40行）
var noise := FastNoiseLite.new()
var country_noise := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()

# 添加map_size声明（修复116、117行）
@export var map_size := Vector2i(150, 100)

# 运行时数据
var active_chunks := {}
var countries := []
var player_last_chunk := Vector2i(-999, -999)

func _ready() -> void:
	rng.seed = Time.get_unix_time_from_system()
	configure_noise()    
	generate_countries(8)
	update_terrain(Vector2i.ZERO)

#region 地形系统
func configure_noise() -> void:
	# 修复FastNoiseLite类型名称（第38、40行）
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.005
	noise.fractal_octaves = 4
	
	country_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	country_noise.frequency = 0.02
	country_noise.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN

# 添加缺失的函数（修复第44行）
func calculate_loading_chunks(center: Vector2i) -> Array:
	var to_load : Array[Vector2i] = []
	for dx in range(-load_radius, load_radius + 1):
		for dy in range(-load_radius, load_radius + 1):
			to_load.append(center + Vector2i(dx, dy))
	return to_load

func update_terrain(center_chunk: Vector2i) -> void:
	var to_load : Array[Vector2i] = calculate_loading_chunks(center_chunk) # 显式声明类型
	manage_chunks(to_load)
	generate_terrain_texture()

func manage_chunks(to_load: Array[Vector2i]) -> void:
	# 卸载逻辑...
	pass

# 修复TerrainChunk初始化参数（第64行）

# WorldGenerator.gd
func generate_terrain_texture() -> void:
	var img = Image.create(
		(2 * load_radius + 1) * chunk_size.x * tile_size,
		(2 * load_radius + 1) * chunk_size.y * tile_size,
		false,
		Image.FORMAT_RGBA8
	)
	
	# 合并所有区块的纹理
	for coord in active_chunks:
		var chunk = active_chunks[coord]
		var offset = (coord - player_last_chunk + Vector2i(load_radius,load_radius)) * chunk_size * tile_size
		img.blit_rect(chunk.texture.get_image(), Rect2i(Vector2i.ZERO, chunk_size * tile_size), offset)
	
	# 更新显示节点
	$terrain.texture = ImageTexture.create_from_image(img)
#endregion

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
