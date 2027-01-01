extends CharacterBody3D

@export var speed := 8.0

func _ready():
	Events.move.connect(drive)

func drive(axis: Vector2):
	var right := get_viewport().get_camera_3d().global_basis.x
	right.y = 0
	right = right.normalized()
	velocity = (right * axis.x + right.cross(Vector3.UP) * axis.y) * speed
	if velocity.length_squared() > 0:
		look_at(global_position + velocity)
	move_and_slide()
	Events.fx.emit("drive", global_position, velocity.length())
