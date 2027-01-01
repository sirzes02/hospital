extends GutTest

const HOSPITAL_SCENE: String = "res://src/world/hospital.tscn"

var hospital: Node3D
var monster: Monster


func before_each() -> void:
	hospital = (load(HOSPITAL_SCENE) as PackedScene).instantiate()
	add_child_autofree(hospital)
	monster = hospital.get_node("Monster")


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_the_cells_are_those_of_the_project() -> void:
	var mesh: NavigationMesh = (hospital.get_node("Walkable") as NavigationRegion3D).navigation_mesh
	assert_gt(mesh.get_polygon_count(), 0, "Press Bake NavigationMesh")
	for cell: String in ["cell_size", "cell_height"]:
		var expected: float = ProjectSettings.get_setting("navigation/3d/default_" + cell)
		assert_almost_eq(float(mesh.get(cell)), expected, 0.001, cell)


func test_there_is_a_way_from_each_stop_to_the_next() -> void:
	assert_gt(monster.route.size(), 1, "Give the stops to Route")
	await _wait_for_the_map()
	for i: int in monster.route.size():
		var from: Marker3D = monster.route[i]
		var to: Marker3D = monster.route[(i + 1) % monster.route.size()]
		var way: PackedVector3Array = _way(from.global_position, to.global_position)
		assert_gt(way.size(), 1, "No way from %s" % from.name)
		if way.is_empty():
			continue
		var left: Vector3 = way[way.size() - 1] - to.global_position
		left.y = 0.0
		assert_lt(left.length(), 0.3, "The doors or the walls close the way to %s" % to.name)


func test_the_way_goes_around_the_furniture() -> void:
	await _wait_for_the_map()
	for path: String in ["RoomA/Bed", "RoomB/Bed", "Corridor/Wheelchair"]:
		var center: Vector3 = (hospital.get_node(path) as Node3D).global_position
		var map: RID = hospital.get_world_3d().navigation_map
		var near: Vector3 = NavigationServer3D.map_get_closest_point(map, center)
		near.y = center.y
		assert_gt(near.distance_to(center), 0.3, "It walks through " + path)


func test_the_monster_leaves_its_place() -> void:
	monster.rest = 0.0
	var start: Vector3 = monster.global_position
	await wait_seconds(1.5)
	assert_gt(monster.global_position.distance_to(start), 0.3)


## The map is made in another thread, and it takes some frames.
func _wait_for_the_map() -> void:
	var stop: Vector3 = (hospital.get_node("Route").get_child(0) as Node3D).global_position
	await wait_until(func() -> bool: return not _way(stop, stop + Vector3.RIGHT).is_empty(), 3.0)


func _way(from: Vector3, to: Vector3) -> PackedVector3Array:
	return NavigationServer3D.map_get_path(hospital.get_world_3d().navigation_map, from, to, true)


func test_the_monster_hears_the_player() -> void:
	var player: Player = hospital.get_node("Player")
	player.made_noise.emit(monster.global_position, 1.0)
	assert_eq(monster.mind.state, Mind.State.LISTEN, "Connect made_noise, of Player, to hear")


func test_the_monster_knows_who_to_look_for() -> void:
	assert_eq(monster.prey, hospital.get_node("Player"), "Give the Player to Prey")


func test_everybody_has_a_layer() -> void:
	var player: Player = hospital.get_node("Player")
	assert_eq(player.collision_layer, 4, "Player: only the layer 3")
	assert_eq(monster.collision_layer, 8, "Monster: only the layer 4")
	assert_true(player.get_collision_mask_value(4), "The Player crosses the Monster")
	assert_true(monster.get_collision_mask_value(3), "The Monster crosses the Player")
