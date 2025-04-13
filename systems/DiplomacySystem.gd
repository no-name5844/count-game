class_name DiplomacySystem
extends Node

signal relation_changed(target: County, new_value: float)
signal alliance_formed(with: County)
signal war_declared(against: County)

var relations := {} # {County: relation_score}
var alliances := []
var wars := []

const RELATION_THRESHOLDS := {
	"alliance": 80.0,
	"war": -50.0
}

func improve_relations(target: County, amount: float = 10.0) -> void:
	if not target in relations:
		relations[target] = 0.0
	relations[target] += amount
	_check_relation_status(target)
	relation_changed.emit(target, relations[target])

func worsen_relations(target: County, amount: float = 10.0) -> void:
	if not target in relations:
		relations[target] = 0.0
	relations[target] -= amount
	_check_relation_status(target)
	relation_changed.emit(target, relations[target])

func _check_relation_status(target: County) -> void:
	if relations[target] >= RELATION_THRESHOLDS["alliance"] and not target in alliances:
		form_alliance(target)
	elif relations[target] <= RELATION_THRESHOLDS["war"] and not target in wars:
		declare_war(target)

func form_alliance(target: County) -> void:
	alliances.append(target)
	alliance_formed.emit(target)

func declare_war(target: County) -> void:
	wars.append(target)
	war_declared.emit(target)

func make_peace(target: County) -> void:
	if target in wars:
		wars.erase(target)
		relations[target] = 0.0
		relation_changed.emit(target, 0.0)
