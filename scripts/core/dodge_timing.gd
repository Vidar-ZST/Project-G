class_name DodgeTiming
extends RefCounted
## Decides whether a dodge press was on time.


## Times are in seconds from the start of the enemy's windup.
## window is the attack's own "dodge" value: how early the press may come.
static func on_time(press_time: float, impact_time: float, window: float) -> bool:
	return press_time >= impact_time - window \
		and press_time <= impact_time + FightData.RULES["late_grace"]
