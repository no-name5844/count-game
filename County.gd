
class_name County
extends Node2D

var county_name: String = ""

# 核心游戏属性
signal economy_updated(gdp: float, resources: Dictionary)
signal military_changed(power: float)
signal diplomacy_event(event: String, target: County)

# 玩家可交互系统
var economy := {
	"gdp": 10000.0,
	"resources": {
		"food": 1000,
		"wood": 500,
		"gold": 200
	}
}

var military := {
	"power": 100.0,
	"units": [],
	"defense": 50.0
}

var diplomacy := {
	"relations": {},
	"allies": []
}

# 资源引用
var region_data: RegionData
var multimesh_instance: MultiMeshInstance2D
var county_material: ShaderMaterial
var multimesh_id: int

func initialize(config: CountyConfig) -> void:
	county_name = config.county_name
	load_config(config)
	setup_rendering()
	setup_gameplay_systems()
func _init(p_county_name: String = "", p_position: Vector2 = Vector2.ZERO, p_color: Color = Color.WHITE) -> void:
	# 初始化基本属性
	county_name = p_county_name
	position = p_position
	base_color = p_color
	
	# 初始化默认游戏系统数据
	economy = {
		"gdp": 10000.0,
		"resources": {"food": 1000, "wood": 500, "gold": 200}
	}
	
	military = {
		"power": 100.0,
		"units": [],
		"defense": 50.0
	}
	
	diplomacy = {
		"relations": {},
		"allies": []
	}
	
	# 调试输出
	print("County基础初始化完成 - 名称: %s" % county_name)
	
func setup_gameplay_systems() -> void:
	# 经济系统
	add_child(EconomySystem.new())
	
	# 军事系统
	add_child(MilitarySystem.new())
	
	# 外交系统 
	add_child(DiplomacySystem.new())
	
	# 玩家交互
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		open_county_menu()

func open_county_menu() -> void:
	var menu = preload("res://scenes/ui/CountyMenu.tscn").instantiate()
	get_tree().current_scene.add_child(menu)
	menu.setup(self)

# 基础经济操作
func collect_taxes() -> void:
	economy.gdp *= 1.1
	economy_updated.emit(economy.gdp, economy.resources)

# 基础军事操作 
func train_unit(unit_type: String) -> void:
	military.power += 10.0
	military_changed.emit(military.power)

# 基础外交操作
func improve_relations(target: County) -> void:
	if not target in diplomacy.relations:
		diplomacy.relations[target] = 0
	diplomacy.relations[target] += 10
	diplomacy_event.emit("relations_improved", target)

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

# 基础显示颜色
var base_color: Color = Color(0.8, 0.8, 0.8, 1.0)

func create_optimized_mesh() -> Mesh:
	# 使用更高效的网格格式
	var mesh = QuadMesh.new()
	mesh.custom_aabb = AABB(Vector3.ZERO, Vector3.ONE * 32)
	
	# 创建支持顶点颜色的材质
	var county_material = StandardMaterial3D.new()
	county_material.vertex_color_use_as_albedo = true
	mesh.surface_set_material(0, county_material)
	
	return mesh

func set_county_color(color: Color) -> void:
	base_color = color
	if multimesh_instance and multimesh_instance.multimesh:
		multimesh_instance.multimesh.set_instance_color(multimesh_id, color)

# 内存管理
func cleanup() -> void:
	if multimesh_instance:
		multimesh_instance.multimesh = null
		multimesh_instance.queue_free()
	
	region_data = null
	county_material = null
