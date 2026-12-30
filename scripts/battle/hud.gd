class_name BattleHud
extends Control
## Everything drawn over the fight: party cards, menus, dialogue, banners.
## The battle calls choose_action / choose_pass / tell and awaits the answer.

signal answered(value: Variant)

const INK := Color("171022")
const PAPER := Color("f4ecdc")
const MUTED := Color("a99fb8")
const GOLD := Color("ffd166")
const HP_COLOR := Color("5fd38d")
const SP_COLOR := Color("5aa9e6")
const DANGER := Color("ff5a5f")
const ROW := 26.0
const MENU_WIDTH := 236.0

var state: BattleState
var fighters := {}          # Combatant -> Fighter
## What the player is doing: "", "skill", "target", "pass" or "talk".
var mode := ""
var actor: Combatant
var targets: Array[Combatant] = []
var index := 0
var hint := ""
var banner := ""
var reaction_help := false

var _members: Array[Combatant] = []
var _locked := false
var _skill: Dictionary
var _options: Array[Dictionary] = []
var _hot: Array[Dictionary] = []
var _remembered := {}       # actor id -> last menu row
var _shown_hp := {}
var _speaker: Combatant
var _line := ""
var _line_age := 0.0
var _banner_age := 0.0
var _portraits := {}        # kept here, or the picture is freed before it is drawn
var _font := ThemeDB.fallback_font


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_line_age += delta
	_banner_age += delta
	for c: Combatant in fighters:
		_shown_hp[c] = move_toward(_shown_hp.get(c, c.hp), c.hp, delta * maxf(40.0, c.max_hp))
	queue_redraw()


# --- questions the battle asks ---

## Which member acts, with what, on whom. With locked, only the given member may act.
func choose_action(members: Array[Combatant], locked := false) -> Dictionary:
	_members = members
	_locked = locked
	if actor not in members:
		actor = members[0]
	_open_skills()
	return await answered


## Returns {kind: "pass", member}, {kind: "finisher"} or {kind: "end"}.
func choose_pass(members: Array[Combatant], finisher: bool) -> Dictionary:
	_options = []
	if finisher:
		_options.append({"kind": "finisher", "label": "TEAM FINISHER", "note": "Everyone attacks. Ends your turn."})
	for m in members:
		_options.append({"kind": "pass", "member": m, "label": "Pass to " + m.name,
			"note": "Free action, +%d%% damage" % roundi((state.links + 1) * FightData.RULES["chain_bonus"] * 100)})
	_options.append({"kind": "end", "label": "Stop here", "note": "End the chain"})
	index = 0
	mode = "pass"
	return await answered


## A line of dialogue with a portrait. Moves on by itself if nobody presses anything.
func tell(speaker: Combatant, line: String, time := 4.5) -> void:
	_speaker = speaker
	_line = line
	_line_age = 0.0
	mode = "talk"
	while mode == "talk" and _line_age < time:
		await get_tree().process_frame
	mode = ""


func announce(text: String) -> void:
	banner = text
	_banner_age = 0.0


# --- input ---

func _unhandled_input(event: InputEvent) -> void:
	if mode == "":
		return
	if event is InputEventMouseMotion:
		_hover(event.position)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if mode == "talk":
				_finish_line()
			elif _hover(event.position):
				_confirm()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_back()
	elif event.is_action_pressed("ui_accept"):
		if mode == "talk":
			_finish_line()
		else:
			_confirm()
	elif event.is_action_pressed("ui_cancel"):
		_back()
	elif event.is_action_pressed("ui_down", true):
		_step(1)
	elif event.is_action_pressed("ui_up", true):
		_step(-1)
	elif event.is_action_pressed("ui_right"):
		_step(1) if mode == "target" else _switch(1)
	elif event.is_action_pressed("ui_left"):
		_step(-1) if mode == "target" else _switch(-1)
	else:
		return
	get_viewport().set_input_as_handled()


func _finish_line() -> void:
	# The first press completes the text, the second closes it.
	if _line_age * 45.0 < _line.length():
		_line_age = _line.length() / 45.0
	else:
		mode = ""


func _hover(point: Vector2) -> bool:
	for area in _hot:
		if area["rect"].has_point(point):
			if area["kind"] == "card":
				if area["member"] != actor:
					actor = area["member"]
					_open_skills()
				return false
			index = area["index"]
			return true
	return false


func _count() -> int:
	match mode:
		"skill": return actor.skills().size()
		"target": return targets.size()
		"pass": return _options.size()
	return 0


func _step(by: int) -> void:
	if _count() == 0:
		return
	index = posmod(index + by, _count())
	Sfx.play("select")


func _switch(by: int) -> void:
	if mode != "skill" or _locked or _members.size() < 2:
		return
	_remembered[actor.id] = index
	actor = _members[posmod(_members.find(actor) + by, _members.size())]
	_open_skills()
	Sfx.play("select")


func _open_skills() -> void:
	mode = "skill"
	index = _remembered.get(actor.id, 0)


func _back() -> void:
	if mode == "target":
		_open_skills()
		Sfx.play("select")


func _confirm() -> void:
	match mode:
		"skill":
			_skill = actor.skills()[index]
			if not state.can_use(actor, _skill):
				announce("Not enough SP")
				return
			_remembered[actor.id] = index
			if _skill["target"] == "enemy":
				targets = state.living(state.enemies)
			elif _skill["target"] == "ally":
				targets = state.living(state.party)
			else:
				_answer({"actor": actor, "skill": _skill, "target": null})
				return
			mode = "target"
			index = _best_target()
			Sfx.play("select")
		"target":
			_answer({"actor": actor, "skill": _skill, "target": targets[index]})
		"pass":
			_answer(_options[index])


func _answer(value: Dictionary) -> void:
	mode = ""
	Sfx.play("confirm")
	answered.emit(value)


## Start on a known weakness, or on the friend who is most hurt.
func _best_target() -> int:
	var best := 0
	for i in targets.size():
		if _skill["target"] == "ally":
			if targets[i].hp * targets[best].max_hp < targets[best].hp * targets[i].max_hp:
				best = i
		elif _known(targets[i], _skill["element"]) == "weak" and not targets[i].down:
			return i
	return best


func _known(foe: Combatant, element: String) -> String:
	return foe.affinity(element) if foe.discovered.has(element) else "unknown"


# --- drawing ---

func _draw() -> void:
	_hot.clear()
	if state == null:
		return
	for foe in state.living(state.enemies):
		_draw_enemy_bar(foe)
	for i in state.party.size():
		_draw_card(state.party[i], i)
	match mode:
		"skill": _draw_skills()
		"target": _draw_targets()
		"pass": _draw_pass()
		"talk": _draw_line()
	if state.links > 0:
		_text(Vector2(30, 60), "CHAIN x%d" % (state.links + 1), 30, GOLD, true)
		_text(Vector2(32, 80), "+%d%% damage" % roundi(state.links * FightData.RULES["chain_bonus"] * 100), 14, PAPER, true)
	if banner != "" and _banner_age < 1.6:
		var fade := clampf((1.6 - _banner_age) * 4.0, 0.0, 1.0)
		var wide := _width(banner, 22) + 48
		draw_rect(Rect2(480 - wide / 2, 22, wide, 36), Color(INK, 0.85 * fade))
		_text(Vector2(480 - wide / 2 + 24, 48), banner, 22, Color(PAPER, fade))
	if reaction_help and mode != "talk":
		_draw_keys([["Q", "Dodge", "no damage, tight timing"], ["W", "Block", "small damage, easier"],
			["E", "Cover", "a friend takes it"]])
	elif hint != "" and mode != "talk":
		var wide := _width(hint, 13) + 24
		draw_rect(Rect2(480 - wide / 2, 438, wide, 22), Color(INK, 0.7))
		_text(Vector2(480 - wide / 2 + 12, 454), hint, 13, PAPER)


func _portrait(c: Combatant) -> Texture2D:
	if not _portraits.has(c.id):
		_portraits[c.id] = SpriteArt.load_pose("res://art/characters/" + c.id, "portrait")
	return _portraits[c.id]


func _width(text: String, font_size: int) -> float:
	return _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


func _text(at: Vector2, text: String, font_size: int, color: Color, outline := false) -> void:
	if outline:
		draw_string_outline(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color(INK, color.a))
	draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _bar(rect: Rect2, part: float, color: Color) -> void:
	draw_rect(rect.grow(1), INK)
	draw_rect(rect, Color("3a2f4a"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(part, 0, 1), rect.size.y)), color)


func _draw_keys(keys: Array) -> void:
	var x := 170.0
	for k in keys:
		draw_rect(Rect2(x, 434, 24, 24), PAPER)
		_text(Vector2(x + 7, 452), k[0], 16, INK)
		_text(Vector2(x + 31, 446), k[1], 14, PAPER, true)
		_text(Vector2(x + 31, 459), k[2], 11, MUTED.lightened(0.3), true)
		x += 222.0


func _draw_card(c: Combatant, i: int) -> void:
	var rect := Rect2(14 + i * 235.0, 468, 227, 62)
	var choosing := mode in ["skill", "target"]
	var active := choosing and c == actor
	var done := c.alive() and mode == "skill" and not _locked and c not in _members
	if active:
		rect.position.y -= 6
		draw_rect(rect.grow(2), GOLD)
	draw_rect(rect, Color("251a36") if c.alive() else Color("120c1a"))
	var portrait := _portrait(c)
	var side := portrait.get_height() * 0.58
	draw_texture_rect_region(portrait, Rect2(rect.position + Vector2(3, 3), Vector2(56, 56)),
		Rect2((portrait.get_height() - side) * 0.42, portrait.get_height() * 0.2, side, side),
		Color.WHITE if c.alive() else Color(0.25, 0.22, 0.3))
	var x := rect.position.x + 68
	var y := rect.position.y
	_text(Vector2(x, y + 18), c.name, 15, PAPER if c.alive() else MUTED.darkened(0.4))
	if not c.alive():
		_text(Vector2(x, y + 40), "Gone", 13, MUTED.darkened(0.3))
		return
	if c == state.lead:
		_text(Vector2(x + _width(c.name, 15) + 8, y + 17), "LEAD", 11, GOLD)
	if c.guarding:
		_text(Vector2(rect.end.x - 44, y + 17), "GUARD", 11, SP_COLOR)
	elif done:
		_text(Vector2(rect.end.x - 38, y + 17), "acted", 11, MUTED)
	var part: float = float(_shown_hp.get(c, c.hp)) / c.max_hp
	_bar(Rect2(x, y + 27, 98, 9), part, HP_COLOR if part > 0.3 else DANGER)
	_text(Vector2(x + 104, y + 36), "%d" % c.hp, 13, PAPER)
	_bar(Rect2(x, y + 44, 98, 5), float(c.sp) / c.max_sp, SP_COLOR)
	_text(Vector2(x + 104, y + 51), "%d SP" % c.sp, 11, SP_COLOR.lightened(0.3))
	if mode == "skill" and not _locked and c in _members:
		_hot.append({"rect": rect, "kind": "card", "member": c})


func _draw_enemy_bar(foe: Combatant) -> void:
	var f: Fighter = fighters[foe]
	var at := f.position + Vector2(-44, -f.height - 26 - foe.data.get("hover", 0))
	_text(at + Vector2(0, -6), foe.name, 12, PAPER, true)
	_bar(Rect2(at, Vector2(88, 6)), float(_shown_hp.get(foe, foe.hp)) / foe.max_hp, DANGER)
	if foe.down:
		_text(at + Vector2(94, 7), "DOWN", 12, GOLD, true)


func _menu_spot(rows: int) -> Vector2:
	var at: Vector2 = fighters[actor].position
	var x := at.x + 54
	if at.x > 430:
		x = at.x - 70 - MENU_WIDTH
	return Vector2(clampf(x, 10, 950 - MENU_WIDTH), clampf(at.y - 150, 66, 424 - rows * ROW - 34))


func _panel(at: Vector2, title: String, rows: int, note: String) -> void:
	var rect := Rect2(at, Vector2(MENU_WIDTH, 28 + rows * ROW + 24))
	draw_rect(rect, Color(INK, 0.92))
	draw_rect(Rect2(at, Vector2(4, rect.size.y)), actor.data["color"] if actor else GOLD)
	_text(at + Vector2(14, 20), title, 15, GOLD)
	_text(at + Vector2(14, rect.size.y - 8), note, 11, MUTED)


func _row(at: Vector2, i: int) -> bool:
	var rect := Rect2(at + Vector2(4, 28 + i * ROW), Vector2(MENU_WIDTH - 4, ROW))
	_hot.append({"rect": rect, "kind": "row", "index": i})
	if i == index:
		draw_rect(rect, PAPER)
	return i == index


func _draw_skills() -> void:
	var list := actor.skills()
	var at := _menu_spot(list.size())
	_panel(at, actor.name, list.size(), list[index]["text"])
	if not _locked and _members.size() > 1:
		_text(at + Vector2(MENU_WIDTH - 92, 19), "< > switch", 12, MUTED)
	for i in list.size():
		var skill: Dictionary = list[i]
		var on := _row(at, i)
		var usable := state.can_use(actor, skill)
		var ink := INK if on else (PAPER if usable else MUTED.darkened(0.3))
		var y := at.y + 28 + i * ROW + 18
		var x := at.x + 14
		if skill["element"] != "":
			draw_circle(Vector2(x + 5, y - 5), 6, INK)
			draw_circle(Vector2(x + 5, y - 5), 5, FightData.ELEMENTS[skill["element"]]["color"])
		_text(Vector2(x + 18, y), skill["name"], 14, ink)
		if skill["element"] != "":
			_text(Vector2(at.x + 130, y), FightData.ELEMENTS[skill["element"]]["name"], 11, ink.lerp(MUTED, 0.4))
		if skill["cost"] > 0:
			_text(Vector2(at.x + MENU_WIDTH - 44, y), "%d SP" % skill["cost"], 11, ink)


func _draw_targets() -> void:
	for i in targets.size():
		var f: Fighter = fighters[targets[i]]
		_hot.append({"rect": Rect2(f.position + Vector2(-46, -f.height), Vector2(92, f.height)), "kind": "row", "index": i})
	var c := targets[index]
	var spot: Vector2 = fighters[c].position
	var top: float = spot.y - fighters[c].height - 62 - c.data.get("hover", 0)
	var bob := sin(Time.get_ticks_msec() / 120.0) * 3.0
	draw_colored_polygon([Vector2(spot.x - 10, top + bob), Vector2(spot.x + 10, top + bob), Vector2(spot.x, top + 13 + bob)], GOLD)
	if c.is_party:
		return
	# What we know about this enemy.
	var at := Vector2(clampf(spot.x - 290, 10, 680), clampf(spot.y - 130, 66, 330))
	draw_rect(Rect2(at, Vector2(232, 84)), Color(INK, 0.92))
	var i := 0
	for element in FightData.ELEMENTS:
		var info: Dictionary = FightData.ELEMENTS[element]
		var p := at + Vector2(10 + (i % 2) * 113, 20 + (i / 2) * 25)
		if element == _skill["element"]:
			draw_rect(Rect2(p + Vector2(-5, -15), Vector2(108, 22)), Color(info["color"], 0.28))
		draw_circle(p + Vector2(4, -5), 4, info["color"])
		var known := _known(c, element)
		var word: String = {"weak": "WEAK", "resist": "resists", "normal": "normal", "unknown": "?"}[known]
		_text(p + Vector2(13, 0), info["name"], 12, PAPER)
		_text(p + Vector2(60, 0), word, 12, {"weak": GOLD, "resist": MUTED, "normal": PAPER, "unknown": MUTED}[known])
		i += 1


func _draw_pass() -> void:
	var at := _menu_spot(_options.size())
	_panel(at, "Opening! What now?", _options.size(), _options[index]["note"])
	for i in _options.size():
		var on := _row(at, i)
		var special: bool = _options[i]["kind"] == "finisher"
		var y := at.y + 28 + i * ROW + 18
		if _options[i].has("member"):
			draw_circle(Vector2(at.x + 19, y - 5), 5, _options[i]["member"].data["color"])
		_text(Vector2(at.x + 32, y), _options[i]["label"], 14, INK if on else (GOLD if special else PAPER))


func _draw_line() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(INK, 0.45))
	draw_rect(Rect2(0, 392, 960, 148), Color(INK, 0.96))
	draw_rect(Rect2(0, 392, 960, 3), _speaker.data["color"])
	var portrait := _portrait(_speaker)
	var tall := 260.0
	draw_texture_rect(portrait, Rect2(24, 540 - tall, tall * portrait.get_width() / portrait.get_height(), tall), false)
	_text(Vector2(310, 428), _speaker.name, 20, _speaker.data["color"].lightened(0.35))
	draw_multiline_string(_font, Vector2(310, 460), _line.left(int(_line_age * 45.0)), HORIZONTAL_ALIGNMENT_LEFT, 600, 20, -1, PAPER)
