# County.gd
# 定义County类，表示游戏中的county/区域实体
# 负责管理county的基本属性、位置数据和渲染信息

class_name County
extends Node2D

# county名称
var county_name: String = ""
# 区域数据，存储Vector2i类型的网格坐标数组
var region_data: Array[Vector2i]
# county的基础颜色，用于渲染
var color: Color = Color(1, 1, 1, 0.3)
# 调试标签，显示county名称
var label: Label = Label.new()
# 多网格实例ID，用于批量渲染
var multimesh_id: int = -1
# 关联的多网格实例，用于批量渲染
var multimesh_instance: MultiMeshInstance2D = null

# 初始化county实例
# @param _color 初始颜色
# @param _region_data 初始区域数据
# @param _county_name county名称
func _init(_color: Color=Color(1, 1, 1, 0.3), _region_data: Array[Vector2i]=[], _county_name: String="") -> void:
	region_data = _region_data
	color = _color
	county_name = _county_name
	label.text = county_name
	set_process(true)

# 每帧处理逻辑
func _process(delta: float) -> void:
	pass

# 将county数据转换为字典格式
# @return 包含county数据的字典
func _to_dictionary() -> Dictionary:
	return {
		"county_name": county_name,
		"region_data": region_data,
		"color": color
	}

# 从字典加载county数据
# @param data 包含county数据的字典
func _from_dictionary(data: Dictionary) -> void:
	county_name = data.get("county_name", "")
	
	# 确保region_data是正确类型的数组
	var raw_region_data = data.get("region_data", [Vector2i(0,0)])
	if raw_region_data is Array[Vector2i]:
		region_data = raw_region_data
	else:
		# 转换数组元素为Vector2i类型
		region_data = []
		for item in raw_region_data:
			if item is Vector2i:
				region_data.append(item)
			elif item is Vector2:
				region_data.append(Vector2i(item))
			else:
				region_data.append(Vector2i.ZERO)
	
	color = data.get("color", Color(1, 1, 1, 0.3))
	label.text = county_name
	set_process(true)
