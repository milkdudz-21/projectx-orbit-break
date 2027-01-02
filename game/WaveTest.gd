extends "res://core/Range.gd"
const Plan=preload("res://waves/Director.gd")
var counts=PackedInt32Array()
var bosses_seen=[]
var actual=[]
func _ready():
	super()
	if not get_tree().root.has_node("RestartCheck"):
		run_checks.call_deferred()

func regular(m,t):
	assert(m>=0 and m<20 and t in [0,1,2])
	counts[m]+=1

func keypress(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func run_checks():
	counts.resize(20)
	var plan=Plan.new()
	plan.regular.connect(regular)
	plan.boss.connect(func(m):bosses_seen.append(m))
	for i in 20:
		assert(Plan.rate(i)==60+24*i)
		var tally=[0,0,0]
		for roll in 100:tally[Plan.tier_for(i,roll)]+=1
		assert(tally==[100-4*i,3*i,i])
		assert(Plan.health(100,i)==ceili(100*pow(1.12,i)))
	for i in 72000:plan.advance(1./60.)
	plan.advance(90.)
	assert(plan.elapsed==1200. and plan.scheduled==5760 and Plan.rate(20)==0)
	for i in 20:assert(counts[i]==Plan.rate(i))
	assert(bosses_seen==[5,10,15,20])
	print("Timeline: ",plan.scheduled," slots, encounters ",bosses_seen)
	keypress(KEY_ENTER)
	await get_tree().process_frame
	await get_tree().physics_frame
	assert(swarm.active and Events.swarm==swarm.foes)
	keypress(KEY_P)
	await get_tree().process_frame
	assert(get_tree().paused)
	var frozen=swarm.director.elapsed
	await get_tree().process_frame
	assert(swarm.director.elapsed==frozen)
	keypress(KEY_P)
	await get_tree().process_frame
	assert(not get_tree().paused)
	$InputRouter.set_physics_process(false)
	swarm.boss_arrived.connect(func(m):actual.append(m))
	swarm.director.advance(1201.)
	assert(swarm.director.scheduled==5760 and swarm.skipped==5248)
	assert(actual==[5,10,15,20] and swarm.foes.count==516)
	var bolts=gun.bolts
	for i in 512:
		var shot=bolts.take()
		shot.launch(Transform3D(Basis(),Vector3(0,6,i*.001)),Vector3.UP*6.,gun.weapon)
	assert(not bolts.take())
	var stamp=Time.get_ticks_usec()
	for i in 30:await get_tree().physics_frame
	var cost=(Time.get_ticks_usec()-stamp)/30000.
	assert(swarm.foes.count==516 and bolts.count==512)
	print("Active enemies / bolts: ",swarm.foes.count," / ",bolts.count,". Mean headless tick (ms) ",cost)
	for i in 36:await get_tree().physics_frame
	assert(bolts.count==0)
	var reused=bolts.take()
	reused.launch(Transform3D.IDENTITY,Vector3.ZERO,gun.weapon)
	assert(reused.traveled==0 and reused.visible)
	bolts.give(reused)
	assert(not bolts.give(reused))
	var old=swarm.foes.slots[7]
	old.strike(10000,Vector3.RIGHT)
	swarm.retire_dead()
	assert(swarm.foes.count==515 and swarm.kills==1)
	swarm.spawn(19,2)
	assert(old.hp==Plan.health(9,19) and old.push==Vector3.ZERO)
	for i in swarm.foes.count:
		var u=swarm.foes.slots[i]
		if u.tier==4:u.strike(10000,Vector3.ZERO)
	await get_tree().physics_frame
	await get_tree().process_frame
	assert(end_state=="Cay secured" and get_tree().paused)
	var driver=preload("res://waves/RestartCheck.gd").new()
	driver.name="RestartCheck"
	driver.process_mode=Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(driver)
	driver.check.call_deferred()
