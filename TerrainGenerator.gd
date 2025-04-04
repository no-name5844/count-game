extends Node2D
class_name TerrainGenerator

# 地形数据存储结构
@export var terrain_data := []
var multimesh: MultiMesh
var map_size: Vector2i
var tile_size: int

enum TERRAIN_TYPE {
	DEEP_SEA,
	SEA,
	SAND,
	GRASS,
	FOREST,
	MOUNTAIN,
	SNOW_MOUNTAIN
}

const TERRAIN_COLORS := {
	TERRAIN_TYPE.DEEP_SEA: Color("#1a237e"),
	TERRAIN_TYPE.SEA: Color("#1976d2"),
	TERRAIN_TYPE.SAND: Color("#ffe082"),
	TERRAIN_TYPE.GRASS: Color("#7cb342"),
	TERRAIN_TYPE.FOREST: Color("#2e7d32"),
	TERRAIN_TYPE.MOUNTAIN: Color("#757575"),
	TERRAIN_TYPE.SNOW_MOUNTAIN: Color("#fafafa")
}

# 信号：当地块被点击时触发
signal terrain_clicked(grid_x: int, grid_y: int, terrain_type: TERRAIN_TYPE)

func generate_terrain(noise: FastNoiseLite, _map_size: Vector2i, _tile_size: int, terrain_thresholds: Array) -> void:
	map_size = _map_size
	tile_size = _tile_size
	
	# 初始化 MultiMesh
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_colors = true
	multimesh.mesh = create_tile_mesh(tile_size)
	multimesh.instance_count = map_size.x * map_size.y
	
	# 初始化地形数据
	terrain_data.resize(map_size.x)
	for x in map_size.x:
		terrain_data[x] = []
		terrain_data[x].resize(map_size.y)
		for y in map_size.y:
			var instance_index = x * map_size.y + y
			var noise_value = calculate_noise(noise, x, y)
			var terrain_type = determine_terrain_type(noise_value, terrain_thresholds)
			
			# 存储地形数据
			terrain_data[x][y] = {
				"instance_index": instance_index,
				"terrain_type": terrain_type
			}
			
			# 设置 MultiMesh 实例
			setup_multimesh_instance(x, y, instance_index, terrain_type)
	
	# 将 MultiMesh 添加到场景
	self.multimesh = multimesh

# 创建瓦片网格
func create_tile_mesh(size: int) -> QuadMesh:
	var mesh = QuadMesh.new()
	mesh.size = Vector2(size, size)
	return mesh

# 噪声计算
func calculate_noise(noise: FastNoiseLite, x: int, y: int) -> float:
	return (noise.get_noise_2d(x, y) + 1.0) / 2.0

# 地形类型判断
func determine_terrain_type(height: float, thresholds: Array) -> TERRAIN_TYPE:
	for i in thresholds.size() - 1:
		if height >= thresholds[i] and height < thresholds[i + 1]:
			return TERRAIN_TYPE.values()[i]
	return TERRAIN_TYPE.DEEP_SEA

# 设置 MultiMesh 实例
func setup_multimesh_instance(x: int, y: int, index: int, terrain_type: TERRAIN_TYPE):
	var position = Vector2(
		x * tile_size + tile_size / 2.0,
		y * tile_size + tile_size / 2.0
	)
	multimesh.set_instance_transform_2d(index, Transform2D(0.0, position))
	multimesh.set_instance_color(index, TERRAIN_COLORS[terrain_type])

# 输入处理
func _input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		handle_terrain_click(event)

# 处理地形点击
func handle_terrain_click(event: InputEventMouseButton):
	var click_pos = get_global_mouse_position()
	var local_pos = to_local(click_pos)
	
	var grid_x = floor(local_pos.x / tile_size)
	var grid_y = floor(local_pos.y / tile_size)
	
	if is_valid_grid_position(grid_x, grid_y):
		var terrain_info = terrain_data[grid_x][grid_y]
		update_terrain_visual(grid_x, grid_y, Color.RED)
		emit_signal("terrain_clicked", grid_x, grid_y, terrain_info.terrain_type)

# 验证网格位置有效性
func is_valid_grid_position(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < map_size.x and y < map_size.y

# 更新地形视觉效果
func update_terrain_visual(x: int, y: int, color: Color):
	var instance_index = terrain_data[x][y].instance_index
	multimesh.set_instance_color(instance_index, color)
func get_terrain_data()->Array:
	return self.terrain_data
