# CountyManager.gd
# county管理系统，负责管理游戏中所有county实体的创建、渲染和状态管理
# 实现批量渲染优化和数据持久化功能

extends Node
class_name CountyManager

# 配置 ======================================================

# county配置资源
@onready var config = load("res://config/CountyConfig.tres")

# 每批次渲染的最大实例数
const BATCH_SIZE = 5000

# 核心数据 ==================================================

# 存储所有County实例的数组
var counties = []
# 当前可用的渲染批次数组，每个元素是包含实例和使用计数的字典
var active_batches = []

# 生命周期 =================================================

# 场景就绪时初始化首个渲染批次
func _ready():
	_add_new_batch()

# county管理接口 ================================================

# 创建新county
# @param data county配置数据
# @return 新创建的County实例
func create_county(data: Dictionary) -> County:
	var new_county = _create_new_county(data)
	_assign_render_target(new_county)
	_add_county_to_management(new_county)
	return new_county

# 创建新county实例（内部方法）
# @param data county配置数据
# @return 新创建的County实例
func _create_new_county(data: Dictionary) -> County:
	var new_county = County.new()
	new_county._from_dictionary(data)
	return new_county

# 将county添加到管理系统（内部方法）
# @param county 要添加的County实例
func _add_county_to_management(county):
	counties.append(county)
	add_child(county)

# 移除county
# @param _county 要移除的County实例
func remove_county(_county: County):
	counties.erase(_county)
	_county.queue_free()

# 渲染管理 ==================================================

# 为county分配渲染目标（内部方法）
# @param county 需要分配渲染目标的County实例
func _assign_render_target(county: County) -> void:
	var batch = _get_available_batch()
	_assign_instance_id(county, batch)
	_setup_instance_properties(county, batch)
	_show_debug_label(county)
	_update_batch_usage(batch)

# 获取可用渲染批次（内部方法）
# @return 可用批次的字典
func _get_available_batch():
	var batch = active_batches[-1] if active_batches else null
	if not batch or batch.used >= BATCH_SIZE:
		batch = _add_new_batch()
	return batch

# 分配实例ID（内部方法）
# @param county 需要ID的County实例
# @param batch 目标批次
func _assign_instance_id(county, batch):
	county.multimesh_id = batch.used
	county.multimesh_instance = batch.instance

# 设置实例属性（内部方法）
# @param county 目标County实例
# @param batch 所属批次
func _setup_instance_properties(county, batch):
	var mm = batch.instance.multimesh
	mm.set_instance_color(county.multimesh_id, county.color)
	mm.set_instance_transform_2d(county.multimesh_id, Transform2D(0.0, county.position))
	
	# 更新可见实例数
	if mm.visible_instance_count <= county.multimesh_id:
		mm.visible_instance_count = county.multimesh_id + 1

# 显示调试标签（内部方法）
# @param county 目标County实例
func _show_debug_label(county):
	var debug_label = Label.new()
	debug_label.text = county.county_name
	debug_label.position = county.position
	debug_label.modulate = Color.RED
	add_child(debug_label)
	
	print("为County %s 分配渲染目标: 位置=%s, 颜色=%s, 批次=%d, 实例ID=%d" % [
		county.county_name,
		county.position,
		county.color,
		active_batches.size()-1,
		county.multimesh_id
	])

# 更新批次使用计数（内部方法）
# @param batch 目标批次
func _update_batch_usage(batch):
	batch.used += 1

# 添加新渲染批次（内部方法）
# @return 新批次的字典
func _add_new_batch() -> Dictionary:
	var new_mmi = MultiMeshInstance2D.new()
	new_mmi.multimesh = _create_multimesh()
	add_child(new_mmi)
	
	var new_batch = {
		"instance": new_mmi,
		"used": 0
	}
	active_batches.append(new_batch)
	return new_batch

# 创建多网格资源（内部方法）
# @return 配置好的MultiMesh实例
func _create_multimesh() -> MultiMesh:
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	
	# 创建带材质的网格
	var mesh = QuadMesh.new()
	var material = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.surface_set_material(0, material)
	
	mm.mesh = mesh
	mm.instance_count = BATCH_SIZE
	mm.visible_instance_count = 0  # 初始不可见
	return mm

# 数据持久化 ================================================

# 保存游戏数据
# @return 包含所有county数据的字典
func save_game() -> Dictionary:
	var data = []
	for c in counties:
		data.append(_get_county_save_data(c))
	return {"counties": data}

# 获取county保存数据（内部方法）
# @param county 目标County实例
# @return county数据的字典
func _get_county_save_data(county):
	return {
		"config": county.get_config(),
		"position": {"x": county.position.x, "y": county.position.y}
	}

# 加载游戏数据
# @param save_data 要加载的保存数据
func load_game(save_data: Dictionary) -> void:
	clear_all()
	for entry in save_data.get("counties", []):
		var county = create_county(entry.config)
		county.position = Vector2(entry.position.x, entry.position.y)

# 清空所有数据
func clear_all() -> void:
	for c in counties:
		remove_county(c)
	active_batches.clear()

# 位置查询 ==================================================

# 获取指定位置的county
# @param grid_pos 网格位置
# @return 该位置的County实例，没有则返回null
func get_county_at_position(grid_pos: Vector2) -> County:
	var tile_size = _get_tile_size()
	return _find_county_at_position(grid_pos, tile_size)

# 获取瓦片尺寸（内部方法）
# @return 瓦片尺寸
func _get_tile_size():
	return get_node("/root/WorldManager/TerrainGenerator").tile_size

# 查找指定位置的county（内部方法）
# @param grid_pos 网格位置
# @param tile_size 瓦片尺寸
# @return 匹配的County实例或null
func _find_county_at_position(grid_pos, tile_size):
	for county in counties:
		var county_grid_pos = _calculate_grid_position(county, tile_size)
		if county_grid_pos == grid_pos:
			return county
	return null

# 计算county的网格位置（内部方法）
# @param county 目标County实例
# @param tile_size 瓦片尺寸
# @return 网格位置
func _calculate_grid_position(county, tile_size):
	return Vector2(
		floor(county.position.x / tile_size),
		floor(county.position.y / tile_size)
	)

# 性能优化 ==================================================

# 更新所有county的变换
func update_all_transforms() -> void:
	for county in counties:
		county.update_transform()

# 初始county生成 ================================================

# 生成初始county
# @param random_seed 随机种子
# @param count 要生成的county数量
func generate_initial_countries(random_seed: int, count: int = 10) -> void:
	seed(random_seed)
	randomize()
	var terrain_params = _get_terrain_params()
	
	for i in range(count):
		var world_pos = _generate_random_position(terrain_params)
		var data = _create_initial_county_data(i, world_pos)
		counties.append(create_county(data))

# 获取地形参数（内部方法）
# @return 包含地形参数的字典
func _get_terrain_params():
	var terrain = get_node("/root/WorldManager/TerrainGenerator")
	return {
		"map_size": terrain.map_size,
		"tile_size": terrain.tile_size
	}

# 生成随机位置（内部方法）
# @param terrain_params 地形参数
# @return 随机位置
func _generate_random_position(terrain_params):
	var x = randi() % int(terrain_params.map_size.x * 0.8) + terrain_params.map_size.x * 0.1
	var y = randi() % int(terrain_params.map_size.y * 0.8) + terrain_params.map_size.y * 0.1
	return Vector2(x * terrain_params.tile_size, y * terrain_params.tile_size)

# 创建初始county数据（内部方法）
# @param index county索引
# @param world_pos 世界位置
# @return county配置数据
func _create_initial_county_data(index, world_pos):
	return {
		"name": "County_%d" % index,
		"color": Color(randf(), randf(), randf()),
		"position": {"x": world_pos.x, "y": world_pos.y}
	}
