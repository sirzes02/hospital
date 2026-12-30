extends GutTest

const PLASTER: String = "res://src/world/plaster/plaster.tres"
const HOSPITAL: String = "res://src/world/hospital.tscn"

var decay: Decay


func before_each() -> void:
	decay = Decay.new()
	# A copy: the real material is shared with the other tests
	decay.material = (load(PLASTER) as ShaderMaterial).duplicate()
	decay.duration = 10.0
	add_child_autofree(decay)
	decay.set_process(false)


func test_starts_clean_and_ends_dirty() -> void:
	assert_almost_eq(decay.dirt_at(0.0), 0.0, 0.001)
	assert_almost_eq(decay.dirt_at(10.0), 1.0, 0.001)


func test_never_gets_cleaner() -> void:
	var before: float = 0.0
	for second: int in 11:
		var now: float = decay.dirt_at(second)
		assert_true(now >= before, "Cleaner at second %d" % second)
		before = now


func test_stops_when_it_is_all_dirty() -> void:
	assert_almost_eq(decay.dirt_at(500.0), 1.0, 0.001)


func test_gives_the_dirt_to_the_material() -> void:
	decay._process(10.0)
	assert_almost_eq(float(decay.material.get_shader_parameter("dirt")), 1.0, 0.001)


func test_the_plaster_has_its_streaks() -> void:
	var plaster: ShaderMaterial = load(PLASTER) as ShaderMaterial
	assert_true(
		plaster.get_shader_parameter("streaks") is Texture2D, "Fill Streaks in plaster.tres"
	)


func test_the_hospital_decays() -> void:
	var hospital: Node = (load(HOSPITAL) as PackedScene).instantiate()
	add_child_autofree(hospital)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var node: Decay = hospital.get_node_or_null("Decay") as Decay
	assert_not_null(node, "Put a Node called Decay, with decay.gd, in hospital.tscn")
	if node != null:
		assert_eq(node.material, load(PLASTER), "Drag plaster.tres to Material")
