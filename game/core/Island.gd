extends "res://core/Form.gd"
var rng=RandomNumberGenerator.new()

func randf2(a,b):return rng.randf_range(a,b)

# Independent of the instanced render meshes. Keep aiming rays on layer 1.
const SCENERY_LAYER=8
var obstacles=StaticBody3D.new()

func obstacle(center:Vector3,radius:float,height:float):
	var shape=CylinderShape3D.new()
	shape.radius=radius
	shape.height=height
	var node=CollisionShape3D.new()
	node.shape=shape
	center.y=height*.5
	mount(obstacles,node,center)

func _ready():
	var small=SphereMesh.new()
	small.radial_segments=9
	small.rings=5
	library.egg=small
	obstacles.collision_layer=SCENERY_LAYER
	obstacles.collision_mask=0
	add_child(obstacles)
	rng.seed=806
	var ground=mount(self,StaticBody3D.new())
	collider(ground,Vector3(100,1,100),-.5)
	var plane=MeshInstance3D.new()
	plane.mesh=PlaneMesh.new()
	plane.mesh.size=Vector2(100,100)
	plane.material_override=ShaderMaterial.new()
	plane.material_override.shader=preload("res://shaders/Cay.gdshader")
	add_child(plane)
	for i in 48:
		var a=TAU*i/48
		var wall=collider(ground,Vector3(1.65,5,.32),2.)
		wall.position+=Vector3.BACK.rotated(Vector3.UP,a)*11.
		wall.rotation.y=a
	for i in 165:
		var angle=randf2(-PI,PI)
		var r=randf2(7.,12.)
		var p=Vector3.BACK.rotated(Vector3.UP,angle)*r
		if p.z>0 and abs(p.x)<5.5 and r<9.: continue
		garden(p,randf2(.42,.93))
	for p in [Vector3(-6,0,-2),Vector3(5.9,0,-4.2),Vector3(-5.9,0,3.9),Vector3(5.4,0,3.5),Vector3(-2.3,0,-6.1),Vector3(2.5,0,-6.7)]:
		garden(p,1.08)
		spore(p,.87)
	for i in 29:
		var a=i*TAU/29.
		var root=pivot(self,cos(a)*34.,0,sin(a)*34.)
		var h=randf2(1.,5.6)
		tube(root,"507cb2",0,h*.5,0,randf2(4.,9.),h,6.,.57,0.,7)
		for j in 4:
			ball(root,"bcfbff",j*1.6,randf2(4.,5.)+h,0,5.,randf2(1.,3.5),4.)
	for i in 13:
		var a=i*TAU/13.
		var root=pivot(self,cos(a)*11.5,0,sin(a)*11.5)
		root.rotation.y=-a
		if i%3==1:
			spore(root.position,1.6)
		else:
			for j in 3:
				var h=randf2(1.2,3.8)
				var x=randf2(-.4,.9)
				var z=(j-1)*1.14
				obstacle(root.to_global(Vector3(x,0,z)),.93,h+.18)
				tube(root,"53446b",x,h*.5,z,1.95,h,1.84,.77,0,6)
				tube(root,"76668a",x,h-.16,z,1.6,.41,1.54,.93,0,6)
				tube(root,"64bd60",x,h+.09,z,1.53,.18,1.53,.88,0,6)
	for i in 178:
		var a=randf2(-PI,PI)
		var r=randf2(1.5,10.6)
		var x=cos(a)*r
		var z=sin(a)*r
		for j in rng.randi_range(2,5):
			var s=randf2(.04,.18)
			if i%3==0:
				var sprig=tube(self,["acd739","68aa36","e8ef55"][j%3],x+randf2(-.21,.21),s*.59,z+randf2(-.2,.2),s,s*2.5,s*.56,0,0,4)
				sprig.rotation.z=randf2(-.7,.7)
			else:
				tube(self,["ffc277","de8645","ffe3a4"][j%3],x+randf2(-.39,.39),.014,z+randf2(-.41,.41),s*1.5,s*.45,s,.7,0,6)
	batch_static()
	var pollen=GPUParticles3D.new()
	pollen.amount=115
	pollen.lifetime=7.
	pollen.preprocess=6.
	pollen.visibility_aabb=AABB(Vector3(-14,0,-14),Vector3(28,7,28))
	var process=ParticleProcessMaterial.new()
	process.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents=Vector3(11,.5,11)
	process.direction=Vector3(.51,1.,.16)
	process.spread=24.
	process.gravity=Vector3.ZERO
	process.initial_velocity_min=.24
	process.initial_velocity_max=.76
	process.scale_min=.35
	process.scale_max=1.
	pollen.process_material=process
	var dust=SphereMesh.new()
	dust.radius=.027
	dust.height=.054
	dust.radial_segments=6
	dust.rings=3
	dust.material=paint("ffed73",2.)
	pollen.draw_pass_1=dust
	mount(self,pollen,Vector3.UP*.54)

func garden(pos,s):
	var root=mount(self,Node3D.new(),pos)
	root.scale=Vector3.ONE*s
	root.rotation.y=randf2(0,TAU)
	for i in 7:
		var a=i*2.4
		var leaf=pivot(root)
		leaf.rotation.y=a
		var h=randf2(.51,1.45)
		var color=["209a81","38c970","9ade3d","168687","c3e34b"][i%5]
		tube(leaf,color,0,h*.19,.33,.45,h,.25,0.,0.,5).rotation.x=.85
		ball(leaf,color,0,.12,.19,.34,.3,.55)
	for j in 3:
		var rock=tube(root,["70576d","886e83","ffa67a"][j],randf2(-.62,.62),.06,randf2(-.62,.62),.62,randf2(.23,.69),.57,.56,0.,6)
		rock.rotation.x=randf2(-.39,.39)
	for j in 3:
		var f=pivot(root,randf2(-.7,.7),randf2(.27,.65),randf2(-.62,.62))
		var petal=["ff496a","fff981","ff8e2e"][rng.randi_range(0,2)]
		for i in 5:
			var a=i*TAU/5.
			ball(f,petal,.134*cos(a),0,.134*sin(a),.22,.15,.21)
		ball(f,"ffb829",0,.071,0,.16,.14,.16,.3)

func spore(pos,s=1.):
	for i in 3:
		var root=mount(self,Node3D.new(),pos+Vector3(.52*i,0,.45*(i%2)))
		root.rotation.z=[.22,-.14,-.32][i]
		root.scale=Vector3.ONE*[1.,.67,.38][i]*s
		var size_factor=root.scale.x
		# Center the footprint beneath the tilted cap, including the stem.
		if size_factor>=.5:
			obstacle(root.to_global(Vector3(0,1.55,0)),.85*size_factor,2.36*size_factor)
		tube(root,"ffe2a2",0,.85,0,.36,1.96,.36,.59)
		ball(root,"ffbe67",0,1.71,0,1.82,.52,1.82)
		ball(root,"ff3562",0,1.94,0,1.96,.91,1.96)
		ring(root,"ffbd75",1.81,.92,.054,.35)
		for j in 7:
			var a=j*TAU/7.
			ball(root,"ffe9ac",.63*cos(a),2.27,.63*sin(a),.26,.09,.23,.1)
		ball(root,"ffba86",0,2.39,0,.58,.12,.61)

# Consolidate the stationary garden by material and mesh.
func batch_static():
	var groups={}
	for node in find_children("*","MeshInstance3D",true,false):
		if node.mesh is PlaneMesh:continue
		var key=str(node.mesh.get_instance_id(),':',node.material_override.get_instance_id())
		if not groups.has(key):groups[key]=[]
		groups[key].append(node)
	for group in groups.values():
		var batch=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=group[0].mesh
		mm.instance_count=group.size()
		for i in group.size():
			mm.set_instance_transform(i,group[i].global_transform)
			group[i].queue_free()
		batch.material_override=group[0].material_override
		batch.multimesh=mm
		add_child(batch)
