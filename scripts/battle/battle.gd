extends Node2D
## Runs the fight: asks the player what to do, asks BattleState what happens,
## then shows it. All rules are in core/battle_state.gd and all numbers in
## data/fight_data.gd.

const PARTY_SPOTS := [Vector2(262, 330), Vector2(120, 318), Vector2(196, 418), Vector2(70, 408)]
const ENEMY_SPOTS := [Vector2(676, 408), Vector2(752, 322), Vector2(870, 400)]
const REACTIONS := {"dodge": "react_dodge", "block": "react_block", "cover": "react_cover"}

@export var intro := true

var state := BattleState.new()
var fighters := {}          # Combatant -> Fighter
var finished := ""

var _bark_wait := 4.0
var _shake := 0.0
var _first_chain := true
var _first_attack := true

@onready var arena: Node2D = $Arena
@onready var camera: Camera2D = $Camera
@onready var hud: BattleHud = $Overlay/Hud


func _ready() -> void:
	for i in state.party.size():
		_add_fighter(state.party[i], PARTY_SPOTS[i])
	for i in state.enemies.size():
		_add_fighter(state.enemies[i], ENEMY_SPOTS[i])
	hud.state = state
	hud.fighters = fighters
	_run()


func _add_fighter(who: Combatant, spot: Vector2) -> void:
	var fighter := Fighter.new()
	arena.add_child(fighter)
	fighter.setup(who, spot)
	fighters[who] = fighter


func _process(delta: float) -> void:
	_shake = move_toward(_shake, 0.0, delta * 30.0)
	camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	if hud.mode in ["skill", "target"]:
		_bark_wait -= delta
		if _bark_wait <= 0.0:
			_bark_wait = randf_range(6.0, 10.0)
			var talker: Combatant = state.living(state.party).pick_random()
			fighters[talker].say(talker.data["barks"].pick_random())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		var full := get_window().mode == Window.MODE_FULLSCREEN
		get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
	elif finished != "" and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		get_tree().reload_current_scene()


# --- the flow of the fight ---

func _run() -> void:
	await _wait(0.5)
	if intro:
		await hud.tell(state.lead, "Three of them. Find what hurts them, and don't let up.")
	while state.outcome() == "":
		await _party_phase()
		if state.outcome() == "":
			await _enemy_phase()
		if state.outcome() == "":
			state.start_party_phase()
	await _ending()


func _party_phase() -> void:
	hud.announce("Your turn")
	while state.outcome() == "" and not state.ready_members().is_empty():
		hud.hint = "Arrows or mouse to choose, Enter to confirm, Esc to go back"
		var choice: Dictionary = await hud.choose_action(state.ready_members())
		hud.hint = ""
		await _take_action(choice)


func _take_action(choice: Dictionary) -> void:
	var actor: Combatant = choice["actor"]
	var result := await _perform(actor, choice["skill"], choice["target"])
	while result["can_pass"] or result["can_finish"]:
		if _first_chain:
			hud.hint = "You hit a weakness! Pass to a friend for a free attack. Knock everyone down for a finisher."
			_first_chain = false
		var answer: Dictionary = await hud.choose_pass(state.pass_targets(), result["can_finish"])
		hud.hint = ""
		if answer["kind"] == "end":
			break
		if answer["kind"] == "finisher":
			await _finisher()
			break
		# The next member runs in from where the last hit ended.
		var next: Combatant = answer["member"]
		fighters[actor].say(actor.data["pass_lines"].pick_random(), 1.2)
		var spot: Vector2 = fighters[actor].position
		Sfx.play("pass", 1.0 + state.links * 0.12)
		state.pass_to(next)
		fighters[actor].release()
		fighters[next].hush()
		await fighters[next].dash_to(spot, 0.28)
		actor = next
		hud.actor = next
		var only: Array[Combatant] = [next]
		choice = await hud.choose_action(only, true)
		result = await _perform(actor, choice["skill"], choice["target"])
	state.end_chain()
	for member in state.living(state.party):
		fighters[member].release()


func _enemy_phase() -> void:
	state.start_enemy_phase()
	for foe in state.enemies:
		fighters[foe].release()
	await _wait(0.4)
	hud.announce("Enemy turn")
	hud.reaction_help = true
	await _wait(1.6 if _first_attack else 0.7)
	_first_attack = false
	for foe in state.living(state.enemies):
		if state.outcome() != "":
			break
		await _enemy_attack(foe, foe.data["attacks"].pick_random())
	hud.reaction_help = false


func _ending() -> void:
	Engine.time_scale = 1.0
	await _wait(0.8)
	var alive := state.living(state.party)
	if state.outcome() == "victory":
		var fallen := state.party.size() - alive.size()
		await hud.tell(state.lead, "That's all of them. Is everyone still standing?" if fallen == 0
			else "We won. So why does it feel so quiet?")
	finished = state.outcome()
	$Overlay/End.visible = true
	$Overlay/End/Title.text = "Victory" if finished == "victory" else "The party has fallen"


# --- party actions ---

func _perform(actor: Combatant, skill: Dictionary, target: Combatant) -> Dictionary:
	var fighter: Fighter = fighters[actor]
	fighter.hush()
	if skill["target"] == "self":
		var guarded := state.use_skill(actor, skill)
		Sfx.play("block", 1.3)
		fighter.flash(BattleHud.SP_COLOR, 0.4)
		_float_text(fighter.chest(), "Guard", BattleHud.SP_COLOR)
		await _wait(0.35)
		return guarded
	hud.announce(skill["name"])
	var ranged: bool = skill.get("ranged", false)
	var aims: Array[Combatant] = [target]
	if skill["target"] == "all_enemies":
		aims = state.living(state.enemies)
	if ranged:
		fighter.acting = true
		await fighter.dash_to(fighter.position + Vector2(18, 0), 0.15)
		fighter.pose("attack")
		var tint: Color = BattleHud.HP_COLOR
		if skill["element"] != "":
			tint = FightData.ELEMENTS[skill["element"]]["color"]
		for aim in aims:
			if aim != actor:
				_shoot(fighter.chest() + Vector2(50, 0), fighters[aim].chest(), tint, 0.22)
		await _wait(0.22)
	else:
		var spot := Vector2(610, 372)
		if aims.size() == 1:
			spot = fighters[target].position + Vector2(-84, 3)
		fighter.pose("attack")
		await fighter.dash_to(spot, 0.22)

	var result := state.use_skill(actor, skill, target)
	await _show_hits(result["hits"], skill["element"])
	if not (result["can_pass"] or result["can_finish"]):
		await _wait(0.2)
	fighter.pose("idle")
	return result


func _finisher() -> void:
	hud.announce("TEAM FINISHER")
	Sfx.play("pass", 0.7)
	var living := state.living(state.party)
	for i in living.size():
		var f: Fighter = fighters[living[i]]
		f.hush()
		f.dash_to(Vector2(560 - (i % 2) * 40, 320 + i * 32), 0.35)
	await _wait(0.5)
	for i in 6:
		var f: Fighter = fighters[living[i % living.size()]]
		f.pose("attack")
		f.dash_to(Vector2(randf_range(640, 860), randf_range(320, 410)), 0.12)
		for foe in state.living(state.enemies):
			fighters[foe].flash(f.who.data["color"], 0.1)
		Sfx.play("hit", 1.0 + i * 0.1)
		_shake = 5.0
		await _wait(0.11)
	var result := state.finisher()
	await _show_hits(result["hits"], "", true)
	await _wait(0.3)


func _show_hits(hits: Array[Dictionary], element: String, big := false) -> void:
	var weak := false
	for hit in hits:
		var f: Fighter = fighters[hit["target"]]
		if hit["heal"]:
			Sfx.play("heal")
			f.flash(BattleHud.HP_COLOR, 0.5)
			_float_text(f.chest(), "+%d" % hit["amount"], BattleHud.HP_COLOR, 24)
			continue
		var strong: bool = hit["affinity"] == "weak" or big
		weak = weak or strong
		f.flash(Color.WHITE)
		_sparks(f.chest(), FightData.ELEMENTS[element]["color"] if element != "" else BattleHud.GOLD)
		_float_text(f.chest(), str(hit["amount"]), BattleHud.GOLD if strong else BattleHud.PAPER, 34 if strong else 24)
		if hit["affinity"] == "weak":
			_float_text(f.chest() + Vector2(0, 32), "WEAK!", BattleHud.GOLD, 20)
		elif hit["affinity"] == "resist":
			_float_text(f.chest() + Vector2(0, 26), "resisted", BattleHud.MUTED, 14)
		if hit["died"]:
			f.die()
		else:
			f.flinch(26.0 if strong else 12.0)
	if hits.is_empty() or hits[0]["heal"]:
		await _wait(0.4)
		return
	Sfx.play("weak" if weak else "hit")
	_shake = 9.0 if weak else 4.0
	if weak:
		await _slow_motion(0.12, 0.32)
	else:
		await _slow_motion(0.05, 0.05)
	await _wait(0.18)


# --- enemy attacks and reactions ---

func _enemy_attack(foe: Combatant, attack: Dictionary) -> void:
	var fighter: Fighter = fighters[foe]
	var target: Combatant = state.living(state.party).pick_random()
	hud.announce(attack["name"])
	for i in attack["hits"]:
		if not target.alive() or state.outcome() != "":
			break
		var victims: Array[Combatant] = [target]
		if attack["target"] == "all":
			victims = state.living(state.party)
		await _enemy_strike(fighter, attack, victims)
	fighter.release()
	await _wait(0.45)


func _enemy_strike(fighter: Fighter, attack: Dictionary, victims: Array[Combatant]) -> void:
	var impact: float = attack["windup"]
	var ranged: bool = attack.get("ranged", false)
	var lunge := minf(0.24, impact * 0.4)
	var main: Fighter = fighters[victims[0]]
	var rings: Array[ReactionRing] = []
	for v in victims:
		fighters[v].acting = true      # hold still, so the ring is easy to read
		var ring := ReactionRing.new()
		ring.position = fighters[v].chest()
		ring.duration = impact
		$Effects.add_child(ring)
		rings.append(ring)
	Sfx.play("warn")
	fighter.pose("idle")
	fighter.dash_to(fighter.position + Vector2(26, 0), impact - lunge)

	var clock := 0.0
	var reaction := "none"
	var tried := false
	var launched := false
	var coverer: Combatant = null
	while clock < impact or (not tried and clock < impact + FightData.RULES["late_grace"]):
		await get_tree().process_frame
		clock += get_process_delta_time()
		if not launched and clock >= impact - lunge:
			launched = true
			fighter.pose("attack")
			if ranged:
				for v in victims:
					_shoot(fighter.chest() + Vector2(-40, 0), fighters[v].chest(), fighter.who.data["color"], lunge)
			else:
				fighter.dash_to(main.position + Vector2(88, 3), lunge)
		for ring in rings:
			ring.time_left = impact - clock
		if tried:
			continue
		for kind: String in REACTIONS:
			if not Input.is_action_just_pressed(REACTIONS[kind]):
				continue
			if kind == "cover":
				coverer = state.coverer_for(victims[0]) if victims.size() == 1 else null
				if coverer == null:
					_float_text(main.chest(), "Can't cover this!", BattleHud.MUTED, 14)
					continue
			tried = true
			var good := ReactionJudge.judge(kind, clock, impact)
			if good:
				reaction = kind
				_show_reaction(kind, victims, coverer)
			else:
				_float_text(main.chest() + Vector2(0, -40), "Too early!", BattleHud.DANGER, 18)
			for ring in rings:
				ring.pressed = true
				ring.good = good
			break
	for ring in rings:
		ring.queue_free()

	var deaths: Array[Combatant] = []
	var new_lead: Combatant = null
	for v in victims:
		var result := state.enemy_hit(fighter.who, attack, v, reaction)
		var hit: Dictionary = result["hit"]
		var f: Fighter = fighters[hit["target"]]
		if result["new_lead"]:
			new_lead = result["new_lead"]
		if reaction == "dodge":
			_float_text(f.chest(), "Dodged!  +%d SP" % FightData.RULES["dodge_sp"], BattleHud.SP_COLOR.lightened(0.3), 18)
			continue
		f.flash(Color.WHITE if reaction == "none" else BattleHud.SP_COLOR)
		_float_text(f.chest(), str(hit["amount"]), BattleHud.DANGER.lightened(0.25), 28 if reaction == "none" else 20)
		_sparks(f.chest(), fighter.who.data["color"])
		if hit["died"]:
			deaths.append(hit["target"])
		else:
			f.flinch(18.0 if reaction == "none" else 7.0)
	if reaction != "dodge":
		Sfx.play("hit" if reaction == "none" else "block")
		_shake = 7.0 if reaction == "none" else 3.0
		await _slow_motion(0.05, 0.07)
	await _wait(0.25)
	for dead in deaths:
		await _mourn(dead)
	if new_lead and new_lead.alive():
		await hud.tell(new_lead, new_lead.data["lead_line"])
		hud.announce("%s takes the lead" % new_lead.name)
		await _wait(0.8)
	for member in state.living(state.party):
		fighters[member].release()


func _show_reaction(kind: String, victims: Array[Combatant], coverer: Combatant) -> void:
	match kind:
		"dodge":
			Sfx.play("dodge")
			for v in victims:
				fighters[v].dash_to(fighters[v].position + Vector2(-62, -8), 0.16)
		"block":
			Sfx.play("block", 1.4)
			for v in victims:
				fighters[v].flash(BattleHud.SP_COLOR, 0.3)
		"cover":
			Sfx.play("pass", 1.3)
			fighters[coverer].dash_to(fighters[victims[0]].position + Vector2(40, 4), 0.12)
			_float_text(fighters[coverer].chest(), "Cover!", BattleHud.GOLD, 18)


## Everything stops when someone dies. Two friends get to speak.
func _mourn(dead: Combatant) -> void:
	Sfx.play("death")
	hud.reaction_help = false
	Engine.time_scale = 0.35
	await fighters[dead].die()
	Engine.time_scale = 1.0
	await _wait(0.6)
	var friends := state.living(state.party)
	friends.shuffle()
	for friend in friends.slice(0, 2):
		await hud.tell(friend, friend.data["grief"][dead.id])
	hud.reaction_help = true


# --- effects ---

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _slow_motion(speed: float, real_seconds: float) -> void:
	Engine.time_scale = speed
	await get_tree().create_timer(real_seconds, true, false, true).timeout
	Engine.time_scale = 1.0


func _shoot(from: Vector2, to: Vector2, color: Color, time: float) -> void:
	var bolt := Line2D.new()
	bolt.width = 7.0
	bolt.default_color = color.lightened(0.3)
	bolt.begin_cap_mode = Line2D.LINE_CAP_ROUND
	bolt.end_cap_mode = Line2D.LINE_CAP_ROUND
	var way := (to - from).normalized()
	bolt.points = [way * -26.0, Vector2.ZERO]
	bolt.position = from
	$Effects.add_child(bolt)
	var fly := bolt.create_tween()
	fly.tween_property(bolt, "position", to, time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fly.tween_callback(bolt.queue_free)


func _sparks(at: Vector2, color: Color) -> void:
	var burst := CPUParticles2D.new()
	burst.position = at
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 18
	burst.lifetime = 0.45
	burst.direction = Vector2.UP
	burst.spread = 180.0
	burst.initial_velocity_min = 90.0
	burst.initial_velocity_max = 260.0
	burst.gravity = Vector2(0, 420)
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 5.0
	burst.color = color
	burst.finished.connect(burst.queue_free)
	$Effects.add_child(burst)
	burst.emitting = true


func _float_text(at: Vector2, text: String, color: Color, font_size := 18) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", BattleHud.INK)
	label.add_theme_constant_override("outline_size", 7)
	label.z_index = 60
	$Effects.add_child(label)
	label.position = at - label.get_minimum_size() / 2.0 + Vector2(0, -20)
	var rise := label.create_tween()
	rise.tween_property(label, "position:y", label.position.y - 34.0, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	rise.tween_property(label, "modulate:a", 0.0, 0.25)
	rise.tween_callback(label.queue_free)
