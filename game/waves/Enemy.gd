extends StaticBody3D
## Layer 2 is used by Ren's swept ray. Horizontal steering and impulse
## integration are owned by the swarm, independent of render geometry.
var pool
var slot:int
var hp:=0
var maximum:=0
var tier:=0
var radius:=.4
var speed:=1.
var push:=Vector3.ZERO
var hurt:=0.
var phase:=0.
var charge:=0.
var cooldown:=0.
var alert
var pulse_radius:=0.
var shape_node=CollisionShape3D.new()
var next_cell:=-1
var heading:=0.
var is_boss:=false
var title:=""

func _ready():
	collision_mask=0
	var cylinder=CylinderShape3D.new()
	cylinder.height=3.3
	shape_node.shape=cylinder
	shape_node.position.y=1.65
	add_child(shape_node)

func wake(p:Vector3,kind:int,health:int,pace:float,r:float):
	position=p
	hp=health
	maximum=health
	speed=pace
	radius=r
	tier=kind
	is_boss=kind>=3
	shape_node.shape.radius=r
	collision_layer=2
	phase=randf()*TAU
	push=Vector3.ZERO
	hurt=0.
	heading=0.
	cooldown=2.5
	charge=0.
	visible=true

func strike(amount:float,impulse:Vector3):
	if hp<=0:return
	hp=maxi(0,hp-roundi(amount))
	hurt=.14
	push+=impulse*(.16 if is_boss else .86)
	if hp==0:collision_layer=0
	Events.fx.emit("damage",position,amount)

func sleep_in_pool():
	collision_layer=0
	hp=0
	visible=false
	if alert:
		alert.visible=false
		alert=null

