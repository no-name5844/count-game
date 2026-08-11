class_name BasicTerrainNoise
extends FastNoiseLite
enum TERRAIN_TYPE{
  SEA,
  MOUNTAIN,
  PLAINS,
  HILLY
}
var terrain_type:TERRAIN_TYPE
var map_
func _init(_seed:int,_terrain_type:TERRAIN_TYPE):
	terrain_type=_terrain_type
	seed=_seed
	noise_type=FastNoiseLite.NoiseType.TYPE_PERLIN
	fractal_octaves=4
	fractal_lacunarity=2.0
	frequency=0.01  
func get_noise_2d_map(width:int,height:int)->Array:
	# 根据地形类型获取二维噪声值
	var noise_value:Array
	if(terrain_type==TERRAIN_TYPE.SEA):
		for i in range(width):
			for j in range(height):
				noise_value[i][j]=get_noise_2d(i,j)*0.5+0.5
	elif(terrain_type==TERRAIN_TYPE.MOUNTAIN):
		for i in range(width):
			for j in range(height):
				noise_value[i][j]=get_noise_2d(i,j)*0.7+0.5
	elif(terrain_type==TERRAIN_TYPE.PLAINS):
		for i in range(width):
			for j in range(height):
				noise_value[i][j]=get_noise_2d(i,j)*0.3+0.5
	elif(terrain_type==TERRAIN_TYPE.HILLY):
		for i in range(width):
			for j in range(height):
				noise_value[i][j]=get_noise_2d(i,j)*0.5+0.5
	
	return noise_value
