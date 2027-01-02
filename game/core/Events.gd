extends Node
signal move(axis: Vector2)
signal aim(cursor: Vector2, auto: bool)
var swarm
var start_survival:=false
signal swing
signal fire
signal fx(kind: String, position: Vector3, value: float)
