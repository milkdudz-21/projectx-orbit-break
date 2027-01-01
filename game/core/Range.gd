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
var stopping=false
var zoom=1.
var closeup=false
var island=preload("res://core/Island.gd").new()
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
	player.collision_mask=3
	collider(player,Vector3(1.48,1.8,1.18),.91)
	var blade=Melee.new()
	blade.weapon=preload("res://data/Cleave.tres")
	mount(player,blade)
	var socket=mount(player,Marker3D.new(),Vector3(-.23,0,.08))
	frog=mount(socket,Ren.new())
	mount(player,crew)
	crew.build(player,frog)
	var gun=Shooter.new()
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
	add_child(hud)
	Events.fx.connect(feedback)
	var controls=preload("res://actors/InputRouter.gd").new()
	controls.name="InputRouter"
	add_child(controls)
	Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	frame_camera()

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
	island.clear_view(player.position)
	var center=player.position+Vector3.UP*(1.62 if closeup else .94)
	camera.position=center+(Vector3(0,2.6,7.15) if closeup else Vector3(0,12.25,10.8))*zoom
	camera.look_at(center)
	camera.h_offset=randf_range(-shake,shake)

func _process(dt):
	shake=maxf(0.,shake-dt)
	frame_camera()

func burst(pos,color,count):
	for i in count:
		var axis=Vector3(randf_range(-1.,1.),randf_range(-.3,1.),randf_range(-1.,1.)).normalized()
		var spark=ball(self,color,pos.x,pos.y,pos.z,.09,.09,.5,2.)
		spark.look_at(pos+axis)
		var tw=create_tween().set_parallel()
		tw.tween_property(spark,"position",pos+axis*randf_range(.46,1.54),.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(spark,"scale",Vector3.ONE*.001,.24)
		tw.chain().tween_callback(spark.queue_free)

func slash_arc(root,r,width,color,glow):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 56:
		for k in [0,1,2,1,3,2]:
			var f=(i+(k&1))/56.
			var a=deg_to_rad(-75.+f*150.)
			var radius=r-width*(k>>1)*sin(f*PI)
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(sin(a)*radius,f*.8,-cos(a)*radius))
	var mat=StandardMaterial3D.new()
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled=true
	mat.emission=Color(color)
	mat.emission_energy_multiplier=glow
	mat.albedo_color=Color(color)
	var mesh=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if r>4.:mesh.position.y=.027
	mesh.material_override=mat
	root.add_child(mesh)

func feedback(kind,pos,value):
	match kind:
		"stop":
			if stopping:return
			stopping=true
			Engine.time_scale=.05
			await get_tree().create_timer(value,true,false,true).timeout
			Engine.time_scale=1.
			stopping=false
			shake=.16
		"damage":
			var label=mount(self,Label3D.new(),pos+Vector3.UP*2.35)
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.no_depth_test=true
			label.text=str(int(value))
			label.modulate=Color("ffeb65") if value>10 else Color.WHITE
			label.outline_size=13
			label.pixel_size=.018
			var tw=create_tween()
			tw.tween_property(label,"position:y",3.24,.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(label,"modulate:a",0.,.15)
			tw.tween_callback(label.queue_free)
			burst(pos+Vector3.UP*1.25,"ffb32e",10)
		"flash","impact":
			var spark=ball(self,"ffef94",pos.x,pos.y,pos.z,.54,.54,.54,4.)
			var tw=create_tween()
			tw.tween_property(spark,"scale",Vector3.ONE*.01,.09)
			tw.tween_callback(spark.queue_free)
			burst(pos,ICE,6)
		"slash":
			var trail=mount(self,Node3D.new(),pos+Vector3.UP*.7)
			trail.rotation.y=value
			slash_arc(trail,4.,.72,"17caff",1.2)
			slash_arc(trail,4.04,.21,"a8ffff",2.6)
			slash_arc(trail,3.14,.11,ICE,1.8)
			var tw=create_tween()
			trail.scale=Vector3.ONE*.69
			tw.tween_property(trail,"scale",Vector3.ONE,.095)
			tw.tween_property(trail,"scale",Vector3(1.06,.01,1.06),.095)
			tw.tween_callback(trail.queue_free)

func _exit_tree():
	Engine.time_scale=1.
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
