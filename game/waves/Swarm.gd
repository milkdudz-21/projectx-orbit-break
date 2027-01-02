extends Node3D
signal ended(won:bool)
signal boss_arrived(minute:int)
const BASE_HP=[4,6,9]
const SPEED=[1.54,2.32,1.19]
const RADIUS=[.39,.34,.52]
const NAMES=["Thorn Regent","Violet Marshal","Ember Prince","Crown of the Cay"]
const GRID=24
const CAPACITY=512
const Director=preload("res://waves/Director.gd")
const Enemy=preload("res://scenes/Enemy.tscn")
const Pool=preload("res://waves/Pool.gd")
const Flock=preload("res://waves/Flock.gd")
var director=Director.new()
var foes=Pool.new()
var crowd=Flock.new()
var royalty=Flock.new()
var warnings=[]
var cells=PackedInt32Array()
var actor
var hp:=120
var immune:=0.
var kills:=0
var bosses:=0
var active:=false
var skipped:=0
var lead
var notice:=""
var notice_time:=0.
var cleared_final:=false

func setup(player,crew):
	actor=player
	cells.resize(GRID*GRID)
	add_child(foes)
	foes.warm(CAPACITY+4,Enemy.instantiate)
	add_child(crowd)
	add_child(royalty)
	crowd.setup(crew,CAPACITY,false)
	royalty.setup(crew,4,true)
	for i in 4:
		var circle=crew.ring(self,"ff2256",.065,1.,.025,2.)
		circle.visible=false
		warnings.append(circle)
	director.regular.connect(spawn)
	director.boss.connect(encounter)
	director.minute_changed.connect(minute_alert)

func start():
	active=true
	Events.swarm=foes
	actor.collision_mask &= ~2
	actor.position=Vector3.ZERO
	notice="Survive until the Crown falls"
	notice_time=3.

func edge():
	var a=randf()*TAU
	var p=Vector3(cos(a),0,sin(a))*9.85
	if p.distance_squared_to(actor.position)<36.:p=-p
	return p

func spawn(m:int,tier:int):
	if foes.count-bosses>=CAPACITY:
		skipped+=1
		return
	var unit=foes.take()
	unit.wake(edge(),tier,Director.health(BASE_HP[tier],m),SPEED[tier],RADIUS[tier])

func minute_alert(m):
	notice="Minute %02d   /   %d enemies per minute"%[m,Director.rate(m)]
	notice_time=2.

func encounter(m:int):
	var index=int(m/5.)-1
	var unit=foes.take()
	var final=m==20
	unit.wake(edge(),4 if final else 3,Director.health(245 if final else 136,m),1.62 if final else 1.34,1.18 if final else .93)
	unit.title=NAMES[index]
	unit.pulse_radius=4.6 if final else 3.45
	unit.alert=warnings[index]
	bosses+=1
	lead=unit
	notice="Final encounter" if final else "Mid-boss approaching"
	notice_time=3.
	boss_arrived.emit(m)
	Events.fx.emit("boss",unit.position,m)

func harm(damage:int):
	if immune>0. or hp<=0:return
	hp=maxi(0,hp-damage)
	immune=1.05
	Events.fx.emit("hurt",actor.position,damage)

func pulse(unit,dt):
	if unit.charge>0.:
		unit.charge=maxf(0.,unit.charge-dt)
		var r:float=unit.pulse_radius
		unit.alert.position=unit.position+Vector3.UP*.07
		unit.alert.scale=Vector3(r,1.,r)
		unit.alert.visible=true
		if unit.charge==0.:
			unit.alert.visible=false
			if actor.position.distance_squared_to(unit.position)<r*r:harm(22)
			Events.fx.emit("nova",unit.position,r)
			unit.cooldown=3. if unit.tier==4 else 4.5
	else:
		unit.cooldown-=dt
		if unit.cooldown<=0. and unit.position.distance_to(actor.position)<unit.pulse_radius+.8:
			unit.charge=1.22

func retire_dead():
	for i in range(foes.count-1,-1,-1):
		var unit=foes.slots[i]
		if unit.hp>0 or unit.airborne>0.:continue
		kills+=1
		if kills%10==0:hp=mini(120,hp+6)
		if unit.is_boss:
			bosses-=1
			hp=mini(120,hp+30)
			if unit.tier==4:cleared_final=true
			if lead==unit:lead=null
		foes.give(unit)

func finish(win:bool):
	active=false
	ended.emit(win)

func _physics_process(dt):
	if not active:return
	retire_dead()
	if cleared_final:
		royalty.multimesh.visible_instance_count=0
		notice_time=0.
		finish(true)
		return
	director.advance(dt)
	immune=maxf(0.,immune-dt)
	notice_time=maxf(0.,notice_time-dt)
	# Linked buckets avoid pairwise all-to-all separation and per-cell arrays.
	cells.fill(-1)
	for i in foes.count:
		var u=foes.slots[i]
		var id=int(u.position.x+12.)+GRID*int(u.position.z+12.)
		u.next_cell=cells[id]
		cells[id]=i
	var ordinary=0
	var royal=0
	for i in foes.count:
		var u=foes.slots[i]
		var p:Vector3=u.position
		var toward:Vector3=actor.position-p
		toward.y=0.
		var dist=toward.length()
		var dir=toward/maxf(.001,dist)
		if u.airborne>0.:
			u.tick_impact(dt)
			u.hurt=u.airborne*.65
			if u.is_boss:
				royalty.draw_unit(royal,u)
				royal+=1
			else:
				crowd.draw_unit(ordinary,u)
				ordinary+=1
			continue
		u.heading=atan2(-dir.x,-dir.z)
		u.phase+=dt*5.
		u.hurt=maxf(0.,u.hurt-dt)
		if u.is_boss:
			if not lead or u.tier>lead.tier:lead=u
			pulse(u,dt)
		if dist<.72+u.radius:harm(13 if u.is_boss else 4+u.tier)
		var velocity:Vector3=dir*u.speed if dist>.53+u.radius else -dir*1.25
		if u.charge>0.:velocity=Vector3.ZERO
		var cell=int(p.x+12.)+GRID*int(p.z+12.)
		var separation=Vector3.ZERO
		var examined=0
		for dz in range(-1,2):
			for dx in range(-1,2):
				var j=cells[cell+dz*GRID+dx]
				while j>=0 and examined<18:
					var other=foes.slots[j]
					j=other.next_cell
					if u==other:continue
					examined+=1
					var offset:Vector3=p-other.position
					var radius:float=(u.radius+other.radius)*.95
					var d2=offset.length_squared()
					if d2<radius*radius:
						separation+=offset*(radius/maxf(.001,sqrt(d2))-1.)
		if u.charge<=0.:velocity+=(separation*5.).limit_length(u.speed*.93)
		u.position=(p+(velocity+u.push)*dt).limit_length(10.12)
		u.push*=exp(-5.*dt)
		if u.is_boss:
			royalty.draw_unit(royal,u)
			royal+=1
		else:
			crowd.draw_unit(ordinary,u)
			ordinary+=1
	crowd.multimesh.visible_instance_count=ordinary
	royalty.multimesh.visible_instance_count=royal
	if hp<=0:finish(false)

func _exit_tree():
	if Events.swarm==foes:Events.swarm=null
