extends Object
class_name MyCustomNoise
var basicnoise:FastNoiseLite=FastNoiseLite.new()
func _init():
	# 默认配置为Perlin噪声
	basicnoise.noise_type = FastNoiseLite.TYPE_PERLIN
	basicnoise.frequency = 0.01
	basicnoise.seed = randi()

# 设置世界生成预设

# 私有方法：配置预设参数
func configure_preset(type: int, frequency: float, octaves: int, lacunarity: float, gain: float):
	basicnoise.noise_type = type
	basicnoise.frequency = frequency
	basicnoise.fractal_octaves = octaves
	basicnoise.fractal_lacunarity = lacunarity
	basicnoise.fractal_gain = gain

# 生成世界地形噪声(专为世界生成优化)
func generate_world_noise(width: int, height: int) -> Dictionary:
	var noise_map = generate_noise_map(width, height)
	
	# 手动计算统计信息
	var min_val = INF
	var max_val = -INF
	var sum = 0.0
	var land_count = 0
	
	for value in noise_map:
		min_val = min(min_val, value)
		max_val = max(max_val, value)
		sum += value
		if value > 0.4:
			land_count += 1
	
	# 计算世界生成所需的统计信息
	var stats = {
		"min": min_val,
		"max": max_val,
		"avg": sum / noise_map.size(),
		"land_ratio": float(land_count) / noise_map.size()
	}
	
	return {
		"noise_map": noise_map,
		"stats": stats
	}

# 生成指定尺寸的噪声图
func generate_noise_map(width: int, height: int) -> PackedFloat32Array:
	var noise_map = PackedFloat32Array()
	noise_map.resize(width * height)
	
	for y in height:
		for x in width:
			var noise_value = basicnoise.get_noise_2d(x, y)
			# 将噪声值归一化到0-1范围
			noise_value = (noise_value + 1.0) / 2.0
			noise_map[y * width + x] = noise_value
	
	return noise_map

# 生成地形高度图(专为地形生成优化)
func generate_terrain_heightmap(width: int, height: int) -> Dictionary:
	var heightmap = generate_noise_map(width, height)
	
	# 计算统计信息用于地形生成
	var stats = {
		"min": heightmap.min(),
		"max": heightmap.max(),
		"avg": heightmap.reduce(func(a, b): return a + b) / heightmap.size()
	}
	
	return {
		"heightmap": heightmap,
		"stats": stats
	}

# 地形占比配置
var target_terrain_ratios: Dictionary = {}
var terrain_thresholds: Array = [0.0, 0.3, 0.35, 0.4, 0.6, 0.8, 0.95]

# 设置随机种子
func MCN_set_seed(new_seed: int):
	basicnoise.seed = new_seed

# 设置目标地形占比
# @param ratios: 地形类型到目标占比的字典 {TERRAIN_TYPE: ratio}
# @param max_iterations: 最大调整迭代次数
# @param tolerance: 占比误差容忍度
func set_terrain_ratios(ratios: Dictionary, max_iterations: int = 10, tolerance: float = 0.05) -> void:
	target_terrain_ratios = ratios
	var current_ratios = {}
	var iteration = 0
	
	while iteration < max_iterations:
		# 生成临时噪声图并获取当前占比
		var test_map = generate_noise_map(100, 100) # 使用小尺寸测试
		current_ratios = _calculate_terrain_ratios(test_map)
		
		# 检查是否满足要求
		var meets_target = true
		for type in ratios:
			if abs(current_ratios.get(type, 0.0) - ratios[type]) > tolerance:
				meets_target = false
				break
		
		if meets_target:
			break
		
		# 调整阈值
		_adjust_thresholds(current_ratios, ratios)
		iteration += 1

# 内部方法：调整地形阈值以逼近目标占比
func _adjust_thresholds(current: Dictionary, target: Dictionary) -> void:
	for i in range(1, terrain_thresholds.size() - 1):
		var type = TerrainGenerator.TERRAIN_TYPE.values()[i-1]
		var current_ratio = current.get(type, 0.0)
		var target_ratio = target.get(type, 0.0)
		
		if current_ratio < target_ratio:
			# 当前占比不足，降低阈值扩大该地形范围
			terrain_thresholds[i] *= 0.98
		else:
			# 当前占比过多，提高阈值缩小该地形范围
			terrain_thresholds[i] *= 1.02
		
		# 确保阈值在合理范围内
		terrain_thresholds[i] = clamp(terrain_thresholds[i], 0.0, 1.0)

# 内部方法：计算地形占比
func _calculate_terrain_ratios(noise_map: PackedFloat32Array) -> Dictionary:
	var counts = {}
	for type in TerrainGenerator.TERRAIN_TYPE.values():
		counts[type] = 0
	
	for value in noise_map:
		var type = _get_terrain_type(value)
		counts[type] += 1
	
	var ratios = {}
	var total = noise_map.size()
	for type in counts:
		ratios[type] = float(counts[type]) / total
	
	return ratios

# 内部方法：根据值获取地形类型
func _get_terrain_type(value: float) -> TerrainGenerator.TERRAIN_TYPE:
	for i in terrain_thresholds.size() - 1:
		if value >= terrain_thresholds[i] and value < terrain_thresholds[i + 1]:
			return TerrainGenerator.TERRAIN_TYPE.values()[i]
	return TerrainGenerator.TERRAIN_TYPE.DEEP_SEA
