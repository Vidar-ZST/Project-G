class_name SpriteArt
extends RefCounted
## Loads character pictures so that real art can replace placeholders by filename.
##
## A picture wider than it is tall is an animation: square frames, left to right.

const IDLE_FRAME_TIME := 0.2
const ACTION_FRAME_TIME := 0.1


static func frame_count(texture: Texture2D) -> int:
	return maxi(1, texture.get_width() / texture.get_height())


## Where the drawing touches the ground in the first frame, so art of any
## size or padding stands on the floor.
static func feet(texture: Texture2D) -> Vector2:
	var width := texture.get_width() / frame_count(texture)
	var height := texture.get_height()
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var used := image.get_region(Rect2i(0, 0, width, height)).get_used_rect()
	if used.size == Vector2i.ZERO:
		return Vector2(width / 2.0, height)
	# Only the lowest tenth counts for left and right, so a sword doesn't shift the body.
	var sole := maxi(1, used.size.y / 10)
	var low := image.get_region(Rect2i(0, used.end.y - sole, width, sole)).get_used_rect()
	return Vector2(low.position.x + low.size.x / 2.0, used.end.y)


static func load_pose(folder: String, pose: String) -> Texture2D:
	var path := "%s/%s.png" % [folder, pose]
	if not ResourceLoader.exists(path):
		path = folder + "/idle.png"
	return load(path)


## Which frame to show after this many seconds in a pose. Idle repeats.
## Every other pose plays once and stays on its last frame.
static func frame_at(pose: String, time: float, frames: int) -> int:
	if pose == "idle":
		return int(time / IDLE_FRAME_TIME) % frames
	return mini(int(time / ACTION_FRAME_TIME), frames - 1)
