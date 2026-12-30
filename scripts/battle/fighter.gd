class_name Fighter
extends Node2D
## One character on the battlefield: picture, movement and small effects.
## position is the spot on the floor where the feet are.

const FLASH := """
shader_type canvas_item;
uniform vec4 tint : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform float grey = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.3, 0.59, 0.11)) * 0.85;
	c.rgb = mix(mix(c.rgb, vec3(g), grey), tint.rgb, amount);
	COLOR = c * vec4(1.0, 1.0, 1.0, COLOR.a);
}
"""

var who: Combatant
var home := Vector2.ZERO
## While false, the fighter wanders around home. While true, the battle moves it.
var acting := false
var facing := 1.0
var height := 128.0

var _sprite := Sprite2D.new()
var _bubble := Label.new()
var _folder := ""
var _pose := ""
var _clock := randf() * 10.0
var _material := ShaderMaterial.new()
var _move: Tween
var _bubble_id := 0


func setup(combatant: Combatant, spot: Vector2) -> void:
	who = combatant
	home = spot
	position = spot
	facing = 1.0 if who.is_party else -1.0
	_folder = "res://art/%s/%s" % ["characters" if who.is_party else "enemies", who.id]
	var shader := Shader.new()
	shader.code = FLASH
	_material.shader = shader
	# Tweens can only animate values that have been set once.
	_material.set_shader_parameter("amount", 0.0)
	_material.set_shader_parameter("grey", 0.0)
	_sprite.material = _material
	_sprite.centered = false
	add_child(_sprite)
	pose("idle")
	height = -_sprite.offset.y - _sprite.texture.get_image().get_used_rect().position.y

	var box := StyleBoxFlat.new()
	box.bg_color = Color("f4ecdc")
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	_bubble.add_theme_stylebox_override("normal", box)
	_bubble.add_theme_color_override("font_color", Color("2a1c38"))
	_bubble.add_theme_font_size_override("font_size", 12)
	_bubble.visible = false
	_bubble.z_index = 50
	add_child(_bubble)


func pose(new_pose: String) -> void:
	if _pose == new_pose:
		if new_pose != "idle":
			_clock = 0.0           # a second attack swings again
		return
	_pose = new_pose
	var texture := SpriteArt.load_pose(_folder, new_pose)
	_sprite.texture = texture
	_sprite.hframes = SpriteArt.frame_count(texture)
	_sprite.frame = 0
	_sprite.offset = -SpriteArt.feet(texture)
	_clock = 0.0 if new_pose != "idle" else randf() * 10.0


func _process(delta: float) -> void:
	_clock += delta
	_sprite.frame = SpriteArt.frame_at(_pose, _clock, _sprite.hframes)
	if not who.alive():
		return
	_sprite.position.y = -who.data.get("hover", 0)
	if who.data.has("hover") and not who.down:
		_sprite.position.y += sin(_clock * 2.0) * 4.0
	if not acting and not who.down:
		# Slow circling, so nobody ever stands still.
		var drift := Vector2(sin(_clock * 0.7 + home.y) * 15.0, sin(_clock * 0.47 + home.x) * 5.0)
		position = position.lerp(home + drift, 1.0 - exp(-5.0 * delta))
	var lying := 0.3 * facing * -1.0 if who.down else 0.0
	_sprite.rotation = lerp_angle(_sprite.rotation, lying, 1.0 - exp(-14.0 * delta))
	queue_redraw()


func _draw() -> void:
	var wide := 34.0 if who.alive() else 48.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, wide, Color(0.05, 0.02, 0.1, 0.45))
	draw_set_transform(Vector2.ZERO)


func chest() -> Vector2:
	return position + Vector2(0, -height * 0.55 - who.data.get("hover", 0))


func dash_to(spot: Vector2, time: float) -> void:
	acting = true
	if _move:
		_move.kill()
	_move = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_move.tween_property(self, "position", spot, time)
	for i in 4:
		get_tree().create_timer(time * i * 0.12).timeout.connect(_leave_ghost)
	await _move.finished


func _leave_ghost() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = _sprite.texture
	ghost.hframes = _sprite.hframes
	ghost.frame = _sprite.frame
	ghost.centered = false
	ghost.offset = _sprite.offset
	ghost.position = position + _sprite.position
	ghost.modulate = Color(who.data["color"], 0.45)
	get_parent().add_child(ghost)
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.3)
	fade.tween_callback(ghost.queue_free)


## Lets the fighter drift back to its place.
func release() -> void:
	acting = false
	pose("idle")


func flash(color: Color, time := 0.18) -> void:
	_material.set_shader_parameter("tint", color)
	_material.set_shader_parameter("amount", 0.85)
	create_tween().tween_property(_material, "shader_parameter/amount", 0.0, time)


func flinch(distance := 14.0) -> void:
	pose("hurt")
	var spot := position
	var knock := create_tween()
	knock.tween_property(_sprite, "position:x", -facing * distance, 0.05)
	knock.tween_property(_sprite, "position:x", 0.0, 0.25)
	await get_tree().create_timer(0.35).timeout
	if who.alive() and _pose == "hurt" and not who.down:
		pose("idle")
		if not acting:
			position = spot


func die() -> void:
	acting = true
	hush()
	pose("hurt")
	var fall := create_tween().set_parallel()
	if who.is_party:
		# The body stays where it fell for the rest of the fight.
		if ResourceLoader.exists(_folder + "/dead.png"):
			pose("dead")
		else:
			fall.tween_property(_sprite, "rotation", PI / 2.0 * facing, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		fall.tween_property(_material, "shader_parameter/grey", 1.0, 1.0)
		z_index = -1
	else:
		_material.set_shader_parameter("tint", who.data["color"])
		fall.tween_property(_material, "shader_parameter/amount", 1.0, 0.4)
		fall.tween_property(self, "modulate:a", 0.0, 0.6)
		fall.tween_property(_sprite, "scale", Vector2(1.15, 0.6), 0.6)
	await fall.finished


func say(text: String, time := 3.0) -> void:
	_bubble_id += 1
	var mine := _bubble_id
	_bubble.text = text
	_bubble.reset_size()
	_bubble.visible = true
	await get_tree().process_frame
	var x := clampf(position.x - _bubble.size.x / 2.0, 8.0, 952.0 - _bubble.size.x)
	_bubble.position = Vector2(x - position.x, -height - 38.0)
	await get_tree().create_timer(time).timeout
	if mine == _bubble_id:
		_bubble.visible = false


## Where the speech bubble is on screen. Empty while nothing is being said.
func bubble_area() -> Rect2:
	return Rect2(position + _bubble.position, _bubble.size) if _bubble.visible else Rect2()


func hush() -> void:
	_bubble_id += 1
	_bubble.visible = false
