class_name TerrainChunk
extends RefCounted

var chunk_coord: Vector2i
var terrain_data: Array
var texture: ImageTexture

func _init(coord: Vector2i, size: Vector2i) -> void:
	chunk_coord = coord
	initialize_terrain_data(size)
	
	# 正确的lambda使用
	var debug_lambda = func():
		print("Chunk initialized at ", coord)
	debug_lambda.call()

func initialize_terrain_data(size: Vector2i) -> void:
	terrain_data = []
	terrain_data.resize(size.x)
	for x in size.x:
		terrain_data[x] = []
		terrain_data[x].resize(size.y)

func generate_texture(gradient: Gradient) -> void:
	var img = Image.create(terrain_data.size(), terrain_data[0].size(), false, Image.FORMAT_RGBA8)
	for x in terrain_data.size():
		for y in terrain_data[x].size():
			var value = terrain_data[x][y]
			img.set_pixel(x, y, gradient.sample(value))
	texture = ImageTexture.create_from_image(img)
