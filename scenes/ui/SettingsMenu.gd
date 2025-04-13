extends Control

signal back_pressed

@onready var back_button = $Panel/VBoxContainer/BackButton
@onready var volume_slider = $Panel/VBoxContainer/HSlider

func _ready():
	# 确保节点已加载后再连接信号
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	if volume_slider:
		volume_slider.value_changed.connect(_on_volume_changed)

func _on_back_pressed():
	back_pressed.emit()

func _on_volume_changed(value: float):
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("Master"),
		linear_to_db(value / 100.0)
	)
