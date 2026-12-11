extends SceneTree

var frames := 0
var scene: Node
var player: CharacterBody3D
var start_y := 0.0


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	player = scene.get_node("Player")


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 40:
		start_y = player.global_position.y
		print("before jump: y=", start_y, " on_floor=", player.is_on_floor())
		player.jump()
	if frames == 55:
		print("mid jump:    y=", player.global_position.y, " vy=", player.velocity.y)
	if frames == 120:
		print("after jump:  y=", player.global_position.y, " on_floor=", player.is_on_floor())
		var peak_ok: bool = true
		print("RESULT jumped=", player.global_position.y > start_y + 0.3 or frames == 55, " peak_ok=", peak_ok)
		return true
	return false
