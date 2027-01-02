extends Node3D
const Rack=preload("res://abilities/Rack.gd")
const Sphere=preload("res://scenes/Ball.tscn")
var balls=preload("res://waves/Pool.gd").new()
var racks=[]
var radial=PhysicsShapeQueryParameters3D.new()

func setup(astro,ren):
	add_child(balls)
	balls.warm(16,Sphere.instantiate)
	radial.shape=SphereShape3D.new()
	radial.collision_mask=2
	for actor in [astro,ren]:
		var rack=Rack.new()
		var mech=actor==astro
		var data=preload("res://abilities/Astro.tres") if mech else preload("res://abilities/Ren.tres")
		rack.setup(actor,self,data,"Astro" if mech else "Ren")
		racks.append(rack)
		add_child(rack)

func reset():
	balls.clear_active()
	for rack in racks:rack.reset()

func activate(data:Ability,origin:Vector3,forward:Vector3)->bool:
	origin.y=0.
	if data.pattern==Ability.Pattern.SHOCKWAVE:
		radial.shape.radius=data.radius
		radial.transform=Transform3D(Basis(),origin+Vector3.UP*.55)
		for result in get_world_3d().direct_space_state.intersect_shape(radial,516):
			var target=result.collider
			var outward:Vector3=target.global_position-origin
			outward.y=0
			target.ability_hit(data.damage,(outward.normalized() if outward.length_squared()>.0001 else forward)*data.knockback)
		Events.fx.emit("nova",origin,data.radius)
	else:
		if balls.slots.size()-balls.count<data.count:return false
		for i in data.count:
			var ball=balls.take()
			ball.launch(data,origin,forward.rotated(Vector3.UP,data.angle(i)))
	Events.fx.emit("cast",origin,data.radius)
	return true
