extends GutTest

const LENS_SCENE: String = "res://src/player/lens/lens.tscn"
const PLAYER_SCENE: String = "res://src/player/player.tscn"

var lens: Lens
var screen: ColorRect


func before_each() -> void:
	lens = (load(LENS_SCENE) as PackedScene).instantiate() as Lens
	add_child_autofree(lens)
	screen = lens.get_node("Screen")


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_covers_all_the_screen() -> void:
	await wait_process_frames(2)
	assert_eq(screen.size, screen.get_viewport_rect().size, "Anchors Preset: Full Rect")


func test_does_not_stop_the_mouse() -> void:
	assert_eq(screen.mouse_filter, Control.MOUSE_FILTER_IGNORE)


func test_there_is_more_fear_with_less_battery() -> void:
	assert_almost_eq(lens.fear_at(1.0), 0.0, 0.001)
	assert_almost_eq(lens.fear_at(Lens.CALM_CHARGE), 0.0, 0.001)
	assert_between(lens.fear_at(Lens.CALM_CHARGE / 2.0), 0.3, 0.7)
	assert_almost_eq(lens.fear_at(0.0), 1.0, 0.001)


func test_the_hud_is_drawn_over_it() -> void:
	var player: Player = _new_player()
	var hud: Hud = player.get_node("Hud")
	var its_lens: Lens = player.get_node_or_null("Lens") as Lens
	assert_not_null(its_lens, "Put lens.tscn inside player.tscn")
	if its_lens != null:
		assert_lt(its_lens.layer, hud.layer, "Layer of Lens has to be 0")


func test_the_flashlight_of_the_player_is_connected() -> void:
	var player: Player = _new_player()
	var its_screen: ColorRect = player.get_node_or_null("Lens/Screen")
	assert_not_null(its_screen, "Put lens.tscn inside player.tscn")
	if its_screen == null:
		return
	(player.get_node("Head/Flashlight") as Flashlight).charge = 0.0
	var fear: Variant = (its_screen.material as ShaderMaterial).get_shader_parameter("fear")
	assert_eq(fear, 1.0, "Connect charge_changed to show_charge of Lens")


func _new_player() -> Player:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	return player
