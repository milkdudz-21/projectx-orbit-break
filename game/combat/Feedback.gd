extends "res://core/Form.gd"
## Persistent effects. Reuse the oldest spark or number during a burst.
const SPARKS=192
const NUMBERS=36
var sparks:Array[MeshInstance3D]=[]
var labels:Array[Label3D]=[]
var velocities=PackedVector3Array()
var ages=PackedFloat32Array()
var times=PackedFloat32Array()
var cursor=0
var next_label=0
var trail
var trail_age:=1.
var blast
var blast_radius:=0.
var blast_age:=1.
var budget=0
var gold
var cyan
var flash

func _ready():
	var small=SphereMesh.new()
	small.radial_segments=7
	small.rings=4
	library.egg=small
	gold=paint("ffb32e",2.)
	cyan=paint(ICE,2.)
	flash=paint("ffef94",4.)
	velocities.resize(SPARKS)
	ages.resize(SPARKS)
	times.resize(NUMBERS)
	for i in SPARKS:
		var s=ball(self,ICE,0,0,0,1,1,1,2.)
		s.visible=false
		s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sparks.append(s)
	for i in NUMBERS:
		var label=Label3D.new()
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test=true
		label.outline_size=13
		label.pixel_size=.018
		label.visible=false
		add_child(label)
		labels.append(label)
	trail=pivot(self)
	slash_arc(trail,4.,.72,"17caff",1.2)
	slash_arc(trail,4.04,.21,"a8ffff",2.6)
	slash_arc(trail,3.14,.11,ICE,1.8)
	trail.visible=false
	blast=ring(self,"ff4f49",.15,1.,.057,2.)
	blast.visible=false
	Events.fx.connect(cue)

func spark(pos,material,axis):
	var i=cursor
	cursor=(cursor+1)%SPARKS
	var s=sparks[i]
	s.position=pos
	s.material_override=material
	s.visible=true
	if axis==Vector3.ZERO:
		s.scale=Vector3.ONE*.54
		ages[i]=.09
	else:
		s.scale=Vector3(.09,.09,.5)
		s.look_at(pos+axis,Vector3.RIGHT if absf(axis.y)>.99 else Vector3.UP)
		ages[i]=.24
	velocities[i]=axis*randf_range(3.,8.)

func burst(pos,material,count):
	for i in count:
		var axis=Vector3(randf_range(-1.,1.),randf_range(-.3,1.),randf_range(-1.,1.)).normalized()
		spark(pos,material,axis)

func cue(kind,pos,value):
	match kind:
		"roll":
			burst(pos,cyan,2)
		"expire":
			burst(pos,cyan,18)
		"cast":
			burst(pos+Vector3.UP,gold,8)
		"bowl_hit":
			if budget<=5:burst(pos,cyan,6)
		"nova":
			blast.position=pos+Vector3.UP*.15
			blast.scale=Vector3.ONE
			blast_radius=value
			blast_age=0.
			blast.visible=true
		"damage":
			if budget>=6:return
			budget+=1
			var i=next_label
			next_label=(next_label+1)%NUMBERS
			var label=labels[i]
			label.position=pos+Vector3.UP*2.35
			label.text=str(int(value))
			label.modulate=Color("ffeb65") if value>10 else Color.WHITE
			label.visible=true
			times[i]=.5
			burst(pos+Vector3.UP*1.25,gold,10)
		"flash","impact":
			spark(pos,flash,Vector3.ZERO)
			burst(pos,cyan,6)
		"slash":
			trail.position=pos+Vector3.UP*.7
			trail.rotation.y=value
			trail.scale=Vector3.ONE*.69
			trail_age=0.
			trail.visible=true

func _process(dt):
	budget=0
	for i in SPARKS:
		if ages[i]<=0.:continue
		var s=sparks[i]
		ages[i]-=dt
		if ages[i]<=0.:
			s.visible=false
			continue
		s.position+=velocities[i]*dt
		s.scale*=ages[i]/(ages[i]+dt)
	for i in NUMBERS:
		if times[i]<=0.:continue
		var label=labels[i]
		times[i]-=dt
		if times[i]<=0.:
			label.visible=false
			continue
		label.position.y+=maxf(0.,times[i]-.15)*14.*dt
		label.modulate.a=minf(1.,times[i]/.15)
	if trail.visible:
		trail_age+=dt
		var f=trail_age/.095
		trail.visible=f<2.
		if f<1.:trail.scale=Vector3.ONE*(.69+.31*f)
		else:trail.scale=Vector3.ONE.lerp(Vector3(1.06,.01,1.06),clampf(f-1.,0.,1.))
	if blast.visible:
		blast_age+=dt
		blast.scale=Vector3.ONE.lerp(Vector3(blast_radius,.5,blast_radius),blast_age/.19)
		blast.visible=blast_age<.19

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
