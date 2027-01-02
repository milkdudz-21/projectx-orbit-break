extends "res://core/Range.gd"
var hits:=0
var casts:=0
var flashes:=0
var swings:=0
func _ready():
	super()
	Events.fx.connect(record)
	verify.call_deferred()

func record(kind,_point,_amount):
	match kind:
		"bowl_hit":hits+=1
		"cast":casts+=1
		"flash":flashes+=1
		"slash":swings+=1

func ticks(n):
	for i in n:await get_tree().physics_frame

func verify():
	var astro=abilities.racks[0]
	var ren=abilities.racks[1]
	var spec=astro.slots[0]
	assert(spec and ren.slots[0]==null)
	assert(not astro.equip(4,spec) and not ren.equip(-1,spec))
	var pool=abilities.balls
	await ticks(170)
	assert(pool.count==0)
	await ticks(15)
	assert(pool.count==1 and casts==1)
	var first=pool.slots[0]
	print("Launch ",first.linear_velocity," spin ",first.angular_velocity," hits ",hits)
	assert(is_equal_approx(first.mass,180.) and absf(first.linear_velocity.length()-14.)<.2)
	assert(absf(first.angular_velocity.length()-8.75)<.2 and hits>0)
	await ticks(307)
	assert(pool.count==0)
	await ticks(242)
	assert(casts==2 and pool.count==1 and first.launches==2)
	start_run()
	assert(pool.count==0)
	$InputRouter.set_physics_process(false)
	astro.set_physics_process(false)
	swarm.director.minute=20
	swarm.director.elapsed=1200.
	for i in 2:
		swarm.spawn(0,0)
		var unit=swarm.foes.slots[i]
		unit.position=Vector3(0,0,-4.-i*2.4)
		unit.hp=400
		unit.speed=0.
	await ticks(3)
	var one=swarm.foes.slots[0]
	var two=swarm.foes.slots[1]
	hits=0
	abilities.activate(spec,Vector3.ZERO,Vector3.FORWARD)
	await ticks(14)
	print("Line hits ",hits," HP ",one.hp," / ",two.hp," velocity ",one.linear_velocity," position ",one.position)
	assert(hits==2 and one.hp==280 and two.hp==280)
	assert(one.linear_velocity.z< -1. and one.position.z< -4.2)
	await ticks(85)
	assert(hits==2 and one.freeze and two.freeze)
	assert(first.global_position.length()<11. and first.global_position.y>=1.5)
	pool.clear_active()
	var old_id=one.life_id
	one.position=Vector3(0,0,-3)
	one.hp=4
	abilities.activate(spec,Vector3.ZERO,Vector3.FORWARD)
	await ticks(8)
	assert(one.hp==0 and one.airborne>0 and one.position.z< -3.)
	await ticks(24)
	assert(swarm.kills==1)
	swarm.spawn(0,0)
	assert(one.life_id!=old_id and one.hp==4 and one.freeze)
	pool.clear_active()
	var nova=spec.duplicate()
	nova.pattern=Ability.Pattern.SHOCKWAVE
	nova.radius=7.
	nova.damage=2.
	nova.knockback=1.
	nova.initial_delay=.05
	one.position=Vector3(2.,0.,0.)
	var rolling=spec.duplicate()
	rolling.initial_delay=.05
	rolling.count=2
	rolling.spread_degrees=40.
	for i in 4:
		assert(astro.equip(i,rolling) and ren.equip(i,nova))
	astro.set_physics_process(true)
	casts=0
	Events.fire.emit()
	Events.swing.emit()
	await ticks(8)
	print("Casts ",casts," spheres ",pool.count," primary attacks ",flashes," / ",swings)
	assert(casts==8 and pool.count==8 and flashes and swings)
	assert(one.hp==0)
	assert(astro.equip(2,null) and not astro.slots[2] and ren.slots[2])
	ren.set_physics_process(false)
	astro.set_physics_process(false)
	pool.clear_active()
	gun.bolts.clear_active()
	swarm.foes.clear_active()
	var big=spec.duplicate()
	big.pattern=Ability.Pattern.SHOCKWAVE
	big.radius=10.
	for i in 512:
		swarm.spawn(0,i%3)
		swarm.foes.slots[i].position=Vector3.FORWARD.rotated(Vector3.UP,TAU*i/512.)*(2.+i%7)
	await ticks(3)
	abilities.activate(big,Vector3.ZERO,Vector3.FORWARD)
	await ticks(4)
	var falling=0
	for i in swarm.foes.count:
		if swarm.foes.slots[i].airborne>0.:falling+=1
	print("falling ",falling," swarm count ",swarm.foes.count," hits ", hits)
	assert(falling==512)
	await ticks(30)
	print("Impulse stress: ",falling," bodies, remaining ",swarm.foes.count)
	assert(swarm.foes.count==0)
	for i in 16:assert(abilities.activate(spec,Vector3.ZERO,Vector3.FORWARD))
	assert(not abilities.activate(rolling,Vector3.ZERO,Vector3.FORWARD))
	assert(pool.count==16)
	abilities.reset()
	assert(pool.count==0)
	print("ABILITY PASS")
	get_tree().quit()
