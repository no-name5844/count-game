class_name EconomySystem
extends Node

signal resource_changed(resource_type: String, amount: float)
signal gdp_updated(value: float)

var resources := {
	"food": 1000.0,
	"wood": 500.0,
	"gold": 200.0
}

var gdp := 10000.0
var tax_rate := 0.2

func collect_taxes() -> float:
	var tax_income = gdp * tax_rate
	resources["gold"] += tax_income
	resource_changed.emit("gold", resources["gold"])
	return tax_income

func produce_resources():
	# 基础资源生产
	resources["food"] += 100
	resources["wood"] += 50
	
	resource_changed.emit("food", resources["food"])
	resource_changed.emit("wood", resources["wood"])

func update_gdp(growth_rate: float):
	gdp *= (1.0 + growth_rate)
	gdp_updated.emit(gdp)

func can_afford(cost: Dictionary) -> bool:
	for resource in cost:
		if resources.get(resource, 0.0) < cost[resource]:
			return false
	return true

func spend_resources(cost: Dictionary) -> void:
	if can_afford(cost):
		for resource in cost:
			resources[resource] -= cost[resource]
			resource_changed.emit(resource, resources[resource])
