extends RigidBody3D
## Collide with the arena but sweep through the entire crowd. The capsule
## joins consecutive sphere positions and covers the launch gap.
var pool
var slot:int
var data:Ability
var previous:Vector3
var life:=0.
var struck:Dictionary={}
var sweep=PhysicsShapeQueryParameters3D.new()
var capsule=CapsuleShape3D.new()
var dust:=0.
var launches:=0

func _ready():
	$Shape.shape=SphereShape3D.new()
	sweep.shape=capsule
	sweep.collision_mask=2

func launch(spec:Ability,origin:Vector3,forward:Vector3):
	data=spec
	life=data.lifetime
	dust=0.
	launches+=1
	struck.clear()
	var r=data.radius
	$Shape.shape.radius=r
	$Shell.scale=Vector3.ONE*r
	$Shell.material_override.set_shader_parameter("stripe",data.color)
	mass=data.mass_kg
	var center=(origin+forward*(r+.42)).limit_length(maxf(.1,10.74-r))
	center.y=r+.006
	previous=origin+Vector3.UP*r
	global_transform=Transform3D(Basis(),center)
	collision_mask=1
	freeze=false
	linear_velocity=Vector3.ZERO
	angular_velocity=Vector3.UP.cross(forward)*(data.speed/r)
	apply_central_impulse(forward*mass*data.speed)
	visible=true
	set_physics_process(true)

func _integrate_forces(state:PhysicsDirectBodyState3D):
	if not data:return
	# Match spin to rolling velocity after rebounding from the island rim.
	state.angular_velocity=Vector3.UP.cross(state.linear_velocity)/data.radius

func _physics_process(dt):
	var here=global_position
	var step=here-previous
	var axis=step.normalized() if step.length_squared()>.0000001 else Vector3.UP
	var orientation=Basis(Quaternion(Vector3.UP,axis))
	capsule.radius=data.radius
	capsule.height=2.*data.radius+step.length()
	sweep.transform=Transform3D(orientation,(here+previous)*.5)
	var direction=linear_velocity
	direction.y=0.
	if direction.length_squared()<.001:direction=step
	direction=direction.normalized()
	for hit in get_world_3d().direct_space_state.intersect_shape(sweep,516):
		var target=hit.collider
		var id=target.get_instance_id()
		# Pool slots may represent a new enemy before this cast expires.
		if struck.get(id,-1)==target.life_id:continue
		struck[id]=target.life_id
		target.ability_hit(data.damage,direction*data.knockback)
		Events.fx.emit("bowl_hit",target.global_position+Vector3.UP,data.damage)
	previous=here
	dust-=dt
	if dust<=0.:
		Events.fx.emit("roll",here-Vector3.UP*(data.radius-.1),data.radius)
		dust=.06
	life-=dt
	if life<=.000001 or here.y < -4.:
		Events.fx.emit("expire",here,data.radius)
		pool.give(self)

func sleep_in_pool():
	set_physics_process(false)
	visible=false
	collision_mask=0
	linear_velocity=Vector3.ZERO
	angular_velocity=Vector3.ZERO
	freeze=true
	data=null
	struck.clear()
