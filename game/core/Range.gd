extends Node3D
const Astro = preload("res://actors/Astro.gd")
const Ren = preload("res://actors/Ren.gd")
const Melee = preload("res://actors/Melee.gd")
const Shooter = preload("res://combat/Shooter.gd")
const Target = preload("res://combat/Target.gd")
var player = Astro.new()
var camera := Camera3D.new()
var hud := Label.new()
var shake := 0.0
var stopping := false

func mount(parent, child, pos = Vector3.ZERO):
	parent.add_child(child)
	child.position = pos
	return child

func box(parent, size, pos, color, solid = false):
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/Toon.gdshader")
	mat.set_shader_parameter("tint", Color(color))
	mat.next_pass = ShaderMaterial.new()
	mat.next_pass.shader = preload("res://shaders/Outline.gdshader")
	mesh.material_override = mat
	mount(parent, mesh, pos)
	if solid:
		var collider := CollisionShape3D.new()
		collider.shape = BoxShape3D.new()
		collider.shape.size = size
		mount(parent, collider, pos)
	return mesh

func _ready():
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("191b38")
	env.glow_enabled = true
	env.ssao_enabled = true
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	camera.environment = env
	camera.fov = 42
	mount(self, camera, Vector3(0, 18, 14))
	camera.look_at(Vector3.ZERO)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-55,-35,0)
	add_child(sun)
	var floor_body = mount(self, StaticBody3D.new())
	box(floor_body, Vector3(60,1,60), Vector3(0,-0.5,0), "514888", true)
	for i in range(-30,31,3):
		box(floor_body, Vector3(60,0.01,0.02), Vector3(0,0,i), "776bb8")
		box(floor_body, Vector3(0.02,0.01,60), Vector3(i,0,0), "776bb8")
	for i in [-1,1]:
		box(floor_body,Vector3(60,4,1),Vector3(0,2,i*30),"352a69",true)
		box(floor_body,Vector3(1,4,60),Vector3(i*30,2,0),"352a69",true)
	mount(self, player)
	player.collision_mask = 3
	box(player, Vector3(1.5,1.6,1), Vector3(0,0.85,0), "ff763e", true)
	box(player, Vector3(1.1,0.35,0.2), Vector3(0,1.2,-0.54), "54ffff")
	var blade = Melee.new()
	blade.weapon = preload("res://data/Cleave.tres")
	mount(player, blade)
	var socket = mount(player, Marker3D.new(), Vector3(0.55,1.98,0))
	var frog = mount(socket, Ren.new())
	box(frog, Vector3(0.85,0.65,0.7), Vector3.ZERO, "95ff52")
	for x in [-0.25,0.25]:
		box(frog, Vector3.ONE*0.24, Vector3(x,0.34,-0.24), "ffffff")
		box(frog, Vector3.ONE*0.14, Vector3(x,0.34,-0.34), "191533")
	box(frog,Vector3(0.25,0.25,1),Vector3(0,0,-0.7),"51ddff")
	var gun = Shooter.new()
	gun.weapon = preload("res://data/Pulse.tres")
	mount(frog, gun, Vector3(0,0,-1.25))
	for i in 16:
		var dummy = Target.new()
		dummy.collision_layer = 2
		dummy.collision_mask = 3
		dummy.lock_rotation = true
		dummy.linear_damp = 3
		dummy.add_to_group("targets")
		mount(self,dummy,Vector3.FORWARD.rotated(Vector3.UP,i*TAU/16)*(3 if i%4==0 else 9))
		box(dummy, Vector3(1,2.6,1), Vector3(0,1.31,0), "ff4195", true)
	add_child(hud)
	Events.fx.connect(feedback)
	feedback("mode",Vector3.ZERO,0)
	add_child(preload("res://actors/InputRouter.gd").new())

func _process(dt):
	shake = maxf(shake - dt, 0)
	camera.position = player.position + Vector3(randf_range(-shake,shake),18,14)

func feedback(kind, pos, value):
	match kind:
		"mode":
			hud.text = "  WASD   •   LMB / Q  Cleave %s   •   RMB / E  Pulse %s" % ["AUTO" if int(value)&1 else "MANUAL","AUTO" if int(value)&2 else "MANUAL"]
		"stop":
			if stopping:
				return
			stopping = true
			Engine.time_scale = 0.05
			await get_tree().create_timer(value,true,false,true).timeout
			Engine.time_scale = 1
			stopping = false
			shake = 0.18
		"damage":
			var label = mount(self,Label3D.new(),pos+Vector3.UP*3)
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.text = str(int(value))
			label.pixel_size = 0.02
			var tween = create_tween()
			tween.tween_property(label,"position:y",4.4,0.45)
			tween.tween_callback(label.queue_free)
		"flash","impact":
			var spark = box(self,Vector3.ONE*0.45,pos,"ffff80")
			var tween = create_tween()
			tween.tween_property(spark,"scale",Vector3.ONE*0.01,0.09)
			tween.tween_callback(spark.queue_free)
		"slash":
			var trail = mount(self,Node3D.new(),pos+Vector3.UP)
			trail.rotation.y = value
			for i in range(-15,16):
				var a = deg_to_rad(i*5)
				var mark = box(trail,Vector3(0.36,0.07,0.18),Vector3.FORWARD.rotated(Vector3.UP,a)*3.9,"72ffff")
				mark.rotation.y = a
			var tween = create_tween()
			tween.tween_property(trail,"scale",Vector3.ONE*1.08,0.16)
			tween.tween_callback(trail.queue_free)

func _exit_tree():
	Engine.time_scale = 1

