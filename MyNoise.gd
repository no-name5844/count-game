class_name MyCustomNoise extends  Object



var basicNoise:Array=[]
var terrainNoise:FastNoiseLite=FastNoiseLite.new()
func _init(seed: int = 0):
	# 默认配置为Perlin噪声
	basicNoise = [BasicTerrainNoise.new(seed,BasicTerrainNoise.TERRAIN_TYPE.SEA),
	BasicTerrainNoise.new(seed,BasicTerrainNoise.TERRAIN_TYPE.MOUNTAIN),
	BasicTerrainNoise.new(seed,BasicTerrainNoise.TERRAIN_TYPE.PLAINS),
	BasicTerrainNoise.new(seed,BasicTerrainNoise.TERRAIN_TYPE.HILLY)]


# 设置世界生成预设

# 私有方法：配置预设参数



# 生成地形高度图(专为地形生成优化)
func generate_terrain_heightmap(width: int, height: int) -> PackedFloat64Array:
	var heightmap:PackedFloat64Array = PackedFloat64Array()
	heightmap.resize(width * height)
	var terrain:Array = []
	for i in range(height/8):
		terrain.append([])
		for j in range(width/8):
			var value = self.terrainNoise.get_noise_2d(i * 8, j * 8)
			terrain[i].append(_get_terrain_type(value))
	var temp_heightmap:Array=[basicNoise[0].get_noise_2d_map(width, height),basicNoise[1].get_noise_2d_map(width, height),basicNoise[2].get_noise_2d_map(width, height),basicNoise[3].get_noise_2d_map(width, height)]
	for y in range(height):
		for x in range(width):
			var a = floori(x/8)
			var b = floori(y/8)
			var value = temp_heightmap[terrain[a][b]][x][y]
			heightmap.set(x + y * width, value)

	return heightmap









# 地形占比配置
var target_terrain_ratios: Dictionary = {}
var terrain_thresholds: Array = [0.3,0.5]

# 设置随机种子
func MCN_set_seed(new_seed: int):
	terrainNoise.set_seed(new_seed)
	for i in range(len(basicNoise)):
		basicNoise[i].set_seed(new_seed)



# 内部方法：根据值获取地形类型
func _get_terrain_type(value: float) ->BasicTerrainNoise.TERRAIN_TYPE:
	if value < terrain_thresholds[0]:
		return BasicTerrainNoise.TERRAIN_TYPE.SEA
	elif value < terrain_thresholds[1]:
		return BasicTerrainNoise.TERRAIN_TYPE.PLAINS
	else:
		return BasicTerrainNoise.TERRAIN_TYPE.MOUNTAIN

	return BasicTerrainNoise.TERRAIN_TYPE.MOUNTAIN
