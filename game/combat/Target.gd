extends RigidBody3D
var life_id:=0

func ability_hit(amount:float, impulse:Vector3):
	strike(amount,impulse)

func strike(amount: float, impulse: Vector3):
	apply_central_impulse(impulse)
	Events.fx.emit("damage", global_position, amount)
