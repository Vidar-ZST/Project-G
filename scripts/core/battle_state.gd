class_name BattleState
extends RefCounted
## The rules of the fight, with no graphics or input.
## battle.gd asks this what happened, then shows it.
##
## A round: every living member acts once, in any order, then the enemies act.
## Hitting a weakness knocks an enemy down and opens a chain: the action can be
## passed to a teammate as a free extra action with bonus damage.

var party: Array[Combatant] = []
var enemies: Array[Combatant] = []
var lead: Combatant
var links := 0
var round_number := 1

var _acted := {}
var _chain: Array[Combatant] = []
var _free_actor: Combatant


func _init(party_data := FightData.PARTY, enemy_data := FightData.ENEMIES) -> void:
	for entry in party_data:
		party.append(Combatant.new(entry, true))
	for entry in enemy_data:
		enemies.append(Combatant.new(entry, false))
	lead = party[0]


func living(group: Array[Combatant]) -> Array[Combatant]:
	return group.filter(func(c: Combatant) -> bool: return c.alive())


## Living members who still have their action this round.
func ready_members() -> Array[Combatant]:
	return living(party).filter(func(c: Combatant) -> bool: return not _acted.has(c))


func outcome() -> String:
	if living(enemies).is_empty():
		return "victory"
	if living(party).is_empty():
		return "defeat"
	return ""


func can_use(actor: Combatant, skill: Dictionary) -> bool:
	return actor.alive() and actor.sp >= skill["cost"]


## Returns {hits, can_pass, can_finish}. Each hit is
## {target, amount, affinity, knocked_down, died, heal}.
func use_skill(actor: Combatant, skill: Dictionary, target: Combatant = null) -> Dictionary:
	actor.sp -= skill["cost"]
	if actor == _free_actor:
		_free_actor = null
	else:
		end_chain()
		_acted[actor] = true
	_chain.append(actor)

	var hits: Array[Dictionary] = []
	var opening := false
	match skill["target"]:
		"self":
			actor.guarding = true
			actor.sp = mini(actor.max_sp, actor.sp + FightData.RULES["guard_sp"])
		"ally":
			var before := target.hp
			target.hp = mini(target.max_hp, target.hp + skill["heal"])
			hits.append({"target": target, "amount": target.hp - before, "affinity": "normal",
				"knocked_down": false, "died": false, "heal": true})
		_:
			var targets: Array[Combatant] = living(enemies)
			if skill["target"] == "enemy":
				targets = [target]
			for foe in targets:
				var hit := _strike(foe, skill)
				hits.append(hit)
				opening = opening or hit["opening"]

	var fighting := outcome() == ""
	return {
		"hits": hits,
		"can_pass": fighting and opening and not pass_targets().is_empty(),
		"can_finish": fighting and opening and _all_enemies_down(),
	}


func _strike(foe: Combatant, skill: Dictionary) -> Dictionary:
	var affinity := foe.affinity(skill["element"])
	foe.discovered[skill["element"]] = true
	var amount: float = skill["power"] * (1.0 + FightData.RULES["chain_bonus"] * links)
	if affinity == "weak":
		amount *= FightData.RULES["weak_multiplier"]
	elif affinity == "resist":
		amount *= FightData.RULES["resist_multiplier"]
	if foe.down:
		amount *= FightData.RULES["down_multiplier"]
	var opening := affinity == "weak" and not foe.down
	foe.hp = maxi(0, foe.hp - roundi(amount))
	if not foe.alive():
		foe.down = false
	elif opening:
		foe.down = true
	return {"target": foe, "amount": roundi(amount), "affinity": affinity, "opening": opening,
		"knocked_down": opening and foe.alive(), "died": not foe.alive(), "heal": false}


func _all_enemies_down() -> bool:
	return living(enemies).all(func(c: Combatant) -> bool: return c.down)


# --- chains ---

## Living teammates who haven't been part of this chain yet.
func pass_targets() -> Array[Combatant]:
	return living(party).filter(func(c: Combatant) -> bool: return c not in _chain)


func pass_to(member: Combatant) -> void:
	links += 1
	_free_actor = member


func end_chain() -> void:
	links = 0
	_chain.clear()
	_free_actor = null


## The whole party attacks at once, which uses up everyone's turn this round.
## Enemies stand up again afterwards.
func finisher() -> Dictionary:
	var amount: int = FightData.RULES["finisher_power"] * living(party).size()
	var hits: Array[Dictionary] = []
	for foe in living(enemies):
		foe.hp = maxi(0, foe.hp - amount)
		foe.down = false
		hits.append({"target": foe, "amount": amount, "affinity": "normal",
			"knocked_down": false, "died": not foe.alive(), "heal": false})
	for member in party:
		_acted[member] = true
	end_chain()
	return {"hits": hits}


# --- enemy turns ---

func start_enemy_phase() -> void:
	end_chain()
	for foe in enemies:
		foe.down = false


func start_party_phase() -> void:
	round_number += 1
	_acted.clear()
	for member in living(party):
		member.guarding = false
		member.sp = mini(member.max_sp, member.sp + FightData.RULES["round_sp"])


## The friend who would jump in front of target: the one with the most HP.
func coverer_for(target: Combatant) -> Combatant:
	var best: Combatant = null
	for member in living(party):
		if member != target and (best == null or member.hp > best.hp):
			best = member
	return best


## reaction is "none", "dodge", "block" or "cover".
## Returns {hit, new_lead}; new_lead is null unless the lead just died.
func enemy_hit(_enemy: Combatant, attack: Dictionary, target: Combatant, reaction: String) -> Dictionary:
	var victim := target
	var amount: float = attack["power"]
	match reaction:
		"dodge":
			amount = 0.0
			target.sp = mini(target.max_sp, target.sp + FightData.RULES["dodge_sp"])
		"block":
			amount *= FightData.RULES["block_multiplier"]
		"cover":
			var friend := coverer_for(target)
			if friend:
				victim = friend
				amount *= FightData.RULES["cover_multiplier"]
	if victim.guarding:
		amount *= FightData.RULES["guard_multiplier"]
	victim.hp = maxi(0, victim.hp - roundi(amount))

	var new_lead: Combatant = null
	if not victim.alive() and victim == lead and not living(party).is_empty():
		lead = living(party)[0]
		new_lead = lead
	return {
		"hit": {"target": victim, "amount": roundi(amount), "affinity": "normal",
			"knocked_down": false, "died": not victim.alive(), "heal": false},
		"new_lead": new_lead,
	}
