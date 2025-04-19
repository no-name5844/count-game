
class_name TerrainGenerator
extends MultiMeshInstance2D

# 工具类引用


# 获取相机（复用方法）
func _get_camera() -> Camera2D:
	var viewport = get_viewport()
	if viewport == null:
		return null
	return viewport.get_camera_2d()

signal terrain_clicked(data: Dictionary)
var main:Node
func set_node(node:MultiMeshInstance2D,_main:Node):
	multi_mesh_instance=node
	main=_main
@onready var multi_mesh_instance
# 地形数据结构
var terrain_data := []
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

# 场景中必须包含名为 MultiMeshInstance2D 的节点


func generate_terrain(noise: MyCustomNoise, _map_size: Vector2i, _tile_size: int, gradient:Gradient,node,thresholds:Array) -> void:
	map_size = _map_size
	tile_size = _tile_size
	multi_mesh_instance=node
	
	# 使用MyCustomNoise的优化方法生成地形数据
	var heightmap_data: Dictionary

	heightmap_data = {
		"heightmap": noise.generate_world_noise(map_size.x, map_size.y).get("noise_map"),
		"stats": noise.generate_world_noise(map_size.x, map_size.y).get("stats")
	}
	
	# 初始化MultiMesh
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
			var instance_index = calculate_instance_index(x, y)
			var index = y * map_size.x + x
			var noise_value = heightmap_data.get("heightmap")[index]
			var terrain_type = determine_terrain_type(noise_value, thresholds)
			
			# 存储地形数据
			terrain_data[x][y] = {
				"instance_index": instance_index,
				"terrain_type": terrain_type,
				"base_color": gradient.sample(noise_value)
			}
			
			# 设置实例属性
			set_instance_properties(x, y, instance_index, gradient.sample(noise_value))
	
	# 应用MultiMesh到场景
	multi_mesh_instance.multimesh = multimesh

# 创建瓦片网格
func create_tile_mesh(size: int) -> QuadMesh:
	var mesh = QuadMesh.new()
	mesh.size = Vector2(size, size)
	
	# 创建支持顶点颜色的材质
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.surface_set_material(0, material)
	
	return mesh

# 计算实例索引（行优先）
func calculate_instance_index(x: int, y: int) -> int:
	return x * map_size.y + y

# 确定地形类型
func determine_terrain_type(height: float, thresholds: Array) -> TERRAIN_TYPE:
	for i in thresholds.size() - 1:
		if height >= thresholds[i] and height < thresholds[i + 1]:
			return TERRAIN_TYPE.values()[i]
	return TERRAIN_TYPE.DEEP_SEA

# 设置实例属性
func set_instance_properties(x: int, y: int, index: int, color:Color):
	var position = Vector2(
		x * tile_size + tile_size / 2.0,
		y * tile_size + tile_size / 2.0
	)
	multimesh.set_instance_transform_2d(index, Transform2D(0.0, position))
	multimesh.set_instance_color(index, color)



func index_to_grid(index: int) -> Vector2i:
	var x = index / map_size.y
	var y = index % map_size.y
	return Vector2i(x, y)


# 调试可视化
var debug_marker = MeshInstance2D.new()
var debug_mesh = QuadMesh.new()

func _ready():
	debug_mesh.size = Vector2(8, 8)
	debug_marker.mesh = debug_mesh
	debug_marker.modulate = Color.RED
	add_child(debug_marker)
	debug_marker.hide()


func get_terrain_index_at_position(screen_pos: Vector2) -> int:
	if not is_instance_valid(multi_mesh_instance):
		return -1
		
	var viewport = get_viewport()
	if not viewport:
		return -1
		
	var camera = viewport.get_camera_2d()
	if not camera:
		return -1

	var camera_transform = camera.get_viewport_transform()
	
	var global_click_pos = screen_pos
	var world_pos = camera_transform.affine_inverse() * global_click_pos
	if is_instance_valid(multi_mesh_instance):
		var local_pos = multi_mesh_instance.global_transform.affine_inverse() * world_pos
		var grid_x = floor(local_pos.x / float(tile_size))
		var grid_y = floor(local_pos.y / float(tile_size))
		if is_within_bounds(grid_x, grid_y):
			return calculate_instance_index(grid_x, grid_y)
	else:
		return -1
	return -1

# 处理点击事件
func handle_click(event: InputEventMouseButton) -> Dictionary:
	
	var viewport = get_viewport()
	if viewport == null:
		return {"is_within_bounds": false}
		
	var camera = viewport.get_camera_2d()
	if camera == null:
		return {"is_within_bounds": false}
		
	var camera_transform = camera.get_viewport_transform()
	
	var global_click_pos = event.position
	var world_pos = camera_transform.affine_inverse() * global_click_pos
	if is_instance_valid(multi_mesh_instance):
		var local_pos = multi_mesh_instance.global_transform.affine_inverse() * world_pos
		var grid_x = floor(local_pos.x / float(tile_size))
		var grid_y = floor(local_pos.y / float(tile_size))

		

		
		if is_within_bounds(grid_x, grid_y):
			var grid_pos = Vector2i(grid_x, grid_y)
			var data = {
				"is_within_bounds": true,
				"pos_index": grid_pos,
				"world_pos": world_pos,
				"terrain_type": terrain_data[grid_x][grid_y].terrain_type
			}
			terrain_clicked.emit(data)
			return data
	else:
		return {"is_within_bounds": false}
	return {"is_within_bounds": false}


# 避免变量名遮蔽基类属性
func some_function():
	var _material = load("res://path_to_material.tres")
	var _position = Vector2(10, 10)




# 边界检查
func is_within_bounds(x: int, y: int) -> bool:
	return x >= 0 && y >= 0 && x < map_size.x && y < map_size.y
func get_terrain_data()->Array:
	return self.terrain_data

# 序列化地形数据
func serialize() -> Dictionary:
	var serialized = {
		"terrain_data": [],
		"map_size": [map_size.x, map_size.y],
		"tile_size": tile_size
	}
	
	for x in terrain_data.size():
		serialized["terrain_data"].append([])
		for y in terrain_data[x].size():
			var tile = terrain_data[x][y]
			serialized["terrain_data"][x].append({
				"instance_index": tile["instance_index"],
				"terrain_type": tile["terrain_type"],
				"base_color": [tile["base_color"].r, tile["base_color"].g, tile["base_color"].b, tile["base_color"].a]
			})
	return serialized

# 从序列化数据恢复地形
func deserialize(data: Dictionary) -> void:
	if not data.has("terrain_data") or not data.has("map_size") or not data.has("tile_size"):
		push_error("Invalid terrain data format")
		return
	
	map_size = Vector2i(data["map_size"][0], data["map_size"][1])
	tile_size = data["tile_size"]
	
	# 初始化MultiMesh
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
			var tile = data["terrain_data"][x][y]
			var color_data = tile["base_color"]
			var color = Color(color_data[0], color_data[1], color_data[2], color_data[3])
			
			terrain_data[x].append({
				"instance_index": tile["instance_index"],
				"terrain_type": tile["terrain_type"],
				"base_color": color
			})
			
			# 恢复实例属性
			set_instance_properties(x, y, tile["instance_index"], color)
	
	# 应用MultiMesh到场景
	if multi_mesh_instance:
		multi_mesh_instance.multimesh = multimesh
# ===== 新增交互相关属性和信号 =====
signal terrain_hovered(grid_pos: Vector2i)
signal terrain_exited()

enum INTERACTION_STATE {
	NORMAL,
	HOVERED,
	PRESSED
}

var hovered_index := -1
var pressed_index := -1
var last_terrain_color: Color
var interaction_enabled := true

# ===== 修改输入处理逻辑 =====
func _input(event: InputEvent):
	if not interaction_enabled:
		return
	
	# 处理鼠标移动事件
	if event is InputEventMouseMotion:
		handle_hover(event)
	
	# 处理鼠标点击事件
	if event is InputEventMouseButton:
		handle_click(event)
		if event.pressed:
			handle_press(event)
		else:
			handle_release()

# 处理悬停效果
func handle_hover(event: InputEventMouseMotion):
	var new_index = get_terrain_index_at_position(event.position)
	
	if new_index != hovered_index:
		# 清除旧的悬停效果
		if hovered_index != -1:
			reset_terrain_appearance(hovered_index)
			terrain_exited.emit()
		
		# 应用新悬停效果
		if new_index != -1:
			var grid_pos = index_to_grid(new_index)
			apply_hover_effect(new_index)
			terrain_hovered.emit(grid_pos)
		
		hovered_index = new_index

# 处理点击按下
func handle_press(event: InputEventMouseButton):
	if hovered_index != -1:
		pressed_index = hovered_index
		apply_press_effect(pressed_index)
		

# 处理点击释放
func handle_release():
	if pressed_index != -1:
		#var grid_pos=t(pressed_index)
		reset_terrain_appearance(pressed_index)
		apply_hover_effect(pressed_index)
		#terrain_clicked.emit(grid_pos)
		pressed_index = -1
		

# ===== 交互视觉效果 =====
func apply_hover_effect(index: int):
	var original_color = multimesh.get_instance_color(index)
	multimesh.set_instance_color(index, original_color.lightened(0.2))
	last_terrain_color = original_color

func apply_press_effect(index: int):
	var original_color = multimesh.get_instance_color(index)
	multimesh.set_instance_color(index, original_color.darkened(0.2))

func reset_terrain_appearance(index: int):
	var original_data = terrain_data[index_to_grid(index).x][index_to_grid(index).y]
	multimesh.set_instance_color(index, original_data.base_color)
# ===== 新增交互控制方法 =====
func _enable_interaction():
	interaction_enabled = true
	set_process_input(true)

		# 对于Node2D需要手动处理
	set_process_unhandled_input(true)
	get_viewport().gui_disable_input = false

func disable_interaction():
	interaction_enabled = false
	set_process_unhandled_input(false)

func enable_interaction():
	_enable_interaction()
