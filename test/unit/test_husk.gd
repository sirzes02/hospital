extends GutTest

const HUSK_SCENE: String = "res://src/monster/husk.tscn"
const MONSTER_SCENE: String = "res://src/monster/monster.tscn"
const SKELETON: String = "Armature/GeneralSkeleton"

var husk: Husk
var tree: AnimationTree


func before_each() -> void:
	husk = (load(HUSK_SCENE) as PackedScene).instantiate()
	add_child_autofree(husk)
	tree = husk.get_node("AnimationTree")


func test_both_skeletons_use_the_same_names() -> void:
	var skeleton: Skeleton3D = husk.get_node_or_null(SKELETON)
	assert_not_null(skeleton, "Give a BoneMap to the skeleton of zombie.glb")
	if skeleton == null:
		return
	for bone: String in ["Hips", "Spine", "Head", "LeftUpperArm", "RightFoot"]:
		assert_ne(skeleton.find_bone(bone), -1, bone)
	var idle: Animation = (husk.get_node("AnimationPlayer") as AnimationPlayer).get_animation(
		"moves/Idle"
	)
	assert_ne(
		idle.find_track(^"%GeneralSkeleton:LeftUpperArm", Animation.TYPE_ROTATION_3D),
		-1,
		"Give a BoneMap to the skeleton of moves.glb"
	)


func test_the_animations_never_end() -> void:
	var player: AnimationPlayer = husk.get_node("AnimationPlayer")
	for animation: String in ["walk", "moves/Idle"]:
		assert_eq(player.get_animation(animation).loop_mode, Animation.LOOP_LINEAR, animation)


func test_the_arms_hang_when_it_stands_still() -> void:
	var skeleton: Skeleton3D = husk.get_node(SKELETON)
	await wait_process_frames(5)
	for side: String in ["Left", "Right"]:
		var hand: Vector3 = skeleton.get_bone_global_pose(skeleton.find_bone(side + "Hand")).origin
		var arm: Vector3 = (
			skeleton.get_bone_global_pose(skeleton.find_bone(side + "UpperArm")).origin
		)
		assert_gt(arm.y - hand.y, 0.35, "Turn on Fix Silhouette in both files")


func test_still_it_does_not_walk() -> void:
	husk.walk(0.0, 1.0)
	assert_eq(float(tree.get("parameters/Walking/blend_amount")), 0.0)


func test_the_legs_follow_the_speed() -> void:
	husk.walk(Husk.WALK_PACE, 10.0)
	assert_almost_eq(float(tree.get("parameters/Walking/blend_amount")), 1.0, 0.001)
	assert_almost_eq(float(tree.get("parameters/Pace/scale")), 1.0, 0.001)
	husk.walk(Husk.WALK_PACE * 2.0, 10.0)
	assert_almost_eq(float(tree.get("parameters/Pace/scale")), 2.0, 0.001)


func test_changes_of_speed_are_smooth() -> void:
	husk.walk(2.0, 0.1)
	assert_almost_eq(float(tree.get("parameters/Pace/scale")) * Husk.WALK_PACE, 0.4, 0.001)


func test_the_eyes_go_with_the_head() -> void:
	var head: BoneAttachment3D = husk.get_node(SKELETON + "/Head")
	assert_eq(head.bone_name, "Head")
	assert_not_null(head.get_node_or_null("LeftEye"))
	assert_not_null(head.get_node_or_null("RightEye"))


func test_looks_where_the_monster_goes() -> void:
	var monster: Monster = (load(MONSTER_SCENE) as PackedScene).instantiate()
	add_child_autofree(monster)
	monster.set_physics_process(false)
	await wait_process_frames(3)
	var eye: Node3D = monster.get_node("Husk/" + SKELETON + "/Head/LeftEye")
	assert_lt(monster.to_local(eye.global_position).z, 0.0, "Turn Husk 180 degrees")
