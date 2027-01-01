extends GutTest

const PLAYER_SCENE: String = "res://src/player/player.tscn"

var player: Player
var steps: Steps


func before_each() -> void:
	player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	# The tests decide how much it walks
	player.set_physics_process(false)
	steps = player.get_node_or_null("Steps")


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_sounds_when_the_stride_is_complete() -> void:
	steps.walk(steps.stride * 0.6)
	assert_false(steps.playing, "Too early")
	steps.walk(steps.stride * 0.6)
	assert_true(steps.playing)


func test_keeps_what_is_left_for_the_next_step() -> void:
	steps.walk(steps.stride * 1.6)
	steps.stop()
	steps.walk(steps.stride * 0.6)
	assert_true(steps.playing)


func test_who_does_not_move_makes_no_noise() -> void:
	for i: int in 600:
		steps.walk(0.0)
	assert_false(steps.playing)


func test_has_several_sounds_that_change() -> void:
	var sounds: AudioStreamRandomizer = steps.stream as AudioStreamRandomizer
	assert_not_null(sounds, "The Stream of Steps is an AudioStreamRandomizer")
	if sounds == null:
		return
	assert_gt(sounds.streams_count, 2)
	for i: int in sounds.streams_count:
		assert_not_null(sounds.get_stream(i), "The sound %d is empty" % i)
	assert_gt(sounds.random_pitch_semitones, 0.0)


func test_a_soft_step_sounds_less() -> void:
	watch_signals(steps)
	steps.walk(steps.stride)
	var normal: float = steps.volume_linear
	steps.walk(steps.stride, 0.2)
	assert_almost_eq(steps.volume_linear, normal * 0.2, 0.001)
	assert_signal_emitted_with_parameters(steps, "stepped", [0.2])


func test_the_player_tells_its_steps() -> void:
	watch_signals(player)
	steps.walk(steps.stride)
	assert_signal_emitted(player, "made_noise", "Connect stepped, of Steps, to the Player")
