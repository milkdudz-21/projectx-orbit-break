extends RigidBody3D
var life_id:=0
var airborne:=0.
## Steering uses frozen bodies until an ability transfers motion to physics.
## Keep the physical body inside the swarm's spatial index at the boundary.
var pool
var slot:int
var hp:=0
var maximum:=0
var tier:=0
var radius:=.4
var speed:=1.
var push:=Vector3.ZERO
var hurt:=0.
var phase:=0.
var charge:=0.
var cooldown:=0.
var alert
var pulse_radius:=0.
var shape_node=CollisionShape3D.new()
var next_cell:=-1
var heading:=0.
var is_boss:=false
var title:=""

func _ready():
	freeze=true
	gravity_scale=0.
	lock_rotation=true
	axis_lock_linear_y=true
	linear_damp_mode=RigidBody3D.DAMP_MODE_REPLACE
	linear_damp=4.
	collision_mask=0
	var cylinder=CylinderShape3D.new()
	cylinder.height=3.3
	shape_node.shape=cylinder
	shape_node.position.y=1.65
	add_child(shape_node)

func wake(p:Vector3,kind:int,health:int,pace:float,r:float):
	life_id+=1
	position=p
	hp=health
	maximum=health
	speed=pace
	radius=r
	tier=kind
	is_boss=kind>=3
	mass=8. if is_boss else 1.8
	shape_node.shape.radius=r
	collision_layer=2
	phase=randf()*TAU
	push=Vector3.ZERO
	hurt=0.
	heading=0.
	cooldown=2.5
	charge=0.
	visible=true

func strike(amount:float,impulse:Vector3):
	if hp<=0:return
	hp=maxi(0,hp-roundi(amount))
	hurt=.14
	push+=impulse*(.16 if is_boss else .86)
	if hp==0:collision_layer=0
	Events.fx.emit("damage",position,amount)

func ability_hit(amount:float,impulse:Vector3):
	if hp<=0:return
	strike(amount,Vector3.ZERO)
	if impulse.length_squared()<.0001:return
	freeze=false
	airborne=.36
	push=Vector3.ZERO
	apply_central_impulse(impulse)

func _integrate_forces(state:PhysicsDirectBodyState3D):
	var pose=state.transform
	if pose.origin.length_squared()>102.4144:
		pose.origin=pose.origin.limit_length(10.12)
		state.transform=pose
		state.linear_velocity=Vector3.ZERO

func tick_impact(dt):
	airborne=maxf(0.,airborne-dt)
	if airborne==0.:
		linear_velocity=Vector3.ZERO
		freeze=true
		position=position.limit_length(10.12)

func sleep_in_pool():
	freeze=true
	linear_velocity=Vector3.ZERO
	airborne=0.
	collision_layer=0
	hp=0
	visible=false
	if alert:
		alert.visible=false
		alert=null
