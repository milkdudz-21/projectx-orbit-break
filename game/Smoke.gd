extends "res://core/Range.gd"
var hits=[]
func _ready():
	super()
	Events.fx.connect(record)
	test.call_deferred()
func record(kind,_p,v):
	if kind=="damage":hits.append(int(v))
func test():
	var router=$InputRouter
	for key in [KEY_Q,KEY_E,KEY_F,KEY_H]:
		var event=InputEventKey.new()
		event.keycode=key
		event.pressed=true
		Input.parse_input_event(event)
	for i in 80:await get_tree().physics_frame
	print("mode ",hud.mode," close ",closeup," hidden ",not hud.visible_hud," damage ",hits)
	assert(hud.mode==3 and closeup and not hud.visible_hud)
	assert(8 in hits and 40 in hits)
	$InputRouter.set_physics_process(false)
	for i in 170:
		await get_tree().physics_frame
		Events.move.emit(Vector2(0,1))
	print("boundary ",player.position)
	assert(player.position.z>8 and player.position.z<11 and abs(player.position.y)<.1)
	assert(Engine.time_scale==1.)
	print("PASS")
	get_tree().quit()
