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
	"dodge_sp": 5,
	"late_grace": 0.05,         # seconds after the hit that a dodge still counts; makes
	                            # up for the delay of screens and keyboards
	# A friend may step in after a missed dodge.
	"protect_bond": 50,         # how close they must be, 0 to 100
	"protect_chance_low": 0.25, # the odds at exactly that bond
	"protect_chance_high": 0.6, # the odds at bond 100
	"protect_multiplier": 0.6,  # damage the friend takes
}

## How close each pair is, 0 to 100. Fixed for now; the hub and the story will
## change these later. Put the two names in alphabetical order.
const BONDS := {
	"kael+mira": 70,
	"kael+rook": 45,
	"kael+sera": 60,
	"mira+rook": 65,
	"mira+sera": 40,
	"rook+sera": 80,
}

const GUARD := {"id": "guard", "name": "Guard", "element": "", "power": 0, "cost": 0,
	"target": "self"}  # halves damage until the next turn and restores SP

## The first member is the lead: the character the player picked.
const PARTY := [
	{
		"id": "kael", "name": "Kael", "hp": 120, "sp": 30, "color": Color("c8505a"),
		"skills": [
			{"id": "strike", "name": "Strike", "element": "blade", "power": 18, "cost": 0,
				"target": "enemy"},
			{"id": "cleave", "name": "Cleave", "element": "blade", "power": 15, "cost": 9,
				"target": "all_enemies"},
		],
		"barks": ["Eyes up. They're circling.", "Behind me if it gets bad.", "I've stood in worse places. Not many."],
		"pass_lines": ["Go, now!", "It's open!"],
		"protect_line": "Not while I stand.",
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
				"target": "enemy", "ranged": true},
			{"id": "frost_lance", "name": "Frost Lance", "element": "frost", "power": 26, "cost": 8,
				"target": "enemy", "ranged": true},
			{"id": "firestorm", "name": "Firestorm", "element": "fire", "power": 19, "cost": 15,
				"target": "all_enemies", "ranged": true},
		],
		"barks": ["Fascinating. Horrible, but fascinating.", "Everything has a weak point. Everything.", "Could someone stand slightly in front of me?"],
		"pass_lines": ["As predicted. Yours!", "There's your opening!"],
		"protect_line": "Don't you dare.",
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
				"target": "enemy", "ranged": true},
			{"id": "heartseeker", "name": "Heartseeker", "element": "pierce", "power": 29, "cost": 9,
				"target": "enemy", "ranged": true},
			{"id": "night_cut", "name": "Night Cut", "element": "shadow", "power": 24, "cost": 7,
				"target": "enemy"},
		],
		"barks": ["Whoever drops the most buys nothing tonight.", "I've counted the exits. There's one.", "They look slow. I hope they're slow."],
		"pass_lines": ["Tag, you're in!", "Don't waste it!"],
		"protect_line": "You owe me.",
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
				"target": "enemy", "ranged": true},
			{"id": "judgement", "name": "Judgement", "element": "light", "power": 26, "cost": 9,
				"target": "enemy", "ranged": true},
			{"id": "mend", "name": "Mend", "element": "", "power": 0, "cost": 8, "heal": 45,
				"target": "ally", "ranged": true},
		],
		"barks": ["Breathe. We're still here.", "Tell me if you're hurt. Rook, I mean you.", "The light holds. So do we."],
		"pass_lines": ["I trust you. Go!", "Finish what I started!"],
		"protect_line": "Stay behind me.",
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
##   dodge   how many seconds before the hit a dodge may be pressed (smaller is harder)
##   hits    how many times it lands, each with its own chance to dodge
##   target  "one" or "all"
const ENEMIES := [
	{
		"id": "ash_hound", "name": "Ash Hound", "hp": 210, "color": Color("b5532f"),
		"weak": ["frost", "blade"], "resist": ["fire"],
		"attacks": [
			{"name": "Pounce", "power": 34, "windup": 0.85, "dodge": 0.09, "hits": 1, "target": "one"},
			{"name": "Twin Bite", "power": 20, "windup": 0.7, "dodge": 0.06, "hits": 2, "target": "one"},
		],
	},
	{
		"id": "bone_knight", "name": "Bone Knight", "hp": 290, "color": Color("9aa3ad"),
		"weak": ["light", "fire"], "resist": ["blade", "pierce"],
		"attacks": [
			{"name": "Heavy Swing", "power": 46, "windup": 1.35, "dodge": 0.05, "hits": 1, "target": "one"},
			{"name": "Shield Bash", "power": 30, "windup": 0.75, "dodge": 0.08, "hits": 1, "target": "one"},
		],
	},
	{
		"id": "gloom_wisp", "name": "Gloom Wisp", "hp": 180, "color": Color("7d5bd6"), "hover": 14,
		"weak": ["pierce", "light"], "resist": ["shadow", "frost"],
		"attacks": [
			{"name": "Soul Dart", "power": 29, "windup": 0.95, "dodge": 0.07, "hits": 1, "target": "one", "ranged": true},
			{"name": "Wail", "power": 19, "windup": 1.2, "dodge": 0.04, "hits": 1, "target": "all", "ranged": true},
		],
	},
]
