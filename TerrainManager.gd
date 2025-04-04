class_name TerrainManager
extends Node

# 配置参数
@export var chunk_size :Vector2i= Vector2i(16,16)   # 每个区块包含16x16个地形块
@export var cell_size := 32.0    # 每个地形块的大小（像素）
@export var load_radius := 3      # 加载半径（以区块为单位）

# 运行时数据
var active_chunks := {}  # 字典存储活动区块 Vector2i:TerrainChunk
var player_last_grid := Vector2i(-999, -999)

func _process(_delta: float) -> void:
	var player_grid = get_player_current_grid()
	if player_grid != player_last_grid:
		update_chunk_loading(player_grid)
		player_last_grid = player_grid

# 获取玩家所在区块坐标
func get_player_current_grid() -> Vector2i:
	var player_pos = get_viewport().get_camera().global_position
	return Vector2i(
		floor(player_pos.x / (chunk_size * cell_size)),
		floor(player_pos.y / (chunk_size * cell_size))
	)

# 动态加载/卸载区块
func update_chunk_loading(center: Vector2i) -> void:
	# 计算需要加载的范围
	var to_load := []
	for dx in range(-load_radius, load_radius + 1):
		for dy in range(-load_radius, load_radius + 1):
			var coord = center + Vector2i(dx, dy)
			to_load.append(coord)
	
	# 卸载超出范围的区块
	for coord in active_chunks.keys():
		if not coord in to_load:
			unload_chunk(coord)
	
	# 加载新区块
	for coord in to_load:
		if not active_chunks.has(coord):
			load_chunk(coord)

func load_chunk(coord: Vector2i) -> void:
	var chunk = TerrainChunk.new(coord,chunk_size)
	chunk.chunk_coord = coord
	chunk.world_position = coord * chunk_size * cell_size
	chunk.initialize(chunk_size, cell_size)
	add_child(chunk)
	active_chunks[coord] = chunk

func unload_chunk(coord: Vector2i) -> void:
	if active_chunks.has(coord):
		active_chunks[coord].queue_free()
		active_chunks.erase(coord)
