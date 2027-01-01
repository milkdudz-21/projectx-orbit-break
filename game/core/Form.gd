extends Node3D
const INK="191932"
const STEEL="424266"
const MILK="fff5d8"
const GOLD="ffb32d"
const ORANGE="ff5425"
const ICE="4affff"
const LIME="98f638"
var library := {}
var paints := {}

func mount(parent, child, pos = Vector3.ZERO):
	parent.add_child(child)
	child.position = pos
	return child

func pivot(parent, x=0., y=0., z=0.):
	return mount(parent,Node3D.new(),Vector3(x,y,z))

func paint(color, glow=0., outline=false):
	var key = str(color,glow,outline)
	if not paints.has(key):
		var m = ShaderMaterial.new()
		m.shader = preload("res://shaders/Toon.gdshader")
		m.set_shader_parameter("tint",Color(color))
		m.set_shader_parameter("glow",float(glow))
		if outline:
			var line = ShaderMaterial.new()
			line.shader = preload("res://shaders/Outline.gdshader")
			m.next_pass = line
		paints[key]=m
	return paints[key]

func part(parent, mesh, color, x,y,z, w,h,d, glow=0., outline=false):
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = paint(color,glow,outline)
	n.scale = Vector3(w,h,d)
	return mount(parent,n,Vector3(x,y,z))

func ball(parent,c,x,y,z,w,h,d,g=0.,line=false):
	if not library.has("egg"):
		var mesh=SphereMesh.new()
		mesh.radial_segments=20
		mesh.rings=12
		library.egg=mesh
	return part(parent,library.egg,c,x,y,z,w,h,d,g,line)

# Project a subdivided cube onto a rounded hull with a constant bevel radius.
func shell():
	if library.has("shell"):
		return library.shell
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps=[-0.5,-0.448,-0.32,0.32,0.448,0.5]
	for n in [Vector3.UP,Vector3.DOWN,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
		var u=Vector3.RIGHT if abs(n.x)<0.1 else Vector3.UP
		var v=u.cross(n)
		for i in 5:
			for j in 5:
				for k in [0,1,3,0,3,2]:
					var p=n*0.5+u*steps[i+(k&1)]+v*steps[j+(k>>1)]
					var core=p.clampf(-0.32,0.32)
					var normal=(p-core).normalized()
					st.set_normal(normal)
					st.add_vertex(core+normal*0.18)
	st.index()
	library.shell=st.commit()
	return library.shell

func armor(parent,c,x,y,z,w,h,d,g=0.,line=false):
	return part(parent,shell(),c,x,y,z,w,h,d,g,line)

func tube(parent,c,x,y,z,w,h,d,tip=1.,g=0.,sides=12):
	var key=str(tip,"/",sides)
	if not library.has(key):
		var mesh=CylinderMesh.new()
		mesh.height=1
		mesh.radial_segments=sides
		mesh.bottom_radius=0.5
		mesh.top_radius=0.5*tip
		library[key]=mesh
	return part(parent,library[key],c,x,y,z,w,h,d,g)

func ring(parent,c,y,r,width,g=0.):
	var mesh=TorusMesh.new()
	mesh.inner_radius=r-width
	mesh.outer_radius=r+width
	mesh.ring_segments=8
	mesh.rings=64
	return part(parent,mesh,c,0,y,0,1,1,1,g)

func collider(parent,size,y):
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=size
	return mount(parent,shape,Vector3.UP*y)

