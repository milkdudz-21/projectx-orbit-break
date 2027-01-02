extends Marker3D
@export var weapon:Weapon
var remaining:=0.
var bolts=preload("res://waves/Pool.gd").new()

func _ready():
	# Projectiles live in world space, independent of shoulder rotation.
	get_tree().current_scene.add_child(bolts)
	bolts.warm(512,weapon.projectile.instantiate)
	Events.fire.connect(shoot)

func _physics_process(dt):
	remaining=maxf(0.,remaining-dt)

func shoot():
	if remaining>0:return
	var bolt=bolts.take()
	if not bolt:return
	remaining=weapon.interval
	bolt.launch(global_transform,get_parent().global_position,weapon)
	Events.fx.emit("flash",global_position,.08)

