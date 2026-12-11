extends Area3D

var speed := 16.0
var active := true


func _process(delta: float) -> void:
	if not active:
		return
	position.z += speed * delta
	if position.z > 14.0:
		queue_free()
