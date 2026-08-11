# TerrainGenerator.gd
# 地形生成系统，负责游戏世界的可视化地形生成和管理
# 主要功能包括：
# - 基于噪声算法生成地形高度图
# - 地形类型分类和可视化
# - 地形数据序列化/反序列化
# - 地形交互处理
# - 调试可视化工具

class_name TerrainGenerator extends MultiMeshInstance2D

# 地形交互按钮数组
var buttons:Array= []

# 信号 =====================================================

# 地形点击事件
signal terrain_clicked(data: Dictionary)

# 引用 =====================================================

var main:Node
# 多网格实例引用
@onready var multi_mesh_instance

# 地形数据 =================================================

# 地形数据数组
var terrain_data := []
# 地图尺寸(网格单元数)
var map_size: Vector2i
# 单个瓦片尺寸(像素)
var tile_size: int

# 地形类型枚举
enum TERRAIN_TYPE {
	DEEP_SEA,    # 深海
	SEA,         # 浅海
	SAND,        # 沙滩
	GRASS,       # 草地
	FOREST,      # 森林
	MOUNTAIN,    # 山脉
	SNOW_MOUNTAIN # 雪山
}

# 地形颜色映射
const TERRAIN_COLORS := {
	TERRAIN_TYPE.DEEP_SEA: Color("#1a237e"),
	TERRAIN_TYPE.SEA: Color("#1976d2"),
	TERRAIN_TYPE.SAND: Color("#ffe082"),
	TERRAIN_TYPE.GRASS: Color("#7cb342"),
	TERRAIN_TYPE.FOREST: Color("#2e7d32"),
	TERRAIN_TYPE.MOUNTAIN: Color("#757575"),
	TERRAIN_TYPE.SNOW_MOUNTAIN: Color("#fafafa")
}

# 初始化 ==================================================

# 设置节点引用
func set_node(node:MultiMeshInstance2D,_main:Node):
	multi_mesh_instance=node
	main=_main

# 地形生成 =================================================

# 生成地形
# @param noise 噪声生成器实例
# @param _map_size 地图尺寸(网格单元数)
# @param _tile_size 瓦片尺寸(像素)
# @param gradient 地形渐变
# @param node 多网格实例节点
# @param thresholds 地形高度阈值数组
func generate_terrain(noise: MyCustomNoise, _map_size: Vector2i, _tile_size: int, gradient:Gradient,node,thresholds:Array) -> void:
	map_size = _map_size
	tile_size = _tile_size
	multi_mesh_instance=node
	
	# 使用噪声生成高度图数据
	var heightmap_data=noise.generate_terrain_heightmap(map_size.x, map_size.y)
	
	# 初始化多网格
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_colors = true
	multimesh.mesh = create_tile_mesh(tile_size)
	multimesh.instance_count = map_size.x * map_size.y
	
	# 初始化地形数据
	terrain_data.resize(map_size.x) 
	for x in range(map_size.x):
		terrain_data[x] = []
		for y in range(map_size.y):
			# 地形数据填充逻辑
			var height = heightmap_data[x*map_size.x+y]
			var terrain_type = determine_terrain_type(height, thresholds)
			var color = TERRAIN_COLORS[terrain_type]
			var index = calculate_instance_index(x, y)
			set_instance_properties(x, y, index, color)
			terrain_data[x].append(terrain_type)
			pass
			
	# 应用多网格到场景
	multi_mesh_instance.multimesh = multimesh

# 创建瓦片网格
# @param size 瓦片尺寸
# @return 创建好的QuadMesh实例
func create_tile_mesh(size: int) -> QuadMesh:
	var mesh = QuadMesh.new()
	mesh.size = Vector2(size, size)
	
	# 创建支持顶点颜色的材质
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.surface_set_material(0, material)
	
	return mesh

# 计算实例索引(行优先)
# @param x x坐标
# @param y y坐标
# @return 实例索引
func calculate_instance_index(x: int, y: int) -> int:
	return x * map_size.y + y

# 确定地形类型
# @param height 高度值
# @param thresholds 高度阈值数组
# @return 地形类型枚举值
func determine_terrain_type(height: float, thresholds: Array) -> TERRAIN_TYPE:
	for i in range(thresholds.size() - 1):
		if height >= thresholds[i] and height < thresholds[i+1]:
			return TERRAIN_TYPE.values()[i]
	return TERRAIN_TYPE.DEEP_SEA

# 设置实例属性
# @param x x坐标
# @param y y坐标
# @param index 实例索引
# @param color 实例颜色
func set_instance_properties(x: int, y: int, index: int, color:Color):
	var position = Vector2(x * tile_size, y * tile_size)
	multimesh.set_instance_transform_2d(index, Transform2D(0.0, position))
	multimesh.set_instance_color(index, color)

# 索引转网格坐标
# @param index 实例索引
# @return 网格坐标
func index_to_grid(index: int) -> Vector2i:
	var x = index / map_size.y
	var y = index % map_size.y
	return Vector2i(x, y)

# 序列化 ===================================================

# 序列化地形数据
# @return 包含地形数据的字典
func serialize() -> Dictionary:
	var serialized = {
		"map_size": [map_size.x, map_size.y],
		"tile_size": tile_size,
		"terrain_data": []
	}
	
	for x in terrain_data.size():
		serialized["terrain_data"].append([])
		for y in terrain_data[x].size():
			serialized["terrain_data"][x].append(terrain_data[x][y])
	return serialized

# 从序列化数据恢复地形
# @param data 序列化数据字典
func deserialize(data: Dictionary) -> void:
	if not data.has("terrain_data") or not data.has("map_size") or not data.has("tile_size"):
		return
		
	map_size = Vector2i(data["map_size"][0], data["map_size"][1])
	tile_size = data["tile_size"]
	
	# 初始化多网格
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_colors = true
	multimesh.mesh = create_tile_mesh(tile_size)
	multimesh.instance_count = map_size.x * map_size.y
	
	# 恢复地形数据
	terrain_data = []
	for x in data["terrain_data"].size():
		terrain_data.append([])
		for y in data["terrain_data"][x].size():
			terrain_data[x].append(data["terrain_data"][x][y])
			
	# 应用多网格到场景
	if multi_mesh_instance:
		multi_mesh_instance.multimesh = multimesh

# 交互系统 ================================================

# 边界检查
# @param x x坐标
# @param y y坐标
# @return 是否在边界内
func is_within_bounds(x: int, y: int) -> bool:
	return x >= 0 && y >= 0 && x < map_size.x && y < map_size.y

# 处理点击事件
# @param x x坐标
# @param y y坐标
func handle_click(x: int, y: int):
	print("Clicked on" +str(x, y))
	var data : Dictionary = {
		"is_within_bounds":true,
		"pos_index":Vector2i(x,y),
		"world_pos":Vector2(0,0),
		"terrain_type":TERRAIN_TYPE.values()[0]
	}
	if data.is_within_bounds:
		terrain_clicked.emit(data)

# 处理悬停事件
# @param x x坐标
# @param y y坐标
func handle_hover(x: int, y: int):
	var new_index = Vector2i(x, y)
	if new_index != hovered_index:
		# 悬停状态更新逻辑
		pass

# 处理点击按下
# @param grid_pos 网格坐标
func handle_press(grid_pos: Vector2i):
	var index = calculate_instance_index(grid_pos.x, grid_pos.y)
	pressed_index = index
	apply_press_effect(index)

# 处理点击释放
# @param grid_pos 网格坐标
func handle_release(grid_pos: Vector2i):
	if pressed_index != -1:
		# 点击释放处理逻辑
		pass

# 将点击事件转换为数据
# @param x x坐标
# @param y y坐标
# @return 包含点击数据的字典
func convert_click_event_to_data(x: int, y: int) -> Dictionary:
	var viewport = get_viewport()
	if viewport == null:
		return {"is_within_bounds": false}
		
	var camera = viewport.get_camera_2d()
	if camera == null:
		return {"is_within_bounds": false}
		
	var camera_transform = camera.get_viewport_transform()
	var global_click_pos = Vector2(x * tile_size + tile_size / 2, y * tile_size + tile_size / 2)
	var world_pos = camera_transform.affine_inverse() * global_click_pos
	
	if is_instance_valid(multi_mesh_instance):
		return {
			"is_within_bounds": true,
			"pos_index": Vector2i(x, y),
			"world_pos": world_pos,
			"terrain_type": terrain_data[x][y]
		}
	return {"is_within_bounds": false}

# 交互视觉效果 ============================================

# 应用悬停效果
# @param index 实例索引
func apply_hover_effect(index: int):
	var original_color = multimesh.get_instance_color(index)
	multimesh.set_instance_color(index, original_color.lightened(0.2))
	last_terrain_color = original_color

# 应用按下效果
# @param index 实例索引
func apply_press_effect(index: int):
	var original_color = multimesh.get_instance_color(index)
	multimesh.set_instance_color(index, original_color.darkened(0.2))

# 重置地形外观
# @param index 实例索引
func reset_terrain_appearance(index: int):
	multimesh.set_instance_color(index, last_terrain_color)

# 交互状态 ================================================

# 交互状态枚举
enum INTERACTION_STATE {
	NONE,      # 无交互
	HOVER,     # 悬停
	PRESSED    # 按下
}

# 当前悬停的实例索引
var hovered_index := -1
# 当前按下的实例索引
var pressed_index := -1
# 最后记录的地形颜色
var last_terrain_color: Color
# 交互是否启用
var interaction_enabled := true

# 交互控制 ================================================

# 启用交互
func _enable_interaction():
	interaction_enabled = true

# 禁用交互
func disable_interaction():
	interaction_enabled = false

# 启用交互
func enable_interaction():
	interaction_enabled = true
