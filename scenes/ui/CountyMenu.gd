extends CanvasLayer
func _on_close_button_pressed() -> void:
	queue_free()
var current_county: County

func _ready():
	# 基础样式设置
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.1, 0.1, 0.15, 0.9)
	#add_theme_stylebox_override("panel", panel_style)
	#
	## 字体设置
	#var font = get_theme_default_font()
	#add_theme_font_override("font", font)
	#add_theme_font_size_override("font_size", 16)
	#add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))

func setup(county: County) -> void:
	current_county = county
	
	# 初始化概览标签页
	$TabContainer/Overview/NameLabel.text = county.county_name
	$TabContainer/Overview/PopulationLabel.text = tr("POPULATION_LABEL") % county.population
	
	# 设置county图标
	if county.has_icon():
		$TabContainer/Overview/Header/CountyIcon.texture = county.get_icon()
	
	# 初始化各标签页
	_update_economy_tab()
	_update_military_tab()
	_update_diplomacy_tab()
	
	# 连接信号
	_connect_signals()
	
	# 连接关闭按钮
	$ActionsContainer/CloseButton.pressed.connect(_on_close_button_pressed)
	
	show()

func _update_economy_tab():
	$TabContainer/EconomyTab/GDPLabel.text = tr("GDP_LABEL") % current_county.economy.gdp
	$TabContainer/EconomyTab/FoodLabel.text = tr("FOOD_LABEL") % current_county.economy.resources.food
	$TabContainer/EconomyTab/GoldLabel.text = tr("GOLD_LABEL") % current_county.economy.resources.gold

func _update_military_tab():
	$TabContainer/MilitaryTab/PowerLabel.text = tr("POWER_LABEL") % current_county.military.power
	$TabContainer/MilitaryTab/UnitsLabel.text = tr("UNITS_LABEL") % current_county.military.units.size()

func _update_diplomacy_tab():
	$TabContainer/DiplomacyTab/AlliesLabel.text = tr("ALLIES_LABEL") % current_county.diplomacy.allies.size()

func _update_display() -> void:
	# 更新经济标签
	$TabContainer/EconomyTab/GDPLabel.text = "GDP: %.2f" % current_county.economy.gdp
	$TabContainer/EconomyTab/FoodLabel.text = "Food: %d" % current_county.economy.resources.food
	$TabContainer/EconomyTab/GoldLabel.text = "Gold: %d" % current_county.economy.resources.gold
	
	# 更新军事标签
	$TabContainer/MilitaryTab/PowerLabel.text = "Power: %.1f" % current_county.military.power
	$TabContainer/MilitaryTab/UnitsLabel.text = "Units: %d" % current_county.military.units.size()
	
	# 更新外交标签
	$TabContainer/DiplomacyTab/AlliesLabel.text = "Allies: %d" % current_county.diplomacy.allies.size()

func _connect_signals() -> void:
	current_county.economy_updated.connect(_on_economy_updated)
	current_county.military_changed.connect(_on_military_changed)
	current_county.diplomacy_event.connect(_on_diplomacy_event)

func _on_economy_updated(gdp: float, resources: Dictionary) -> void:
	$TabContainer/EconomyTab/GDPLabel.text = tr("GDP_LABEL") % gdp
	$TabContainer/EconomyTab/FoodLabel.text = tr("FOOD_LABEL") % resources.food
	$TabContainer/EconomyTab/GoldLabel.text = tr("GOLD_LABEL") % resources.gold

func _on_military_changed(power: float) -> void:
	$TabContainer/MilitaryTab/PowerLabel.text = tr("POWER_LABEL") % power

func _on_diplomacy_event(event: String, target: County) -> void:
	if event == "relations_improved":
		$TabContainer/DiplomacyTab/StatusLabel.text = tr("RELATIONS_IMPROVED") % target.county_name

func _on_collect_taxes_pressed() -> void:
	current_county.collect_taxes()

func _on_train_unit_pressed(unit_type: String) -> void:
	current_county.train_unit(unit_type)

func _on_improve_relations_pressed(target: County) -> void:
	current_county.improve_relations(target)
