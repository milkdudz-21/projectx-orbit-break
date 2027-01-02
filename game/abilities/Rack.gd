extends Node
signal cast(slot:int,definition:Ability)
const LIMIT=4
var slots:Array[Ability]=[]
var timers=PackedFloat64Array()
var source:Node3D
var world
var pilot:String

func setup(actor:Node3D,system,loadout:AbilityLoadout,label:String):
	source=actor
	world=system
	pilot=label
	slots.resize(LIMIT)
	timers.resize(LIMIT)
	var data=loadout.entries()
	for i in LIMIT:
		if not equip(i,data[i]):push_error("Invalid ability in %s slot %d"%[label,i+1])

func equip(index:int,definition:Ability)->bool:
	if index<0 or index>=LIMIT or (definition and not definition.valid()):return false
	slots[index]=definition
	timers[index]=definition.initial_delay if definition else 0.
	return true

func reset():
	for i in LIMIT:timers[i]=slots[i].initial_delay if slots[i] else 0.

func _physics_process(dt):
	for i in LIMIT:
		var definition=slots[i]
		if not definition:continue
		timers[i]-=dt
		if timers[i]>.000001:continue
		var dir=-source.global_basis.z
		dir.y=0
		if world.activate(definition,source.global_position,dir.normalized()):
			timers[i]=definition.cooldown+maxf(-dt,timers[i])
			cast.emit(i,definition)
		else:
			# Backpressure: retry without spending a cooldown or splitting a volley.
			timers[i]=.1

