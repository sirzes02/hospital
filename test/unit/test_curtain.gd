extends GutTest

const CURTAIN: String = "res://src/props/curtain/curtain.tscn"
const ROOM: String = "res://src/world/room.tscn"

var curtain: Curtain
var cloth: MeshInstance3D


func before_each() -> void:
	curtain = (load(CURTAIN) as PackedScene).instantiate() as Curtain
	add_child_autofree(curtain)
	cloth = curtain.get_node("Cloth")


func test_the_cloth_has_enough_points_to_fold() -> void:
	var quad: QuadMesh = cloth.mesh as QuadMesh
	assert_not_null(quad, "The mesh of Cloth has to be a QuadMesh")
	if quad != null:
		assert_gt(quad.subdivide_width, 99)
		assert_gt(quad.subdivide_depth, 9)


func test_the_shader_knows_the_size_of_the_mesh() -> void:
	var quad: QuadMesh = cloth.mesh as QuadMesh
	var material: ShaderMaterial = quad.material as ShaderMaterial
	assert_not_null(material, "The material of the mesh has to be a ShaderMaterial")
	if material == null:
		return
	assert_true(material.get_shader_parameter("stains") is Texture2D, "Fill Stains")
	var size: Variant = material.get_shader_parameter("size")
	# A value that nobody changed is not in the material: the shader has 2.4 x 2.1
	if size == null:
		size = Vector2(2.4, 2.1)
	assert_almost_eq(quad.size, size as Vector2, Vector2(0.01, 0.01))


func test_the_cloth_hangs_from_the_rail() -> void:
	var quad: QuadMesh = cloth.mesh as QuadMesh
	var rail: Node3D = curtain.get_node("Rail")
	assert_almost_eq(cloth.position.y + quad.size.y / 2.0, rail.position.y, 0.05)
	assert_gt(cloth.position.y - quad.size.y / 2.0, 0.0, "It goes into the floor")


func test_moves_a_hair_in_each_frame() -> void:
	curtain.set_process(false)
	var before: float = cloth.position.z
	curtain._process(0.1)
	assert_ne(cloth.position.z, before, "Without this, its shadow gets old")
	assert_almost_eq(cloth.position.z, 0.0, 0.001)


func test_the_room_has_a_curtain() -> void:
	var room: Node = (load(ROOM) as PackedScene).instantiate()
	add_child_autofree(room)
	assert_true(room.get_node_or_null("Curtain") is Curtain, "Put curtain.tscn in room.tscn")
