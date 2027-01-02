extends "res://core/Form.gd"
const Astro=preload("res://actors/Astro.gd")
const Ren=preload("res://actors/Ren.gd")
const Melee=preload("res://actors/Melee.gd")
const Shooter=preload("res://combat/Shooter.gd")
const Target=preload("res://combat/Target.gd")
var player=Astro.new()
var camera=Camera3D.new()
var hud=preload("res://core/Overlay.gd").new()
var crew=preload("res://core/Crew.gd").new()
var shake=0.
var stop_left:=0.
var zoom=1.
var closeup=false
var island=preload("res://core/Island.gd").new()
var swarm=preload("res://waves/Swarm.gd").new()
var abilities=preload("res://abilities/AbilitySystem.gd").new()
var gun
var end_state:=""

var frog


func _ready():
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("bdc6ff")
	env.ambient_light_energy=.43
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var sky_mat=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("5043c7")
	sky_mat.sky_horizon_color=Color("83edff")
	sky_mat.sky_curve=.34
	sky_mat.ground_horizon_color=sky_mat.sky_horizon_color
	sky.sky_material=sky_mat
	env.sky=sky
	env.glow_enabled=true
	env.glow_intensity=.68
	env.ssao_enabled=true
	env.ssao_radius=1.25
	env.ssao_intensity=2.
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=.85
	env.tonemap_white=3.7
	camera.environment=env
	camera.fov=42
	mount(self,camera,Vector3(0,10,11))
	var sun=DirectionalLight3D.new()
	sun.light_color=Color("fff0cf")
	sun.light_energy=1.14
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=42
	sun.rotation_degrees=Vector3(-53,-38,0)
	add_child(sun)
	add_child(island)
	mount(self,player)
	player.rotation.y=PI-.4
	player.collision_layer=4
	player.collision_mask=3 | island.SCENERY_LAYER
	# A circular footprint can turn flush against a wall without snagging.
	var hull=CollisionShape3D.new()
	hull.shape=CylinderShape3D.new()
	hull.shape.radius=.78
	hull.shape.height=1.8
	mount(player,hull,Vector3.UP*.91)
	var blade=Melee.new()
	blade.weapon=preload("res://data/Cleave.tres")
	mount(player,blade)
	var socket=mount(player,Marker3D.new(),Vector3(-.23,0,.08))
	frog=mount(socket,Ren.new())
	mount(player,crew)
	crew.build(player,frog)
	gun=Shooter.new()
	gun.weapon=preload("res://data/Pulse.tres")
	mount(frog,gun,Vector3(.42,.06,-1.53))
	ring(player,ICE,.034,1.31,.025,1.)
	for point in [Vector2(-4.4,-1.1),Vector2(-2.7,-4.1),Vector2(2.4,-3.2),Vector2(4.95,-.35),Vector2(-3.6,2.68),Vector2(1.9,2.84),Vector2(7.4,2.4),Vector2(.2,-8.2),Vector2(-7.,-3.),Vector2(-7.7,4.8)]:
		var dummy=Target.new()
		dummy.collision_layer=2
		dummy.collision_mask=3
		dummy.lock_rotation=true
		dummy.linear_damp=3.
		dummy.add_to_group("targets")
		mount(self,dummy,Vector3(point.x,0,point.y))
		collider(dummy,Vector3(1.54,2.55,1.54),1.29)
		crew.creature(dummy,dummy.get_index()%3)
	add_child(swarm)
	swarm.setup(player,crew)
	swarm.ended.connect(finish_run)
	hud.swarm=swarm
	add_child(hud)
	add_child(preload("res://combat/Feedback.gd").new())
	Events.fx.connect(feedback)
	var controls=preload("res://actors/InputRouter.gd").new()
	controls.name="InputRouter"
	add_child(controls)
	add_child(abilities)
	abilities.setup(player,frog)
	hud.racks=abilities.racks
	Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	frame_camera()
	if Events.start_survival:
		Events.start_survival=false
		start_run()

func start_run():
	if swarm.active or end_state!="":return
	for dummy in get_tree().get_nodes_in_group("targets"):
		dummy.collision_layer=0
		dummy.remove_from_group("targets")
		dummy.queue_free()
	gun.bolts.clear_active()
	abilities.reset()
	closeup=false
	zoom=1.28
	hud.visible_hud=true
	Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	swarm.start()
	frame_camera()

func finish_run(won):
	end_state="Cay secured" if won else "Hull breached"
	hud.message=end_state
	get_tree().paused=true
	hud.queue_redraw()

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo:return
	if event.keycode==KEY_ENTER and not get_tree().paused:
		start_run()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=maxf(.65,zoom-.1)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=minf(1.5,zoom+.1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F:closeup=not closeup
			KEY_H:
				hud.visible_hud=not hud.visible_hud
				Input.mouse_mode=Input.MOUSE_MODE_HIDDEN if hud.visible_hud else Input.MOUSE_MODE_VISIBLE

func frame_camera():
	var center=player.position+Vector3.UP*(1.62 if closeup else .94)
	camera.position=center+(Vector3(0,2.6,7.15) if closeup else Vector3(0,12.25,10.8))*zoom
	camera.look_at(center)
	camera.h_offset=randf_range(-shake,shake)

func _process(dt):
	if stop_left>0.:
		stop_left-=dt/Engine.time_scale
		if stop_left<=0.:
			Engine.time_scale=1.
			shake=.16
	shake=maxf(0.,shake-dt)
	frame_camera()

func feedback(kind,pos,value):
	match kind:
		"bowl_hit":
			shake=maxf(shake,.07)
		"hurt":
			shake=.19
		"stop":
			if stop_left>0.:return
			stop_left=value
			Engine.time_scale=.05

func _exit_tree():
	Engine.time_scale=1.
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
