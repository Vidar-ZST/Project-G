extends Node
## Plays a sound from the audio folder by name: Sfx.play("hit").


func play(sound: String, pitch := 1.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = load("res://audio/%s.wav" % sound)
	player.pitch_scale = pitch
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
