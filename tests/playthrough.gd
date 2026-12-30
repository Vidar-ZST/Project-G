extends SceneTree
## Plays whole fights through real key presses and reports how they went.
##   godot --headless --fixed-fps 60 --path . -s tests/playthrough.gd -- skill=good fights=3
## skill: good (chains and reacts), learning (reacts half the time), none (never reacts)
## shots=<folder> saves pictures (needs a window, so leave out --headless)
## mouse=yes plays by clicking instead of with the keyboard
## weaken=<id> starts the first fight with that party member almost dead ("all" for everyone)

const FOE_WEAK := {"kael": {"ash_hound": 0}, "mira": {"ash_hound": 1, "bone_knight": 0},
	"rook": {"gloom_wisp": 0}, "sera": {"bone_knight": 0, "gloom_wisp": 0}}

var skill := "good"
var fights := 1
var shots := ""
var weaken := ""
var mouse := false
var battle: Node
var hud: Node
var frames := 0
var busy := false
var seen := {}
var goal := {}
var react_roll := {}
var stuck := 0
var last_state := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var pair := arg.split("=")
		match pair[0]:
			"skill": skill = pair[1]
			"fights": fights = int(pair[1])
			"shots":
				shots = pair[1]
				# Only draw around each picture. Needs --fixed-fps; remove if GPU particles are added.
				RenderingServer.render_loop_enabled = false
			"weaken": weaken = pair[1]
			"mouse": mouse = true
			"seed": seed(int(pair[1]))
	change_scene_to_file("res://scenes/battle.tscn")
	process_frame.connect(_tick)


func _press(action: String) -> void:
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)


## Clicks the menu row or character with this number.
func _click(row: int) -> void:
	for area in hud._hot:
		if area["kind"] == "row" and area["index"] == row:
			_click_at(area["rect"].get_center())
			return


func _click_at(point: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = point
		root.push_input(event, true)


func _play_with_mouse() -> void:
	match hud.mode:
		"talk":
			_click_at(Vector2(480, 200))
		"skill":
			goal = _useful(hud._members)
			var who: Combatant = goal.get("who", hud._members[0])
			if hud.actor != who:
				for area in hud._hot:
					if area.get("member") == who:
						_click_at(area["rect"].get_center())
						return
			_click(goal.get("row", 0))
		"target":
			var ids: Array = hud.targets.map(func(t): return t.id)
			_click(maxi(0, ids.find(goal.get("foe", ""))))
		"pass":
			_click(0)


func _shot(name: String) -> void:
	if shots == "" or seen.has(name):
		return
	seen[name] = true
	busy = true
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [shots, name])
	RenderingServer.render_loop_enabled = false
	busy = false


func _tick() -> void:
	frames += 1
	if current_scene == null or not current_scene.is_node_ready():
		return
	if battle != current_scene:
		battle = current_scene
		hud = battle.hud
		frames = 0
		goal = {}
		for c in battle.state.party:
			if weaken in [c.id, "all"]:
				c.hp = 3
		weaken = ""
	if busy:
		return
	var now := "%s %s %s %s" % [hud.mode, hud.index, hud.actor, battle.state.round_number]
	stuck = 0 if now != last_state else stuck + 1
	last_state = now
	if stuck > 3000:
		print("STUCK in ", now)
		quit(1)
	_react()
	if battle.finished != "":
		_shot("end_" + battle.finished)
		if frames % 60 == 0:
			_report()
		return
	if frames % 14 != 0:
		return
	if mouse:
		_play_with_mouse()
		return
	match hud.mode:
		"talk":
			if hud._line_age > 1.8:
				_shot("talk_" + str(hud._speaker.id) + str(battle.state.living(battle.state.party).size()))
				_press("ui_accept")
		"skill":
			_pick_skill()
		"target":
			if hud.targets[hud.index].id == goal.get("foe", "") or hud.targets[hud.index].is_party:
				if not seen.has("target") and shots != "":
					_shot("target")
					return
				goal = {}
				_press("ui_accept")
			elif hud.targets.all(func(t): return t.id != goal.get("foe", "")):
				goal = {}
				_press("ui_accept")
			else:
				_press("ui_right")
		"pass":
			_shot("pass_finisher" if hud._options[0]["kind"] == "finisher" else "pass")
			if skill == "none" and hud._options[0]["kind"] != "finisher":
				if hud._options[hud.index]["kind"] == "end":
					_press("ui_accept")
				else:
					_press("ui_down")
				return
			var want := _useful(hud._options.filter(func(o): return o.has("member")).map(func(o): return o["member"]))
			if hud._options[0]["kind"] == "finisher" or want.is_empty() or hud._options[hud.index].get("member") == want["who"]:
				_press("ui_accept")
			else:
				_press("ui_down")


## A member and skill that knock down an enemy who is still standing.
func _useful(members: Array) -> Dictionary:
	var state: BattleState = battle.state
	for m in members:
		for foe in state.living(state.enemies):
			if not foe.down and FOE_WEAK[m.id].has(foe.id):
				var row: int = FOE_WEAK[m.id][foe.id]
				if state.can_use(m, m.skills()[row]):
					return {"who": m, "row": row, "foe": foe.id}
	return {}


func _pick_skill() -> void:
	if goal.is_empty():
		goal = _useful(hud._members)
		if goal.is_empty():
			var m: Combatant = hud._members[0]
			goal = {"who": m, "row": 0, "foe": battle.state.living(battle.state.enemies)[0].id}
	if hud.actor != goal["who"]:
		_press("ui_right")
	elif hud.index != goal["row"]:
		_press("ui_down")
	else:
		_shot("skill_chain" if hud._locked else "skill")
		if battle.state.links == 2:
			_shot("skill_chain3")
		_press("ui_accept")


func _react() -> void:
	for ring in battle.get_node("Effects").get_children():
		if not ring is ReactionRing:
			continue
		if ring.time_left < ring.duration * 0.45:
			_shot("ring")
		if not react_roll.has(ring):
			react_roll[ring] = randf() < {"good": 0.9, "learning": 0.5, "none": 0.0}[skill]
		if react_roll[ring] and not ring.pressed and ring.time_left < 0.1:
			_press(["react_dodge", "react_block", "react_cover"].pick_random())
			_shot("reacting")
		return


func _report() -> void:
	var state: BattleState = battle.state
	print("%s: %s in %d rounds, %d s, alive %s, lead %s" % [skill, battle.finished, state.round_number,
		frames / 60, state.living(state.party).map(func(c): return "%s %d/%d" % [c.name, c.hp, c.max_hp]), state.lead.name])
	fights -= 1
	if fights <= 0:
		quit()
	else:
		_press("ui_accept")
