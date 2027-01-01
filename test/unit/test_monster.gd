extends GutTest

const MONSTER_SCENE: String = "res://src/monster/monster.tscn"
const DOOR_SCENE: String = "res://src/world/door/door.tscn"

var monster: Monster


func before_each() -> void:
	monster = (load(MONSTER_SCENE) as PackedScene).instantiate()
	add_child_autofree(monster)
	# It does not walk while a test looks at it
	monster.set_physics_process(false)


func test_goes_to_the_stops_in_order_and_starts_again() -> void:
	for x: float in [1.0, 2.0, 3.0]:
		var stop: Marker3D = Marker3D.new()
		stop.position.x = x
		add_child_autofree(stop)
		monster.route.append(stop)
	var agent: NavigationAgent3D = monster.get_node("Agent")
	for x: float in [1.0, 2.0, 3.0, 1.0]:
		monster.go_on()
		assert_almost_eq(agent.target_position.x, x, 0.001)


func test_without_a_route_it_stays() -> void:
	monster.go_on()
	assert_eq((monster.get_node("Agent") as NavigationAgent3D).target_position, Vector3.ZERO)


func test_does_not_look_up_or_down() -> void:
	var direction: Vector3 = monster.flat_direction(Vector3(3.0, 5.0, 0.0))
	assert_almost_eq(direction, Vector3.RIGHT, Vector3.ONE * 0.001)


func test_turns_little_by_little_until_it_looks_there() -> void:
	monster.turn(Vector3.RIGHT, 0.1)
	assert_almost_eq(monster.rotation.y, -Monster.TURN_SPEED * 0.1, 0.001)
	monster.turn(Vector3.RIGHT, 10.0)
	assert_almost_eq(-monster.basis.z, Vector3.RIGHT, Vector3.ONE * 0.001)


func test_turns_before_it_walks() -> void:
	assert_almost_eq(monster.walk_velocity(Vector3.FORWARD).length(), Monster.WALK_SPEED, 0.001)
	assert_almost_eq(monster.walk_velocity(Vector3.BACK).length(), 0.0, 0.001)


func test_opens_a_door_but_does_not_close_it() -> void:
	var door: Door = (load(DOOR_SCENE) as PackedScene).instantiate()
	door.position = Vector3(-0.5, 0.0, -1.0)
	add_child_autofree(door)
	await wait_physics_frames(3)
	monster.open_door()
	assert_true(door.is_open, "Look at the Collision Mask of Reach, and at the layer of the door")
	monster.open_door()
	assert_true(door.is_open, "It closed the door again")


func test_its_steps_sound_deeper_than_ours() -> void:
	var steps: Steps = monster.get_node("Steps")
	assert_not_null(steps.stream)
	assert_lt(steps.pitch_scale, 1.0)


func test_hears_a_soft_step_only_from_near() -> void:
	var far: Vector3 = Vector3(Monster.HEARING * 0.9, 0.0, 0.0)
	monster.hear(far, Player.SNEAK_LOUDNESS)
	assert_eq(monster.mind.state, Mind.State.PATROL)
	monster.hear(far, 1.0)
	assert_eq(monster.mind.state, Mind.State.LISTEN)


func test_a_chase_follows_the_noise() -> void:
	var agent: NavigationAgent3D = monster.get_node("Agent")
	monster.hear(Vector3.RIGHT, 1.0)
	monster.mind.think(Mind.DOUBT_TIME, false)
	monster.hear(Vector3.RIGHT * 2.0, 1.0)
	assert_eq(agent.target_position, Vector3.RIGHT * 2.0)
	monster.hear(Vector3.RIGHT * 3.0, 1.0)
	assert_eq(agent.target_position, Vector3.RIGHT * 3.0)


func test_the_eyes_change_with_what_it_thinks() -> void:
	var eye: MeshInstance3D = monster.get_node("Husk/Armature/GeneralSkeleton/Head/LeftEye")
	var glow: StandardMaterial3D = eye.get_active_material(0)
	assert_eq(glow.emission, Monster.EYES[Mind.State.PATROL])
	monster.hear(Vector3.RIGHT, 1.0)
	assert_eq(glow.emission, Monster.EYES[Mind.State.LISTEN])


func test_arrives_although_the_player_is_in_the_way() -> void:
	# Two bodies with a radius of 0.3 cannot be nearer than 0.6
	var agent: NavigationAgent3D = monster.get_node("Agent")
	assert_gt(agent.target_desired_distance, 0.6, "Change Target Desired Distance of Agent")
