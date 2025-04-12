# res://scripts/ui_manager.gd
extends CanvasLayer
class_name UIManager

@onready var time_label: Label = %TimeLabel
@onready var event_log: RichTextLabel = %EventLog
@onready var context_menu: PanelContainer = %ContextMenu

func _on_game_state_changed(previous: GameStateManager.State, new: GameStateManager.State):
	match new:
		GameStateManager.State.UNSTARTED:
			show_main_menu()
		GameStateManager.State.STARTED:
			show_game_ui()
		GameStateManager.State.WILL_START:
			show_setup_ui()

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
