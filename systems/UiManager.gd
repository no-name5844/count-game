# res://scripts/ui_manager.gd

class_name UIManager
extends CanvasLayer
@onready var time_label: Label = %TimeLabel
@onready var event_log: RichTextLabel = %EventLog
@onready var context_menu: PanelContainer = %ContextMenu
@onready var main_menu: Control = %MainMenu
@onready var game_ui: Control = %GameUI
@onready var setup_ui: Control = %SetupUI

func _on_game_state_changed(previous: GameStateManager.State, new: GameStateManager.State):
	match new:
		GameStateManager.State.UNSTARTED:
			show_main_menu()
		GameStateManager.State.STARTED:
			show_game_ui()
		GameStateManager.State.WILL_START:
			show_setup_ui()

func show_main_menu() -> void:
	game_ui.hide()
	setup_ui.hide()
	main_menu.show()
	main_menu.initialize()

func show_game_ui() -> void:
	main_menu.hide()
	setup_ui.hide()
	game_ui.show()
	game_ui.initialize()

func show_setup_ui() -> void:
	main_menu.hide()
	game_ui.hide()
	setup_ui.show()
	setup_ui.initialize()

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
