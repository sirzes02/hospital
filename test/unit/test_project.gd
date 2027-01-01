extends GutTest


func test_every_action_has_a_key() -> void:
	var actions: Array[StringName] = [
		&"move_forward",
		&"move_back",
		&"move_left",
		&"move_right",
		&"toggle_flashlight",
		&"interact",
		&"sneak",
	]
	for action: StringName in actions:
		assert_true(InputMap.has_action(action), action)
		assert_gt(InputMap.action_get_events(action).size(), 0, action)


func test_the_game_starts_in_a_scene_that_exists() -> void:
	var scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_true(ResourceLoader.exists(scene), scene)
