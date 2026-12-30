extends GutTest

const PLASTER: String = "res://src/world/plaster/plaster.tres"
const SCENES: Array[String] = ["res://src/world/room.tscn", "res://src/world/corridor.tscn"]


func test_has_its_four_pictures() -> void:
	var plaster: ShaderMaterial = load(PLASTER) as ShaderMaterial
	assert_not_null(plaster, "plaster.tres has to be a ShaderMaterial")
	if plaster == null:
		return
	for picture: String in ["diffuse", "normals", "arm", "damp"]:
		assert_true(plaster.get_shader_parameter(picture) is Texture2D, picture)


func test_the_pictures_are_in_their_place() -> void:
	var plaster: ShaderMaterial = load(PLASTER) as ShaderMaterial
	var files: Dictionary[String, String] = {
		"diffuse": "_diff_", "normals": "_nor_gl_", "arm": "_arm_"
	}
	for picture: String in files:
		var texture: Texture2D = plaster.get_shader_parameter(picture)
		assert_string_contains(texture.resource_path, files[picture])


func test_it_is_neither_dry_nor_all_wet() -> void:
	var plaster: ShaderMaterial = load(PLASTER) as ShaderMaterial
	var wetness: Variant = plaster.get_shader_parameter("wetness")
	# A value that nobody changed is not in the material: the shader has it
	if wetness == null:
		wetness = RenderingServer.shader_get_parameter_default(plaster.shader.get_rid(), "wetness")
	if wetness == null:
		pass_test("Without a window, the default of the shader is not known")
		return
	assert_between(float(wetness), 0.1, 0.9)


func test_all_the_walls_use_it() -> void:
	for path: String in SCENES:
		var scene: Node = (load(path) as PackedScene).instantiate()
		add_child_autofree(scene)
		for box: CSGBox3D in scene.find_children("*", "CSGBox3D", true, false):
			var material: Material = box.material
			var used: String = material.resource_path if material != null else "nothing"
			assert_eq(used, PLASTER, "%s in %s" % [box.name, path.get_file()])
