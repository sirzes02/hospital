extends GutTest

const PLACE: Vector3 = Vector3(1.0, 0.0, 2.0)

var mind: Mind


func before_each() -> void:
	mind = Mind.new()


func test_starts_on_patrol_and_stays_there() -> void:
	mind.think(100.0, true)
	assert_eq(mind.state, Mind.State.PATROL)


func test_one_noise_only_makes_it_listen() -> void:
	mind.hear(PLACE)
	assert_eq(mind.state, Mind.State.LISTEN)
	assert_eq(mind.clue, PLACE)


func test_who_stops_in_time_is_safe() -> void:
	mind.hear(PLACE)
	mind.think(Mind.DOUBT_TIME * 0.5, false)
	mind.hear(PLACE)
	assert_eq(mind.state, Mind.State.LISTEN)
	mind.think(Mind.LISTEN_TIME, false)
	assert_eq(mind.state, Mind.State.PATROL)


func test_chases_who_keeps_making_noise() -> void:
	_start_a_chase()
	assert_eq(mind.state, Mind.State.CHASE)


func test_a_chase_goes_to_the_last_noise() -> void:
	_start_a_chase()
	mind.hear(PLACE * 3.0)
	assert_eq(mind.state, Mind.State.CHASE)
	assert_eq(mind.clue, PLACE * 3.0)


func test_searches_when_it_arrives_and_then_it_forgets() -> void:
	_start_a_chase()
	mind.think(100.0, false)
	assert_eq(mind.state, Mind.State.CHASE, "It has not arrived")
	mind.think(0.1, true)
	assert_eq(mind.state, Mind.State.SEARCH)
	mind.think(Mind.SEARCH_TIME, true)
	assert_eq(mind.state, Mind.State.PATROL)


func test_a_noise_in_a_search_is_enough_to_chase() -> void:
	_start_a_chase()
	mind.think(0.1, true)
	mind.hear(PLACE)
	assert_eq(mind.state, Mind.State.CHASE)


func test_tells_every_change() -> void:
	watch_signals(mind)
	_start_a_chase()
	assert_signal_emit_count(mind, "state_changed", 2)


func _start_a_chase() -> void:
	mind.hear(PLACE)
	mind.think(Mind.DOUBT_TIME, false)
	mind.hear(PLACE)


func test_who_it_sees_is_chased_at_once() -> void:
	watch_signals(mind)
	mind.see(PLACE)
	mind.see(PLACE * 2.0)
	assert_eq(mind.state, Mind.State.CHASE)
	assert_eq(mind.clue, PLACE * 2.0)
	assert_signal_emit_count(mind, "state_changed", 1)
