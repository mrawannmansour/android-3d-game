extends Node3D

const COUNT := 40
const SPAN := 70.0

var dashes: Array[MeshInstance3D] = []
var speed := 14.0


func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.14, 0.02, 1.8)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.6, 0.72, 1)
	mat.emission_enabled = true
	mat.emission = Color(0.12, 0.15, 0.22, 1)
	mesh.material = mat
	for i in COUNT:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.position = Vector3(randf_range(-3.1, 3.1), 0.02, randf_range(-SPAN, 10.0))
		add_child(m)
		dashes.append(m)


func _process(delta: float) -> void:
	var parent := get_parent()
	if parent:
		var s = parent.get("speed")
		if s != null:
			speed = float(s)
	for m in dashes:
		m.position.z += speed * delta
		if m.position.z > 12.0:
			m.position.z -= SPAN
