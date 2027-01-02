extends MeshInstance3D
var pool
var slot:int
var weapon:Weapon
var traveled:=0.
var origin:Vector3
var ray=PhysicsRayQueryParameters3D.new()

func launch(pose:Transform3D,start:Vector3,data:Weapon):
	global_transform=pose
	origin=start
	weapon=data
	traveled=0.
	ray.collision_mask=2
	ray.hit_from_inside=true
	visible=true
	set_physics_process(true)

func sleep_in_pool():
	set_physics_process(false)
	visible=false
	weapon=null

func _physics_process(dt):
	var step=minf(weapon.speed*dt,weapon.reach-traveled)
	var endpoint=global_position-global_basis.z*step
	ray.from=origin if traveled==0. else global_position
	ray.to=endpoint
	var hit=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit:
		hit.collider.strike(weapon.damage,-global_basis.z*weapon.impulse)
		Events.fx.emit("impact",hit.position,weapon.damage)
		pool.give(self)
		return
	global_position=endpoint
	traveled+=step
	if traveled>=weapon.reach:pool.give(self)

