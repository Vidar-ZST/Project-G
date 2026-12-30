class_name ReactionJudge
extends RefCounted
## Decides whether a dodge, block or cover press was on time.


## Times are in seconds from the start of the enemy's windup.
static func judge(kind: String, press_time: float, impact_time: float) -> bool:
	var early: float = FightData.RULES[kind + "_window"]
	return press_time >= impact_time - early \
		and press_time <= impact_time + FightData.RULES["late_grace"]
