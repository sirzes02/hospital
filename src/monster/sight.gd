class_name Sight
extends RayCast3D
## The eyes of the monster. They see what is near, in front, and with nothing in the middle.

## How far it sees to each side, in radians.
const ANGLE: float = deg_to_rad(55.0)

## From how many meters it sees somebody with a visibility of 1.
@export var reach: float = 12.0


## The cheap questions first. The ray is only for who could be seen.
func sees(player: Player) -> bool:
	var eyes: Vector3 = player.eyes_position()
	if not covers(eyes, player.visibility()):
		return false
	target_position = to_local(eyes)
	# The ray works once in each physics frame: this asks for the answer now
	force_raycast_update()
	return get_collider() == player


## Tells if a point is near and in front. It does not look at the walls.
func covers(point: Vector3, visibility: float) -> bool:
	var way: Vector3 = to_local(point)
	return way.length() <= reach * visibility and way.angle_to(Vector3.FORWARD) <= ANGLE
