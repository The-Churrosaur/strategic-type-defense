extends SceneTree
## Runs against the exported pack with no access to the project's source files.


func _initialize() -> void:
	check_modes.call_deferred()


func check_modes() -> void:
	create_timer(5.0).timeout.connect(func() -> void: fail("Timed out loading the web pack."))
	for scene_path: String in ["res://game/game.tscn", "res://game/endless_game.tscn"]:
		if change_scene_to_file(scene_path) != OK:
			fail("Could not open %s" % scene_path)
			return
		await scene_changed
		var enemies: Node = current_scene.get_node_or_null("Level/Enemies")
		if enemies == null or enemies.get_child_count() == 0:
			fail("No enemies spawned in %s" % scene_path)
			return
		print("Initial enemy spawned in %s" % scene_path)
	quit()


func fail(message: String) -> void:
	push_error(message)
	quit(1)
