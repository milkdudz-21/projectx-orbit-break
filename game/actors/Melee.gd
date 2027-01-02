extends Node3D

@export var weapon: Weapon
var remaining := 0.0

func _ready():
	Events.swing.connect(sweep)

func _physics_process(dt):
	remaining = maxf(0, remaining - dt)

func sweep():
	if remaining > 0:
		return
	remaining = weapon.interval
	Events.fx.emit("slash", global_position, global_rotation.y)
	var hit := false
	var pool=Events.swarm
	var units=pool.slots if pool else get_tree().get_nodes_in_group("targets")
	for i in (pool.count if pool else units.size()):
		var target=units[i]
		if pool and target.hp<=0:continue
		var offset: Vector3 = target.global_position - global_position
		offset.y = 0
		if offset.length() > weapon.reach:
			continue
		var dir := offset.normalized() if offset.length() > 0 else -global_basis.z
		if dir.dot(-global_basis.z) >= cos(deg_to_rad(weapon.arc * 0.5)):
			target.strike(weapon.damage, dir * weapon.impulse)
			hit = true
	if hit:
		Events.fx.emit("stop", global_position, 0.065)
