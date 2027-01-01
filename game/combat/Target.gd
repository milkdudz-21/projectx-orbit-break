extends RigidBody3D

func strike(amount: float, impulse: Vector3):
	apply_central_impulse(impulse)
	Events.fx.emit("damage", global_position, amount)
