extends SceneTree

var frames := 0
var scene: Node


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 15:
		scene._start_run()
	if frames == 40:
		scene.score = 120.0
		scene.coins = 4
		scene.player.die()
	if frames == 220:
		print("panel=", scene.get_node("UI/GameOver").visible, " new_best=", scene.get_node("UI/GameOver/NewBestLabel").visible)
		print("final='", scene.get_node("UI/GameOver/FinalLabel").text.replace("\n", " | "), "'")
		return true
	return false
