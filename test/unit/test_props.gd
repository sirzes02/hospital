extends GutTest

const WHEELCHAIR: String = "res://src/props/wheelchair/wheelchair.tscn"
const NIGHTSTAND: String = "res://src/props/nightstand/nightstand.tscn"
const ROOM: String = "res://src/world/room.tscn"
const CORRIDOR: String = "res://src/world/corridor.tscn"


func test_the_shapes_cover_their_models() -> void:
	for path: String in [WHEELCHAIR, NIGHTSTAND]:
		var prop: Node3D = _add(path)
		var body: CollisionShape3D = prop.get_node("Body")
		var size: Vector3 = (body.shape as BoxShape3D).size
		var box: AABB = AABB(body.position - size / 2.0, size)
		var model: AABB = _bounds(prop.get_node("Model"))
		assert_almost_eq(box.get_center(), model.get_center(), Vector3(0.1, 0.1, 0.1), path)
		assert_almost_eq(box.size, model.size, Vector3(0.2, 0.2, 0.2), path)
		assert_almost_eq(box.position.y, 0.0, 0.05, path + " has to touch the floor")


func test_the_drawer_and_the_box_are_open() -> void:
	var nightstand: Node3D = _add(NIGHTSTAND)
	var drawer: Node3D = nightstand.get_node("Model/painted_wooden_nightstand_drawer")
	assert_between(drawer.position.z, 0.25, 0.45, "It was closed at 0.21")
	assert_almost_eq(drawer.position.y, 0.512, 0.01, "Move it only along Z")
	var lid: Node3D = nightstand.get_node("MedicalBox/medical_box_lid")
	assert_between(lid.rotation_degrees.x, -110.0, -20.0)


func test_the_medical_box_is_on_the_nightstand() -> void:
	var nightstand: Node3D = _add(NIGHTSTAND)
	var box: AABB = _bounds(nightstand.get_node("MedicalBox"))
	assert_almost_eq(box.position.y, 0.616, 0.01)


func test_the_crutches_lean_on_the_wall() -> void:
	var room: Node3D = _add(ROOM)
	var crutches: AABB = _bounds(room.get_node("Crutches"))
	# The wall of the north is at -5
	assert_between(crutches.position.z, -5.0, -4.9)
	assert_almost_eq(crutches.position.y, 0.0, 0.05)


func test_the_wheelchair_stops_the_player_and_not_the_doors() -> void:
	var corridor: Node3D = _add(CORRIDOR)
	var chair: Node3D = corridor.get_node_or_null("Wheelchair")
	assert_true(chair is StaticBody3D, "Put wheelchair.tscn in corridor.tscn")
	if chair == null:
		return
	var bounds: AABB = _bounds(chair)
	assert_lt(bounds.end.z, -2.0, "The doors need this place to open")
	assert_gt(bounds.position.z, -5.0)


func _add(path: String) -> Node3D:
	var scene: Node3D = (load(path) as PackedScene).instantiate()
	add_child_autofree(scene)
	return scene


## The box around all the points of a model, in the world.
func _bounds(model: Node) -> AABB:
	var bounds: AABB = AABB()
	var empty: bool = true
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface: int in mesh.mesh.get_surface_count():
			var points: PackedVector3Array = mesh.mesh.surface_get_arrays(surface)[
				Mesh.ARRAY_VERTEX
			]
			for point: Vector3 in points:
				var place: Vector3 = mesh.global_transform * point
				bounds = AABB(place, Vector3.ZERO) if empty else bounds.expand(place)
				empty = false
	return bounds
