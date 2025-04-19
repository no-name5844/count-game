extends Control

signal back_pressed
var data
@onready var back_button = $Panel/VBoxContainer/BackButton
@onready var volume_slider = $Panel/VBoxContainer/HSlider
var path = "res://data/GameData.tres"
func _ready():
	if ResourceLoader.exists(path):
		data = load(path) as GameData
	else:
		data = GameData.new()
	
	if not data:
		push_error("Failed to initialize GameData")
		data = GameData.new()
	print(data.settings)
	volume_slider.value = data.settings.get("volume", 100)
	

func _on_back_pressed():
	back_pressed.emit()
	print(data.settings)
	if data:
		data.save_to_file()
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")

func _on_volume_changed(value: float):
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("Master"),
		linear_to_db(value / 100.0)
	)
	
	if data != null and data.settings != null:
		
		data.settings.merge({"volume": value},true)
	print(value)
	print(data.settings)
