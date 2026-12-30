extends GutTest

const HUD_SCENE: String = "res://src/ui/hud.tscn"
const PLAYER_SCENE: String = "res://src/player/player.tscn"


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_starts_with_a_full_battery() -> void:
	var battery: ProgressBar = _new_hud().get_node("Margin/Battery")
	assert_eq(battery.max_value, 1.0)
	assert_eq(battery.value, 1.0)


func test_shows_the_charge() -> void:
	var hud: Hud = _new_hud()
	hud.show_charge(0.654)
	var battery: ProgressBar = hud.get_node("Margin/Battery")
	assert_almost_eq(battery.value, 0.654, 0.002, "Is Step 0.001?")


func test_turns_red_only_while_the_battery_is_low() -> void:
	var hud: Hud = _new_hud()
	var battery: ProgressBar = hud.get_node("Margin/Battery")
	hud.show_charge(Hud.LOW_CHARGE + 0.01)
	assert_eq(battery.modulate, Color.WHITE)
	hud.show_charge(Hud.LOW_CHARGE)
	assert_eq(battery.modulate, Hud.LOW_COLOR)
	hud.show_charge(1.0)
	assert_eq(battery.modulate, Color.WHITE)


func test_the_flashlight_of_the_player_is_connected() -> void:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	var hud: Hud = player.get_node_or_null("Hud")
	assert_not_null(hud, "Put hud.tscn inside player.tscn")
	if hud == null:
		return
	var flashlight: Flashlight = player.get_node("Head/Flashlight")
	flashlight.charge = 0.5
	var battery: ProgressBar = hud.get_node("Margin/Battery")
	assert_almost_eq(battery.value, 0.5, 0.002, "Connect charge_changed to show_charge")


func _new_hud() -> Hud:
	var hud: Hud = (load(HUD_SCENE) as PackedScene).instantiate()
	add_child_autofree(hud)
	return hud
