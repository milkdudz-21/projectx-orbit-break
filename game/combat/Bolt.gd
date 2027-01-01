extends MeshInstance3D
var weapon: Weapon
var traveled := 0.0
var origin: Vector3

func _physics_process(dt):
	var step := minf(weapon.speed * dt, weapon.reach - traveled)
	var next := global_position - global_basis.z * step
	var query := PhysicsRayQueryParameters3D.create(origin if traveled == 0.0 else global_position, next, 2)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		hit.collider.strike(weapon.damage, -global_basis.z * weapon.impulse)
		Events.fx.emit("impact", hit.position, weapon.damage)
		queue_free()
	else:
		global_position = next
		traveled += step
		if traveled >= weapon.reach:
			queue_free()
