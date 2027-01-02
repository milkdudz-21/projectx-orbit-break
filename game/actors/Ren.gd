extends Node3D

func _ready():
	Events.aim.connect(track)

func track(cursor: Vector2, auto: bool):
	var point := global_position
	if auto:
		var best := INF
		var pool=Events.swarm
		var units=pool.slots if pool else get_tree().get_nodes_in_group("targets")
		for i in (pool.count if pool else units.size()):
			var target=units[i]
			if pool and target.hp<=0:continue
			var d := global_position.distance_squared_to(target.global_position)
			if d < best:
				best = d
				point = target.global_position
	else:
		var camera := get_viewport().get_camera_3d()
		var start := camera.project_ray_origin(cursor)
		var query := PhysicsRayQueryParameters3D.create(start, start + camera.project_ray_normal(cursor) * 200, 1)
		var result := get_world_3d().direct_space_state.intersect_ray(query)
		if result:
			point = result.position
	point.y = global_position.y
	if global_position.distance_squared_to(point) > 0.0001:
		look_at(point)
		Events.fx.emit("lock", point, int(auto))
