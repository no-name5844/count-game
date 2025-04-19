extends Resource
class_name GameData



# 游戏进度数据


# 游戏设置数据
@export var settings: Dictionary = {"path":"res://data//GameData.tres"}
@export var terrain_data: Dictionary = {}

	
# 保存游戏数据到文件
func save_to_file(temppath: String=settings.get("path", "res://data//GameData.tres")) -> bool:

	var data = ResourceSaver.save(self, temppath)
	if data==OK:
		return true
	return false

# 从文件加载游戏数据
func load_from_file(temppath: String=settings.get("path", "res://data//GameData.tres")) -> bool:
	if not FileAccess.file_exists(temppath):
		return false
	var file = FileAccess.open(temppath, FileAccess.READ)
	if file:
		var data = file.get_var()
		if data is Dictionary:
			idictionary(data)
			return true
	return false
func dictionary()->Dictionary:
	var data :Dictionary= {"settings":settings}
	return data
func idictionary(data:Dictionary):
	if data.get("settings",false):
		settings=data.get("settings")
