extends Control

signal start_game_pressed
signal settings_pressed
signal quit_pressed
@onready var world=preload("res://main.tscn")
@onready var settings=preload("res://scenes/ui/SettingsMenu.tscn")
@onready var start_button = $VBoxContainer/StartButton
@onready var settings_button = $VBoxContainer/SettingsButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	pass
	#
	

func _on_start_pressed():
	start_game_pressed.emit()
	
	hide()
	get_tree().change_scene_to_packed(world)

func _on_settings_pressed():
	$VBoxContainer.hide()
	get_tree().change_scene_to_packed(settings)

func _on_quit_pressed():

	quit_pressed.emit()
	get_tree().quit()
