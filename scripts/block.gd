extends Node3D

@export var particles: CPUParticles3D

func _process(delta) -> void:
	position += Vector3.BACK * delta * 5

	if position.z >= 0:
		print("done" + str(Time.get_ticks_msec()))
		queue_free()

func on_hit(_area: Area3D) -> void:
	$Arrow.scale *= 0.25
	particles.emitting = true
	global.score += 1.0
