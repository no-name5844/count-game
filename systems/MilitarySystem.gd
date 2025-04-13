class_name MilitarySystem
extends Node

signal unit_trained(unit_type: String)
signal power_changed(new_power: float)

var units := []
var defense_buildings := []
var total_power := 100.0

const UNIT_TYPES := {
	"infantry": {"cost": {"gold": 50}, "power": 10},
	"cavalry": {"cost": {"gold": 100}, "power": 25},
	"archers": {"cost": {"gold": 75}, "power": 15}
}

func train_unit(unit_type: String) -> bool:
	if unit_type in UNIT_TYPES:
		var cost = UNIT_TYPES[unit_type]["cost"]
		if get_parent().economy.can_afford(cost):
			units.append(unit_type)
			get_parent().economy.spend_resources(cost)
			update_power()
			unit_trained.emit(unit_type)
			return true
	return false

func update_power() -> void:
	total_power = 0.0
	for unit in units:
		total_power += UNIT_TYPES[unit]["power"]
	total_power += defense_buildings.size() * 5.0
	power_changed.emit(total_power)

func build_defense(building_type: String) -> void:
	defense_buildings.append(building_type)
	update_power()

func attack(target: County) -> float:
	var attack_power = total_power * randf_range(0.8, 1.2)
	return attack_power
