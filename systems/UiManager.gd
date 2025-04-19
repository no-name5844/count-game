# res://scripts/ui_manager.gd

class_name UIManager
extends CanvasLayer
@onready var time_label: Label = %TimeLabel
@onready var event_log: RichTextLabel = %EventLog
@onready var context_menu: PanelContainer = %ContextMenu
@onready var main_menu: Control = %MainMenu
@onready var game_ui: Control = %GameUI
@onready var setup_ui: Control = %SetupUI

@onready var world_manager = $".."

var county_menu = preload("res://scenes/ui/CountyMenu.tscn")
var current_county_menu: Control = null

func open_county_menu(county: County) -> void:
	if current_county_menu:
		current_county_menu.queue_free()
	
	current_county_menu = county_menu.instantiate()
	add_child(current_county_menu)
	current_county_menu.setup(county)

func close_county_menu() -> void:
	if current_county_menu:
		current_county_menu.queue_free()
		current_county_menu = null

func _on_game_state_changed(previous: GameStateManager.State, new: GameStateManager.State):
	close_county_menu()
	match new:
		GameStateManager.State.UNSTARTED:
			show_main_menu()
		GameStateManager.State.STARTED:
			show_game_ui()
		GameStateManager.State.WILL_START:
			show_setup_ui()

const TRANSITION_DURATION := 0.3

func show_main_menu() -> void:
	await _transition_out([game_ui, setup_ui])
	main_menu.show()
	main_menu.initialize()
	await _transition_in([main_menu])

func show_game_ui() -> void:
	await _transition_out([main_menu, setup_ui])
	game_ui.show()
	game_ui.initialize()
	await _transition_in([game_ui])

func show_setup_ui() -> void:
	await _transition_out([main_menu, game_ui])
	setup_ui.show()
	setup_ui.initialize()
	await _transition_in([setup_ui])

func _transition_out(uis: Array[Control]) -> void:
	var tweens := []
	for ui in uis:
		if ui.visible:
			var tween = create_tween()
			tween.tween_property(ui, "modulate:a", 0.0, TRANSITION_DURATION)
			tweens.append(tween)
	
	if tweens.size() > 0:
		await get_tree().create_timer(TRANSITION_DURATION).timeout
		for ui in uis:
			ui.hide()
			ui.modulate.a = 1.0

func _transition_in(uis: Array[Control]) -> void:
	for ui in uis:
		ui.modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(ui, "modulate:a", 1.0, TRANSITION_DURATION)

func update_time_display(year: int, month: int):
	time_label.text = " %d年 - %s" % [year, _get_month_name(month)]

func _get_month_name(month: int) -> String:
	var months = [
		"1月", "2月", "3月", "4月",
		"5月", "6月", "7月", "8月",
		"9月", "10月", "11月", "12月"
	]
	return months[month-1]

func log_event(event_text: String):
	event_log.append_text("[%s] %s\n" % [Time.get_time_string_from_system(), event_text])

func _on_confirm_yes_button_pressed():
	if world_manager:
		world_manager.regenerate_terrain()
		event_log.append_text("[系统] 地形已重新生成\n")

# 初始化UI信号连接
func _connect_ui_signals():
	var confirm_button = $"/root/Main/UIManager/DialogContainer/ConfirmPanel/ConfirmYesButton" as Button
	if confirm_button:
		confirm_button.pressed.connect(_on_confirm_yes_button_pressed)
	else:
		push_error("Failed to connect ConfirmYesButton signal")
