class_name AbilityLoadout
extends Resource
@export var slot_1: Ability
@export var slot_2: Ability
@export var slot_3: Ability
@export var slot_4: Ability

func entries() -> Array:
	return [slot_1,slot_2,slot_3,slot_4]
