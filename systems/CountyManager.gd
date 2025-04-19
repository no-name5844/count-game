# CountyManager.gd
extends Node
class_name CountyManager

# 配置常量
const BATCH_SIZE = 5000
const COUNTY_SCENE = preload("res://County.gd")

# 核心数据
var counties = []          # 存储所有County实例
var active_batches = []     # 当前可用的渲染批次

func _ready():
	# 初始化首个批次
	_add_new_batch()

# 基础接口 --------------------------------------------------
func create_county(data: Dictionary) -> County:
	var config = CountyConfig.new()
	config.county_name = data.get("name", "")
	config.county_color = data.get("color", Color.WHITE)
	
	# Initialize default RegionData
	var region_data = RegionData.new()
	region_data.name = data.get("name", "")
	region_data.color = data.get("color", Color.WHITE)
	config.region_data = region_data
	
	var new_county = COUNTY_SCENE.new()
	new_county.initialize(config)
	
	_assign_render_target(new_county)
	counties.append(new_county)
	add_child(new_county)
	return new_county

func remove_county(county: County) -> void:
	if county in counties:
		_recycle_render_slot(county)
		counties.erase(county)
		county.queue_free()

# 渲染管理 --------------------------------------------------
func _assign_render_target(county: County) -> void:
	# 获取可用批次
	var batch = active_batches[-1] 
	if batch.used >= BATCH_SIZE:
		batch = _add_new_batch()
	
	# 分配实例ID
	county.multimesh_id = batch.used
	county.multimesh_instance = batch.instance
	
	# 设置初始颜色和变换
	var mm = batch.instance.multimesh
	mm.set_instance_color(county.multimesh_id, county.base_color)
	mm.set_instance_transform_2d(county.multimesh_id, Transform2D(0.0, county.position))
	
	# 更新可见实例数
	if mm.visible_instance_count <= county.multimesh_id:
		mm.visible_instance_count = county.multimesh_id + 1
	
	# 调试可视化
	var debug_label = Label.new()
	debug_label.text = county.county_name
	debug_label.position = county.position
	debug_label.modulate = Color.RED
	add_child(debug_label)
	
	print("为County %s 分配渲染目标: 位置=%s, 颜色=%s, 批次=%d, 实例ID=%d" % [
		county.county_name,
		county.position,
		county.base_color,
		active_batches.size()-1,
		county.multimesh_id
	])
	
	batch.used += 1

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

func _recycle_render_slot(county: County) -> void:
	# 简单实现：不做实时回收，重置整个批次
	county.multimesh_instance.multimesh = null
	active_batches[-1].used -= 1

# 数据持久化 ------------------------------------------------
func save_game() -> Dictionary:
	var data = []
	for c in counties:
		data.append({
			"config": c.get_config(),
			"position": {"x": c.position.x, "y": c.position.y}
		})
	return {"counties": data}

func load_game(save_data: Dictionary) -> void:
	clear_all()
	for entry in save_data.get("counties", []):
		var county = create_county(entry.config)
		county.position = Vector2(entry.position.x, entry.position.y)

func clear_all() -> void:
	for c in counties:
		remove_county(c)
	active_batches.clear()

# 位置查询 --------------------------------------------------
func get_county_at_position(grid_pos: Vector2) -> County:
	# 从TerrainGenerator获取tile_size
	var tile_size = get_node("/root/WorldManager/TerrainGenerator").tile_size
	
	# 查找与网格坐标匹配的County
	print("正在查找匹配County的网格坐标: ", grid_pos)
	print("使用的tile_size: ", tile_size)
	
	for county in counties:
		# 使用与TerrainGenerator一致的坐标转换公式
		var county_grid_pos = Vector2(
			floor(county.position.x / tile_size),
			floor(county.position.y / tile_size)
		)
		
		print("County位置检查: ", {
			"名称": county.county_name,
			"实际位置": county.position,
			"计算网格坐标": county_grid_pos,
			"目标网格坐标": grid_pos,
			"匹配": county_grid_pos == grid_pos,
			"tile_size": tile_size
		})
		
		if county_grid_pos == grid_pos:
			print("找到匹配的County: ", county.county_name)
			return county
	
	print("未找到匹配的County")
	return null

# 性能优化 --------------------------------------------------
func update_all_transforms() -> void:
	for county in counties:
		county.update_transform()

# 初始County生成 --------------------------------------------
func generate_initial_countries(seed: int, count: int = 10) -> void:
	randomize()
	
	# 获取地形参数
	var terrain = get_node("/root/WorldManager/TerrainGenerator")
	var map_size = terrain.map_size
	var tile_size = terrain.tile_size
	
	for i in range(count):
		# 生成随机位置（确保在map范围内）
		var x = randi() % int(map_size.x * 0.8) + map_size.x * 0.1
		var y = randi() % int(map_size.y * 0.8) + map_size.y * 0.1
		var world_pos = Vector2(x * tile_size, y * tile_size)
		
		var data = {
			"name": "County_%d" % i,
			"color": Color(randf(), randf(), randf()),
			"position": {"x": world_pos.x, "y": world_pos.y}
		}
		
		print("生成County_%d: 世界坐标=%s 网格坐标=(%d,%d)" % [
			i, world_pos, x, y
		])
		
		create_county(data)
