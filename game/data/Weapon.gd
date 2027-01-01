class_name Weapon
extends Resource
@export var damage := 40.0
@export_range(0.01, 10) var interval := 0.65
@export var impulse := 12.0
@export var reach := 4.0
@export_range(0, 360) var arc := 150.0
@export var speed := 36.0
@export var projectile: PackedScene
