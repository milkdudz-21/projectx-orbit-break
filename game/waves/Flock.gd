extends MultiMeshInstance3D
## Bake the segmented training creature into one indexed mesh at startup.
## A single MultiMesh renders regulars. Bosses share a second crowned mesh.
var colors=[Color("ff3567"),Color("9854ff"),Color("ff802f"),Color("ba26fb"),Color("fc2249")]

func setup(crew,capacity:int,crowned:bool):
	var model=Node3D.new()
	add_child(model)
	var normal_mesh=crew.library.egg
	var small=SphereMesh.new()
	small.radial_segments=10 if crowned else 7
	small.rings=6 if crowned else 4
	crew.library.egg=small
	crew.creature(model,0)
	crew.library.egg=normal_mesh
	var pivot=model.get_meta("body")
	pivot.position=Vector3.ZERO
	if crowned:
		crew.ring(pivot,"ffbd28",.84,.48,.085,1.)
		for i in 7:
			var a=i*TAU/7.
			crew.tube(pivot,"ffca36",.48*cos(a),1.01,.48*sin(a),.29,.51,.29,.04,0.,6)
			crew.ball(pivot,"fe3973",.48*cos(a),1.27,.48*sin(a),.14,.14,.14)
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in model.find_children("*","MeshInstance3D",true,false):
		var pose:Transform3D=model.global_transform.affine_inverse()*n.global_transform
		var normal_basis=pose.basis.inverse().transposed()
		var arrays=n.mesh.surface_get_arrays(0)
		var c:Color=n.material_override.get_shader_parameter("tint")
		var shell=c.is_equal_approx(Color("ef316d"))
		c=c.srgb_to_linear()
		c.a=1. if shell else 0.
		for index in arrays[Mesh.ARRAY_INDEX]:
			builder.set_color(c)
			builder.set_normal((normal_basis*arrays[Mesh.ARRAY_NORMAL][index]).normalized())
			builder.add_vertex(pose*arrays[Mesh.ARRAY_VERTEX][index])
	builder.index()
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=builder.commit()
	multimesh.instance_count=capacity
	multimesh.visible_instance_count=0
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/Swarm.gdshader")
	model.queue_free()
	for i in colors.size():colors[i]=colors[i].srgb_to_linear()

func draw_unit(index:int,unit):
	var size_factor:float=unit.radius/.61
	var wave=sin(unit.phase)
	var pose=Basis.from_euler(Vector3(.26-unit.hurt,unit.heading,.084*wave))
	pose=pose.scaled_local(Vector3(1.,1.+wave*.05-unit.hurt,1.)*size_factor)
	var pos:Vector3=unit.position+Vector3.UP*size_factor*(.8+wave*.085+unit.hurt)
	multimesh.set_instance_transform(index,Transform3D(pose,pos))
	var tint:Color=colors[unit.tier]
	tint.a=unit.hurt*5.
	multimesh.set_instance_custom_data(index,tint)

