extends SceneTree
## Rule tests. Run with:  godot --headless --path . -s tests/run_tests.gd

var failures := 0
var checks := 0
var current := ""


func _init() -> void:
	for method in get_method_list():
		if method["name"].begins_with("test_"):
			current = method["name"]
			call(current)
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func check(actual: Variant, expected: Variant, what: String) -> void:
	checks += 1
	if typeof(actual) != typeof(expected) or actual != expected:
		failures += 1
		print("FAIL %s: %s (got %s, expected %s)" % [current, what, actual, expected])


func member(b: BattleState, id: String) -> Combatant:
	for c in b.party + b.enemies:
		if c.id == id:
			return c
	return null


func act(b: BattleState, who: String, skill: String, target := "") -> Dictionary:
	var actor := member(b, who)
	return b.use_skill(actor, actor.skill(skill), member(b, target))


func ids(list: Array) -> Array:
	return list.map(func(c): return c.id)


# --- taking turns ---

func test_every_member_acts_once_per_round_in_any_order() -> void:
	var b := BattleState.new()
	check(ids(b.ready_members()), ["kael", "mira", "rook", "sera"], "all ready at start")
	act(b, "rook", "guard")
	check(ids(b.ready_members()), ["kael", "mira", "sera"], "rook has acted")
	b.start_enemy_phase()
	b.start_party_phase()
	check(b.ready_members().size(), 4, "all ready next round")
	check(b.round_number, 2, "round advances")


func test_skill_spends_sp_and_is_refused_without_enough() -> void:
	var b := BattleState.new()
	var mira := member(b, "mira")
	act(b, "mira", "frost_lance", "bone_knight")
	check(mira.sp, 40, "sp spent")
	mira.sp = 7
	check(b.can_use(mira, mira.skill("frost_lance")), false, "too little sp")
	check(b.can_use(mira, mira.skill("ember")), true, "free skill")


# --- damage ---

func test_weakness_resistance_and_normal_damage() -> void:
	var b := BattleState.new()
	check(act(b, "kael", "strike", "gloom_wisp")["hits"][0]["amount"], 18, "normal")
	check(act(b, "rook", "shot", "bone_knight")["hits"][0]["amount"], 9, "resisted (rounded)")
	check(act(b, "sera", "gleam", "bone_knight")["hits"][0]["amount"], 21, "weak")


func test_tried_elements_are_remembered() -> void:
	var b := BattleState.new()
	check(member(b, "ash_hound").discovered.has("blade"), false, "unknown first")
	act(b, "kael", "strike", "ash_hound")
	check(member(b, "ash_hound").discovered.has("blade"), true, "known after")


func test_mend_heals_without_passing_max() -> void:
	var b := BattleState.new()
	member(b, "rook").hp = 60
	act(b, "sera", "mend", "rook")
	check(member(b, "rook").hp, 88, "capped at max")


# --- chains ---

func test_weakness_knocks_down_and_opens_a_pass() -> void:
	var b := BattleState.new()
	var result := act(b, "kael", "strike", "ash_hound")
	check(member(b, "ash_hound").down, true, "knocked down")
	check(result["can_pass"], true, "pass offered")
	check(ids(b.pass_targets()), ["mira", "rook", "sera"], "anyone but the attacker")


func test_normal_hit_gives_no_pass() -> void:
	var b := BattleState.new()
	check(act(b, "kael", "strike", "gloom_wisp")["can_pass"], false, "no pass")


func test_enemy_already_down_gives_no_second_pass() -> void:
	var b := BattleState.new()
	act(b, "kael", "strike", "ash_hound")
	b.end_chain()
	check(act(b, "mira", "frost_lance", "ash_hound")["can_pass"], false, "already down")


func test_pass_is_a_free_action_with_bonus_damage() -> void:
	var b := BattleState.new()
	act(b, "kael", "strike", "ash_hound")
	b.pass_to(member(b, "rook"))
	var result := act(b, "rook", "shot", "gloom_wisp")
	check(result["hits"][0]["amount"], 32, "17 x1.5 weak x1.25 chain")
	b.end_chain()
	check("rook" in ids(b.ready_members()), true, "rook still has their own turn")


func test_pass_is_free_even_if_member_already_acted() -> void:
	var b := BattleState.new()
	act(b, "rook", "guard")
	act(b, "kael", "strike", "ash_hound")
	check("rook" in ids(b.pass_targets()), true, "can still receive")


func test_nobody_joins_the_same_chain_twice() -> void:
	var b := BattleState.new()
	act(b, "kael", "strike", "ash_hound")
	b.pass_to(member(b, "rook"))
	act(b, "rook", "shot", "gloom_wisp")
	check(ids(b.pass_targets()), ["mira", "sera"], "kael and rook are used up")
	b.end_chain()
	check(b.links, 0, "chain bonus resets")


func test_all_down_offers_finisher_that_hits_everyone() -> void:
	var b := BattleState.new()
	act(b, "kael", "strike", "ash_hound")
	b.pass_to(member(b, "rook"))
	check(act(b, "rook", "shot", "gloom_wisp")["can_finish"], false, "one still stands")
	b.pass_to(member(b, "sera"))
	check(act(b, "sera", "gleam", "bone_knight")["can_finish"], true, "all down")
	var before := member(b, "bone_knight").hp
	check(b.finisher()["hits"].size(), 3, "hits all three")
	check(before - member(b, "bone_knight").hp, 64, "16 for each of 4 members")
	check(member(b, "bone_knight").down, false, "enemies get back up after")


func test_finisher_uses_up_everyones_turn() -> void:
	var b := BattleState.new()
	b.finisher()
	check(b.ready_members().size(), 0, "nobody left to act")
	b.start_enemy_phase()
	b.start_party_phase()
	check(b.ready_members().size(), 4, "everyone is back next round")


func test_downed_enemies_stand_for_their_turn() -> void:
	var b := BattleState.new()
	act(b, "kael", "strike", "ash_hound")
	b.start_enemy_phase()
	check(member(b, "ash_hound").down, false, "stands up")


# --- enemy turns ---

func test_reactions_change_damage() -> void:
	var b := BattleState.new()
	var foe := member(b, "ash_hound")
	var attack := {"name": "x", "power": 20, "target": "one"}
	var kael := member(b, "kael")
	b.enemy_hit(foe, attack, kael, "none")
	check(kael.hp, 100, "full damage")
	b.enemy_hit(foe, attack, kael, "block")
	check(kael.hp, 92, "blocked")
	kael.sp = 10
	b.enemy_hit(foe, attack, kael, "dodge")
	check(kael.hp, 92, "dodged")
	check(kael.sp, 15, "dodge gives sp")


func test_cover_moves_a_smaller_hit_to_the_healthiest_friend() -> void:
	var b := BattleState.new()
	var attack := {"name": "x", "power": 20, "target": "one"}
	var mira := member(b, "mira")
	check(b.coverer_for(mira).id, "kael", "healthiest friend")
	var result := b.enemy_hit(member(b, "ash_hound"), attack, mira, "cover")
	check(mira.hp, 78, "mira is safe")
	check(member(b, "kael").hp, 108, "kael takes 60%")
	check(result["hit"]["target"].id, "kael", "result names who was hit")


func test_guard_halves_damage_until_next_party_phase() -> void:
	var b := BattleState.new()
	var kael := member(b, "kael")
	var attack := {"name": "x", "power": 20, "target": "one"}
	act(b, "kael", "guard")
	b.start_enemy_phase()
	b.enemy_hit(member(b, "ash_hound"), attack, kael, "none")
	check(kael.hp, 110, "halved")
	b.start_party_phase()
	check(kael.guarding, false, "guard ends")


# --- death and the end ---

func test_companion_takes_the_lead_when_the_lead_dies() -> void:
	var b := BattleState.new()
	var kael := member(b, "kael")
	kael.hp = 5
	var result := b.enemy_hit(member(b, "ash_hound"), {"name": "x", "power": 20, "target": "one"}, kael, "none")
	check(result["hit"]["died"], true, "kael dies")
	check(result["new_lead"].id, "mira", "next living member leads")
	check(b.lead.id, "mira", "lead moved")
	check("kael" in ids(b.ready_members()), false, "the dead don't act")
	check(b.outcome(), "", "the fight goes on")
	act(b, "rook", "shot", "gloom_wisp")
	check("kael" in ids(b.pass_targets()), false, "the dead can't be passed to")


func test_companion_death_keeps_the_lead() -> void:
	var b := BattleState.new()
	member(b, "sera").hp = 1
	var result := b.enemy_hit(member(b, "ash_hound"), {"name": "x", "power": 20, "target": "one"}, member(b, "sera"), "none")
	check(result["new_lead"], null, "no change")
	check(b.lead.id, "kael", "kael still leads")


func test_victory_and_defeat() -> void:
	var b := BattleState.new()
	for e in b.enemies:
		e.hp = 1
	var result := act(b, "kael", "cleave")
	check(b.outcome(), "victory", "all enemies dead")
	check(result["can_pass"], false, "no pass after the last enemy falls")
	b = BattleState.new()
	for p in b.party:
		p.hp = 0
	check(b.outcome(), "defeat", "all party dead")


# --- reaction timing ---

func test_reaction_windows() -> void:
	check(ReactionJudge.judge("dodge", 0.90, 1.0), true, "dodge just before")
	check(ReactionJudge.judge("dodge", 0.75, 1.0), false, "dodge too early")
	check(ReactionJudge.judge("block", 0.75, 1.0), true, "block is easier")
	check(ReactionJudge.judge("cover", 0.75, 1.0), true, "cover is easier")
	check(ReactionJudge.judge("dodge", 1.04, 1.0), true, "slightly late is forgiven")
	check(ReactionJudge.judge("block", 1.2, 1.0), false, "too late")


func test_action_outside_a_chain_starts_a_new_one() -> void:
	var b := BattleState.new()
	act(b, "kael", "strike", "ash_hound")
	b.pass_to(member(b, "rook"))
	act(b, "rook", "shot", "gloom_wisp")
	var result := act(b, "sera", "gleam", "bone_knight")
	check(result["hits"][0]["amount"], 21, "no leftover chain bonus")


# --- swappable art ---

func make_texture(width: int, height: int, body: Rect2i) -> Texture2D:
	var image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	image.fill_rect(body, Color.RED)
	return ImageTexture.create_from_image(image)


func test_wide_pictures_are_read_as_square_animation_frames() -> void:
	check(SpriteArt.frame_count(make_texture(200, 200, Rect2i(0, 0, 9, 9))), 1, "single")
	check(SpriteArt.frame_count(make_texture(800, 200, Rect2i(0, 0, 9, 9))), 4, "strip of 4")
	check(SpriteArt.frame_count(make_texture(100, 200, Rect2i(0, 0, 9, 9))), 1, "tall picture")


func test_feet_are_found_from_the_drawing_itself() -> void:
	check(SpriteArt.feet(make_texture(400, 200, Rect2i(80, 50, 40, 121))), Vector2(100, 171), "bottom centre of the drawn part")
	check(SpriteArt.feet(make_texture(200, 200, Rect2i(0, 0, 0, 0))), Vector2(100, 200), "empty picture")


func test_a_long_weapon_does_not_shift_the_feet() -> void:
	var image := Image.create_empty(200, 200, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(80, 50, 40, 140), Color.RED)
	image.fill_rect(Rect2i(120, 80, 80, 6), Color.RED)
	check(SpriteArt.feet(ImageTexture.create_from_image(image)), Vector2(100, 190), "centred on the feet, not the sword")


func test_missing_pose_falls_back_to_idle() -> void:
	var folder := "res://art/characters/kael"
	check(SpriteArt.load_pose(folder, "no_such_pose"), load(folder + "/idle.png"), "idle used")
	check(SpriteArt.load_pose(folder, "attack"), load(folder + "/attack.png"), "real pose used")


func test_every_fighter_in_the_data_has_art() -> void:
	for entry in FightData.PARTY:
		for pose in ["idle", "attack", "hurt", "portrait"]:
			check(ResourceLoader.exists("res://art/characters/%s/%s.png" % [entry["id"], pose]), true, entry["id"] + " " + pose)
	for entry in FightData.ENEMIES:
		check(ResourceLoader.exists("res://art/enemies/%s/idle.png" % entry["id"]), true, entry["id"])
