extends GutTest

var flashlight: Flashlight


func before_each() -> void:
	flashlight = Flashlight.new()
	flashlight.battery_life = 10.0
	add_child_autofree(flashlight)
	# The tests decide how much time goes by
	flashlight.set_process(false)


func test_starts_off_with_a_full_battery() -> void:
	assert_false(flashlight.visible)
	assert_eq(flashlight.charge, 1.0)


func test_toggle_turns_it_on_and_off() -> void:
	flashlight.toggle()
	assert_true(flashlight.visible)
	flashlight.toggle()
	assert_false(flashlight.visible)


func test_uses_the_battery_while_it_is_on() -> void:
	flashlight.toggle()
	flashlight.drain(4.0)
	assert_almost_eq(flashlight.charge, 0.6, 0.0001)


func test_does_not_use_the_battery_while_it_is_off() -> void:
	flashlight.drain(4.0)
	assert_eq(flashlight.charge, 1.0)


func test_turns_off_when_the_battery_runs_out() -> void:
	flashlight.toggle()
	flashlight.drain(11.0)
	assert_eq(flashlight.charge, 0.0)
	assert_false(flashlight.visible)


func test_does_not_turn_on_without_battery() -> void:
	flashlight.toggle()
	flashlight.drain(11.0)
	flashlight.toggle()
	assert_false(flashlight.visible)


func test_says_when_the_battery_changes() -> void:
	watch_signals(flashlight)
	flashlight.toggle()
	flashlight.drain(5.0)
	assert_signal_emitted_with_parameters(flashlight, "charge_changed", [0.5])


func test_says_nothing_while_it_is_off() -> void:
	watch_signals(flashlight)
	flashlight.drain(5.0)
	assert_signal_not_emitted(flashlight, "charge_changed")


func test_the_battery_stays_between_empty_and_full() -> void:
	flashlight.charge = 3.0
	assert_eq(flashlight.charge, 1.0)
	flashlight.charge = -3.0
	assert_eq(flashlight.charge, 0.0)
