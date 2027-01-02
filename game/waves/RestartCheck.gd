extends Node
## Exists outside the scene only for WaveTest, to exercise the real reload keys.
func check():
	var tree=get_tree()
	tree.current_scene.keypress(KEY_R)
	await tree.scene_changed
	var retry=tree.current_scene
	assert(retry.swarm.active and retry.swarm.hp==120 and retry.swarm.kills==0)
	assert(not tree.paused and Events.swarm==retry.swarm.foes)
	retry.swarm.harm(120)
	await tree.physics_frame
	await tree.process_frame
	assert(tree.paused and retry.end_state=="Hull breached")
	retry.keypress(KEY_T)
	await tree.scene_changed
	assert(not tree.paused and not tree.current_scene.swarm.active)
	assert(Events.swarm==null and tree.get_nodes_in_group("targets").size()==10)
	print("Retry / loss / training PASS")
	print("WAVE PASS")
	tree.quit()
