extends "res://core/Range.gd"

func _ready():
	super()
	$InputRouter.set_physics_process(false)
	for rack in abilities.racks:rack.set_physics_process(false)
	test.call_deferred()

func approach(index:int):
	var obstacle=island.obstacles.get_child(index)
	var goal=obstacle.global_position
	goal.y=0.
	var out=goal.normalized()
	player.position=goal-out*3.4
	for i in 28:
		await get_tree().physics_frame
		Events.move.emit(Vector2(out.x,out.z))
	var distance=player.position.distance_to(goal)
	print("Clearance ",distance," required ",obstacle.shape.radius+.78)
	assert(distance>=obstacle.shape.radius+.76)
	assert(distance<obstacle.shape.radius+1.05)
	assert(absf(player.position.y)<.05)
	var contact=player.position
	for i in 9:
		await get_tree().physics_frame
		Events.move.emit(Vector2(-out.z,out.x))
	assert(player.position.distance_to(contact)>.4)

func test():
	await get_tree().physics_frame
	assert(island.obstacles.get_child_count()==51)
	var rock=-1
	for i in island.obstacles.get_child_count():
		var node=island.obstacles.get_child(i)
		if is_equal_approx(node.shape.radius,.93) and node.position.length()<11.5:
			rock=i
			break
	assert(rock>=0)
	await approach(2)
	start_run()
	swarm.set_physics_process(false)
	await approach(2)
	await approach(rock)
	print("SHORE PASS")
	get_tree().quit()
