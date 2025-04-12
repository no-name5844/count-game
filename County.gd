
class_name County
extends Node2D
# 资源引用管理
var region_data: RegionData
var multimesh_instance: MultiMeshInstance2D
var county_material: ShaderMaterial
var multimesh_id: int

func initialize(config: CountyConfig) -> void:
	load_config(config)
	setup_rendering()
	initialize_regions()

func initialize_regions() -> void:
	# 初始化区域的基本实现
	pass
	
func load_config(config: CountyConfig) -> void:
	region_data = config.region_data.duplicate()

func setup_rendering() -> void:
	multimesh_instance = MultiMeshInstance2D.new()
	multimesh_instance.multimesh = create_multimesh()
	add_child(multimesh_instance)

func create_multimesh() -> MultiMesh:
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.mesh = create_optimized_mesh()
	return mm

func create_optimized_mesh() -> Mesh:
	# 使用更高效的网格格式
	var mesh = QuadMesh.new()
	mesh.custom_aabb = AABB(Vector3.ZERO, Vector3.ONE * 32)
	return mesh

# 内存管理
func cleanup() -> void:
	if multimesh_instance:
		multimesh_instance.multimesh = null
		multimesh_instance.queue_free()
	
	region_data = null
	county_material = null
