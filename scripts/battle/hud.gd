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
const ROW := 28.0

var state: BattleState
var fighters := {}          # Combatant -> Fighter
## What the player is doing: "", "skill", "target", "pass" or "talk".
var mode := ""
var actor: Combatant
var targets: Array[Combatant] = []
var index := 0
var hint := ""
var banner := ""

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
var _denied_age := 9.0
var _frame := StyleBoxTexture.new()
var _pictures := {}         # kept here, or a picture is freed before it is drawn
var _font := ThemeDB.fallback_font


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.texture = _picture("ui/panel")
	_frame.set_texture_margin_all(16)


func _process(delta: float) -> void:
	_line_age += delta
	_banner_age += delta
	_denied_age += delta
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


## Returns {kind: "pass", member}, {kind: "finisher"} or {kind: "stop"}.
func choose_pass(members: Array[Combatant], finisher: bool) -> Dictionary:
	_options = []
	if finisher:
		_options.append({"kind": "finisher", "label": "All together"})
	for m in members:
		_options.append({"kind": "pass", "member": m, "label": m.name})
	_options.append({"kind": "stop", "label": "Stop"})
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
				_denied_age = 0.0
				Sfx.play("select", 0.6)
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
		_draw_enemy(foe)
	for i in state.party.size():
		_draw_card(state.party[i], i)
	match mode:
		"skill": _draw_skills()
		"target": _draw_targets()
		"pass": _draw_pass()
		"talk": _draw_line()
	if state.links > 0:
		_text(Vector2(28, 58), "x%d" % (state.links + 1), 40, GOLD, true)
	if banner != "" and _banner_age < 1.2:
		var fade := clampf((1.2 - _banner_age) * 4.0, 0.0, 1.0)
		_text(Vector2(480 - _width(banner, 18) / 2, 44), banner, 18, Color(PAPER, fade), true)
	if hint != "" and mode != "talk":
		_text(Vector2(480 - _width(hint, 14) / 2, 452), hint, 14, MUTED.lightened(0.3), true)


func _picture(path: String) -> Texture2D:
	if not _pictures.has(path):
		_pictures[path] = load("res://art/%s.png" % path)
	return _pictures[path]


func _icon(at: Vector2, icon: String, tint := Color.WHITE) -> void:
	draw_texture(_picture("ui/" + icon), at.round(), tint)


## A face at its real size, in the middle of rect. Uses face.png, or a piece of
## portrait.png while there is no face.png.
func _face(c: Combatant, rect: Rect2, tint := Color.WHITE) -> void:
	var folder := "characters/%s/" % c.id
	if ResourceLoader.exists("res://art/%sface.png" % folder):
		var face := _picture(folder + "face")
		var size := rect.size.min(face.get_size())
		draw_texture_rect_region(face, Rect2((rect.get_center() - size / 2.0).round(), size),
			Rect2(((face.get_size() - size) / 2.0).round(), size), tint)
		return
	var portrait := _picture(folder + "portrait")
	var side := portrait.get_height() * 0.58
	var piece := Vector2(side, side * rect.size.y / rect.size.x)
	var middle := Vector2(portrait.get_height() * 0.533, portrait.get_height() * 0.49)
	draw_texture_rect_region(portrait, rect, Rect2(middle - piece / 2.0, piece), tint)


func _panel(rect: Rect2, border := Color.TRANSPARENT) -> void:
	draw_style_box(_frame, rect)
	if border.a > 0.0:
		draw_rect(rect.grow(-1), border, false, 2.0)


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


func _draw_card(c: Combatant, i: int) -> void:
	var rect := Rect2(98 + i * 194.0, 466, 182, 64)
	var active := mode in ["skill", "target"] and c == actor
	var waiting := mode == "skill" and not _locked and c in _members
	if active:
		rect.position.y -= 6
	_panel(rect, GOLD if active else Color.TRANSPARENT)
	var spent := mode == "skill" and not _locked and not waiting
	var tint := Color(0.5, 0.48, 0.55) if spent else Color.WHITE
	if not c.alive():
		tint = Color(0.2, 0.18, 0.24)
	_face(c, Rect2(rect.position + Vector2(4, 4), Vector2(56, 56)), tint)
	if not c.alive():
		return
	var x := rect.position.x + 68
	var y := rect.position.y + 5
	_text(Vector2(x, y + 19), c.name, 13, PAPER * tint)
	if c == state.lead:
		_icon(Vector2(rect.end.x - 24, y + 3), "crown")
	if c.guarding:
		_icon(Vector2(rect.end.x - 44, y + 3), "shield")
	var part: float = float(_shown_hp.get(c, c.hp)) / c.max_hp
	_bar(Rect2(x, y + 27, 80, 7), part, HP_COLOR if part > 0.3 else DANGER)
	_text(Vector2(x + 86, y + 35), str(c.hp), 12, PAPER * tint)
	_bar(Rect2(x, y + 41, 80, 4), float(c.sp) / c.max_sp, SP_COLOR)
	if active:
		_text(Vector2(x + 86, y + 48), str(c.sp), 12, SP_COLOR.lightened(0.3))
	if waiting:
		_hot.append({"rect": rect, "kind": "card", "member": c})


func _draw_enemy(foe: Combatant) -> void:
	var f: Fighter = fighters[foe]
	var top := f.position + Vector2(0, -f.height - 22 - foe.data.get("hover", 0))
	var bar := Rect2(top - Vector2(32, 0), Vector2(64, 4))
	# An enemy next to the party must not cover what someone is saying.
	if not fighters.values().any(func(other: Fighter) -> bool: return other.bubble_area().intersects(bar.grow(2))):
		_bar(bar, float(_shown_hp.get(foe, foe.hp)) / foe.max_hp, DANGER)
	if foe.down:
		for i in 3:
			var turn := Time.get_ticks_msec() / 300.0 + i * TAU / 3.0
			_icon(top + Vector2(cos(turn) * 22.0 - 8, sin(turn) * 5.0 + 8), "stun")


func _menu_spot(rows: int, wide: float) -> Vector2:
	var at: Vector2 = fighters[actor].position
	var x := at.x + 56
	if at.x > 430:
		x = at.x - 70 - wide
	return Vector2(clampf(x, 10, 950 - wide), clampf(at.y - 140, 66, 446 - rows * ROW - 16))


## Draws the frame and highlight. Returns where each row starts.
func _list(rows: int, wide: float) -> Vector2:
	var at := _menu_spot(rows, wide)
	_panel(Rect2(at, Vector2(wide, rows * ROW + 12)))
	for i in rows:
		var rect := Rect2(at + Vector2(6, 6 + i * ROW), Vector2(wide - 12, ROW))
		_hot.append({"rect": rect, "kind": "row", "index": i})
		if i == index:
			draw_rect(rect, Color(PAPER, 0.16))
			draw_rect(Rect2(rect.position, Vector2(3, ROW)), GOLD)
	return at + Vector2(6, 6)


func _skill_icon(skill: Dictionary) -> String:
	if skill["element"] != "":
		return "elements/" + skill["element"]
	return "heal" if skill.has("heal") else "shield"


func _draw_skills() -> void:
	var list := actor.skills()
	var at := _list(list.size(), 176.0)
	for i in list.size():
		var skill: Dictionary = list[i]
		var usable := state.can_use(actor, skill)
		var tint := Color.WHITE if usable else Color(1, 1, 1, 0.35)
		var y := at.y + i * ROW
		_icon(Vector2(at.x + 10, y + 6), _skill_icon(skill), tint)
		_text(Vector2(at.x + 36, y + 19), skill["name"], 14, PAPER * tint)
		if skill["target"] == "all_enemies":
			for dot in 3:
				draw_circle(Vector2(at.x + 44 + _width(skill["name"], 14) + dot * 6, y + 15), 2.0, MUTED * tint)
		if skill["cost"] > 0:
			var denied := i == index and _denied_age < 0.4
			_text(Vector2(at.x + 142, y + 19), str(skill["cost"]), 12,
				DANGER if denied else SP_COLOR.lightened(0.3) * tint)


func _draw_targets() -> void:
	for i in targets.size():
		var f: Fighter = fighters[targets[i]]
		_hot.append({"rect": Rect2(f.position + Vector2(-46, -f.height), Vector2(92, f.height)), "kind": "row", "index": i})
	var c := targets[index]
	var f: Fighter = fighters[c]
	var top := f.position + Vector2(0, -f.height - 46 - c.data.get("hover", 0))
	_icon(top + Vector2(-8, sin(Time.get_ticks_msec() / 120.0) * 3.0), "cursor")
	if not c.is_party:
		_draw_known(c, top - Vector2(0, 12))


## Icons for what the player has found out: weaknesses are framed in gold,
## resisted elements are faded and crossed out. Nothing is shown until tried.
func _draw_known(foe: Combatant, at: Vector2) -> void:
	var found: Array = FightData.ELEMENTS.keys().filter(func(e: String) -> bool:
		return _known(foe, e) in ["weak", "resist"])
	var x := at.x - found.size() * 12.0
	for element: String in found:
		var box := Rect2(x + 1, at.y - 12, 22, 22)
		draw_rect(box, Color(INK, 0.85))
		if _known(foe, element) == "weak":
			draw_rect(box, GOLD, false, 2.0)
			_icon(box.position + Vector2(3, 3), "elements/" + element)
		else:
			_icon(box.position + Vector2(3, 3), "elements/" + element, Color(1, 1, 1, 0.35))
			draw_line(box.position + Vector2(3, 19), box.position + Vector2(19, 3), DANGER, 2.0)
		x += 24.0


func _draw_pass() -> void:
	var at := _list(_options.size(), 168.0)
	for i in _options.size():
		var option := _options[i]
		var spot := Vector2(at.x + 6, at.y + i * ROW + 1)
		if option.has("member"):
			_face(option["member"], Rect2(spot, Vector2(50, 26)))
		else:
			_icon(spot + Vector2(17, 5), option["kind"])
		_text(spot + Vector2(60, 18), option["label"], 14, GOLD if option["kind"] == "finisher" else PAPER)


func _draw_line() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(INK, 0.45))
	draw_rect(Rect2(0, 392, 960, 148), Color(INK, 0.96))
	draw_rect(Rect2(0, 392, 960, 3), _speaker.data["color"])
	# The portrait is drawn at its real size, standing on the bottom edge.
	var portrait := _picture("characters/%s/portrait" % _speaker.id)
	draw_texture(portrait, Vector2(24, 540 - portrait.get_height()))
	var x := 48.0 + portrait.get_width()
	_text(Vector2(x, 428), _speaker.name, 20, _speaker.data["color"].lightened(0.35))
	draw_multiline_string(_font, Vector2(x, 460), _line.left(int(_line_age * 45.0)), HORIZONTAL_ALIGNMENT_LEFT, 936 - x, 20, -1, PAPER)
