class_name Ability
extends Resource
## Immutable attack definition. Each rack keeps its own cooldowns.
enum Pattern { ROLL, SHOCKWAVE }
@export var title: String = "Giant Bowling Ball"
@export var pattern: Pattern = Pattern.ROLL
@export var color: Color = Color("5affed")
@export_range(.25,120.,.05) var cooldown := 9.
@export_range(0.,120.,.05) var initial_delay := 3.
@export_range(0.,10000.,1.) var damage := 120.
@export_range(.1,10.,.05) var radius := 1.6
@export_range(0.,1000.,.1) var knockback := 45.
@export_group("Rolling sphere")
@export_range(.1,5000.,.1) var mass_kg := 180.
@export_range(1.,50.,.1) var speed := 14.
@export_range(.1,30.,.1) var lifetime := 5.
@export_range(1,5) var count := 1
@export_range(0.,360.,1.) var spread_degrees := 0.

func valid() -> bool:
	return cooldown>0 and initial_delay>=0 and radius>0 and damage>=0 and knockback>=0 and (pattern==Pattern.SHOCKWAVE or (mass_kg>0 and speed>0 and lifetime>0 and count>=1 and count<=5))

func angle(i:int)->float:
	if count==1:return 0.
	if spread_degrees>=360.:return TAU*i/count
	return deg_to_rad(spread_degrees)*(float(i)/(count-1)-.5)

