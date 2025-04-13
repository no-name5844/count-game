extends Control

signal start_game_pressed
signal settings_pressed
signal quit_pressed
@onready var world=preload("res://main.tscn")
@onready var start_button = $VBoxContainer/StartButton
@onready var settings_button = $VBoxContainer/SettingsButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	# 初始化SceneManager (如果不存在则创建)
	if not has_node("/root/SceneManager"):
		var scene_manager = preload("res://systems/SceneManager.gd").new()
		get_tree().root.add_child(scene_manager)
		scene_manager.name = "SceneManager"
	
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed) 
	quit_button.pressed.connect(_on_quit_pressed)
	
	# 初始隐藏设置菜单
	$SettingsMenu.hide()
	
	# 确保SettingsMenu节点存在后再连接信号
	if $SettingsMenu.has_signal("back_pressed"):
		$SettingsMenu.back_pressed.connect(_on_settings_back_pressed)
	else:
		push_warning("SettingsMenu back_pressed signal not found")

func _on_start_pressed():
	start_game_pressed.emit()
	
	hide()
	get_tree().change_scene_to_packed(world)

func _on_settings_pressed():
	$VBoxContainer.hide()
	$SettingsMenu.show()

func _on_quit_pressed():
	quit_pressed.emit()

func _on_settings_back_pressed():
	$SettingsMenu.hide()
	$VBoxContainer.show()
