extends Marker3D

@export var weapon: Weapon
var remaining := 0.0

func _ready():
	Events.fire.connect(shoot)

func _physics_process(dt):
	remaining = maxf(0, remaining - dt)

func shoot():
	if remaining > 0:
		return
	remaining = weapon.interval
	var bolt = weapon.projectile.instantiate()
	get_tree().current_scene.add_child(bolt)
	bolt.global_transform = global_transform
	bolt.weapon = weapon
	bolt.origin = get_parent().global_position
	Events.fx.emit("flash", global_position, 0.08)
