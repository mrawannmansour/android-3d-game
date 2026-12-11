extends Area3D

var speed := 16.0
var active := true

func set_low() -> void:
	var col := get_node("CollisionShape3D") as CollisionShape3D
	var mesh := get_node("MeshInstance3D") as MeshInstance3D
	var shape := col.shape.duplicate() as BoxShape3D
	shape.size = Vector3(1.8, 0.5, 1.8)
	col.shape = shape
	col.position = Vector3(0, -0.35, 0)
	var bm := BoxMesh.new()
	bm.size = Vector3(1.8, 0.5, 1.8)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.62, 0.2, 1)
	mat.roughness = 0.6
	bm.material = mat
	mesh.mesh = bm
	mesh.position = Vector3(0, -0.35, 0)


func _process(delta: float) -> void:
	if not active:
		return
	position.z += speed * delta
	if position.z > 14.0:
		queue_free()
