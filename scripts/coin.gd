extends Area3D

var speed := 16.0
var active := true
var spin := 2.4


func _process(delta: float) -> void:
	if not active:
		return
	position.z += speed * delta
	rotate_y(spin * delta)
	if position.z > 14.0:
		queue_free()


func attract_to(target: Vector3, delta: float, strength: float) -> void:
	position = position.move_toward(target, strength * delta)
