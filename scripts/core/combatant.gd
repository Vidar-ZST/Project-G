class_name Combatant
extends RefCounted
## One fighter's state. No graphics here, only numbers.

var id: String
var name: String
var data: Dictionary
var is_party: bool
var max_hp: int
var hp: int
var max_sp: int
var sp: int
var weak: Array
var resist: Array
var down := false
var guarding := false
## Elements the player has already tried on this enemy.
var discovered := {}


func _init(source: Dictionary, party: bool) -> void:
	data = source
	is_party = party
	id = source["id"]
	name = source["name"]
	max_hp = source["hp"]
	hp = max_hp
	max_sp = source.get("sp", 0)
	sp = max_sp
	weak = source.get("weak", [])
	resist = source.get("resist", [])


func alive() -> bool:
	return hp > 0


## "weak", "resist" or "normal".
func affinity(element: String) -> String:
	if element in weak:
		return "weak"
	if element in resist:
		return "resist"
	return "normal"


func skills() -> Array:
	return data["skills"] + [FightData.GUARD]


func skill(skill_id: String) -> Dictionary:
	for entry in skills():
		if entry["id"] == skill_id:
			return entry
	return {}
