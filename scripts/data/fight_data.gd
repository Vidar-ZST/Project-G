class_name FightData
## Every name, number and line of dialogue for the fight lives here.
## Change a value, press F5, and the game uses it.
##
## Skill fields:
##   element  what the hit counts as (see ELEMENTS); "" for skills that do no damage
##   power    damage before weaknesses and chain bonuses
##   cost     SP needed
##   target   "enemy", "all_enemies", "ally" or "self"
##   heal     HP restored (healing skills only)
##   ranged   true: attacks from a distance instead of running in

const ELEMENTS := {
	"blade": {"name": "Blade", "color": Color("d8dee9")},
	"pierce": {"name": "Pierce", "color": Color("e6c07b")},
	"fire": {"name": "Fire", "color": Color("ff8a4c")},
	"frost": {"name": "Frost", "color": Color("7fd4ff")},
	"light": {"name": "Light", "color": Color("fff2a8")},
	"shadow": {"name": "Shadow", "color": Color("b48cff")},
}

const RULES := {
	"weak_multiplier": 1.5,
	"resist_multiplier": 0.5,
	"down_multiplier": 1.2,     # extra damage to an enemy that is knocked down
	"chain_bonus": 0.25,        # extra damage for every pass in the chain
	"finisher_power": 16,       # per living party member, to every enemy
	"guard_multiplier": 0.5,
	"guard_sp": 8,
	"round_sp": 3,              # SP everyone gets back each round
	"block_multiplier": 0.4,
	"cover_multiplier": 0.6,    # damage the friend who jumps in takes
	"dodge_sp": 5,
	# Reaction timing, in seconds before the hit lands. Bigger is easier.
	"dodge_window": 0.16,
	"block_window": 0.30,
	"cover_window": 0.30,
	"late_grace": 0.06,         # a press this late still counts
}

const GUARD := {"id": "guard", "name": "Guard", "element": "", "power": 0, "cost": 0,
	"target": "self", "text": "Halve damage until your next turn. Restores SP."}

## The first member is the lead: the character the player picked.
const PARTY := [
	{
		"id": "kael", "name": "Kael", "hp": 120, "sp": 30, "color": Color("c8505a"),
		"skills": [
			{"id": "strike", "name": "Strike", "element": "blade", "power": 18, "cost": 0,
				"target": "enemy", "text": "A solid sword blow."},
			{"id": "cleave", "name": "Cleave", "element": "blade", "power": 15, "cost": 9,
				"target": "all_enemies", "text": "One wide swing through every enemy."},
		],
		"barks": ["Eyes up. They're circling.", "Behind me if it gets bad.", "I've stood in worse places. Not many."],
		"pass_lines": ["Go, now!", "It's open!"],
		"lead_line": "Then I'll carry it from here. Stay close.",
		"grief": {
			"mira": "Mira? ...No. You were supposed to outlive all of us.",
			"rook": "You said you'd never die for anyone, Rook. Liar.",
			"sera": "Sera kept every one of us standing. Who was watching her?",
		},
	},
	{
		"id": "mira", "name": "Mira", "hp": 78, "sp": 48, "color": Color("3fae86"),
		"skills": [
			{"id": "ember", "name": "Ember", "element": "fire", "power": 15, "cost": 0,
				"target": "enemy", "ranged": true, "text": "A quick spark of fire."},
			{"id": "frost_lance", "name": "Frost Lance", "element": "frost", "power": 26, "cost": 8,
				"target": "enemy", "ranged": true, "text": "A spear of ice."},
			{"id": "firestorm", "name": "Firestorm", "element": "fire", "power": 19, "cost": 15,
				"target": "all_enemies", "ranged": true, "text": "Burns every enemy at once."},
		],
		"barks": ["Fascinating. Horrible, but fascinating.", "Everything has a weak point. Everything.", "Could someone stand slightly in front of me?"],
		"pass_lines": ["As predicted. Yours!", "There's your opening!"],
		"lead_line": "I don't know how to lead. I know how to finish this.",
		"grief": {
			"kael": "Kael, get up. You always get up.",
			"rook": "He still owed me a story. He never told me the ending.",
			"sera": "I had the words ready to thank her. I was waiting for a better time.",
		},
	},
	{
		"id": "rook", "name": "Rook", "hp": 88, "sp": 36, "color": Color("7a68c8"),
		"skills": [
			{"id": "shot", "name": "Quick Shot", "element": "pierce", "power": 17, "cost": 0,
				"target": "enemy", "ranged": true, "text": "Draw and loose."},
			{"id": "heartseeker", "name": "Heartseeker", "element": "pierce", "power": 29, "cost": 9,
				"target": "enemy", "ranged": true, "text": "An arrow that doesn't miss."},
			{"id": "night_cut", "name": "Night Cut", "element": "shadow", "power": 24, "cost": 7,
				"target": "enemy", "text": "Step through the dark and slash."},
		],
		"barks": ["Whoever drops the most buys nothing tonight.", "I've counted the exits. There's one.", "They look slow. I hope they're slow."],
		"pass_lines": ["Tag, you're in!", "Don't waste it!"],
		"lead_line": "Fine. Nobody else dies today. That's an order, I guess.",
		"grief": {
			"kael": "Idiot. You weren't meant to take that one for real.",
			"mira": "She was going to change the world. I was just going to watch.",
			"sera": "She prayed for me every night. I laughed about it.",
		},
	},
	{
		"id": "sera", "name": "Sera", "hp": 84, "sp": 44, "color": Color("e0b04a"),
		"skills": [
			{"id": "gleam", "name": "Gleam", "element": "light", "power": 14, "cost": 0,
				"target": "enemy", "ranged": true, "text": "A flash from the lantern."},
			{"id": "judgement", "name": "Judgement", "element": "light", "power": 26, "cost": 9,
				"target": "enemy", "ranged": true, "text": "A pillar of light."},
			{"id": "mend", "name": "Mend", "element": "", "power": 0, "cost": 8, "heal": 45,
				"target": "ally", "ranged": true, "text": "Restore 45 HP to one friend."},
		],
		"barks": ["Breathe. We're still here.", "Tell me if you're hurt. Rook, I mean you.", "The light holds. So do we."],
		"pass_lines": ["I trust you. Go!", "Finish what I started!"],
		"lead_line": "I'll light the way. Please, just follow.",
		"grief": {
			"kael": "I can't close it. Kael, I can't close the wound.",
			"mira": "She was so young. She never let us say it.",
			"rook": "He'd make a joke now. I'd give anything for that joke.",
		},
	},
]

## Enemy attack fields:
##   windup  seconds from the warning to the hit (vary these so the rhythm changes)
##   hits    how many times it lands, each with its own chance to react
##   target  "one" or "all"
const ENEMIES := [
	{
		"id": "ash_hound", "name": "Ash Hound", "hp": 210, "color": Color("b5532f"),
		"weak": ["frost", "blade"], "resist": ["fire"],
		"attacks": [
			{"name": "Pounce", "power": 28, "windup": 0.85, "hits": 1, "target": "one"},
			{"name": "Twin Bite", "power": 17, "windup": 0.7, "hits": 2, "target": "one"},
		],
	},
	{
		"id": "bone_knight", "name": "Bone Knight", "hp": 290, "color": Color("9aa3ad"),
		"weak": ["light", "fire"], "resist": ["blade", "pierce"],
		"attacks": [
			{"name": "Heavy Swing", "power": 38, "windup": 1.35, "hits": 1, "target": "one"},
			{"name": "Shield Bash", "power": 25, "windup": 0.75, "hits": 1, "target": "one"},
		],
	},
	{
		"id": "gloom_wisp", "name": "Gloom Wisp", "hp": 180, "color": Color("7d5bd6"), "hover": 14,
		"weak": ["pierce", "light"], "resist": ["shadow", "frost"],
		"attacks": [
			{"name": "Soul Dart", "power": 24, "windup": 0.95, "hits": 1, "target": "one", "ranged": true},
			{"name": "Wail", "power": 16, "windup": 1.2, "hits": 1, "target": "all", "ranged": true},
		],
	},
]
