extends SceneTree

var frames := 0
var scene: Node


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 20:
		print("menu visible=", scene.get_node("UI/StartScreen").visible, " running=", scene.running, " in_menu=", scene.in_menu)
		scene._start_run()
	if frames == 25:
		print("after start: running=", scene.running, " in_menu=", scene.in_menu, " start_visible=", scene.get_node("UI/StartScreen").visible)
	if frames == 200:
		print("obstacles spawned=", scene.get_node("Obstacles").get_child_count(), " score=", int(scene.score))
		return true
	return false
