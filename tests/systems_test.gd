extends SceneTree

var frames := 0
var scene: Node


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 10:
		scene._start_run()
	if frames == 30:
		scene.score = 505.0
	if frames == 40:
		print("sector=", scene.sector, " sector_label=", scene.get_node("UI/HUD/SectorLabel").text)
		scene._spawn_magnet()
	if frames == 70:
		scene._on_magnet_picked(scene.player, null)
		print("magnet_time=", scene.magnet_time)
	if frames == 90:
		scene.score = 620.0
		scene.coins = 7
		scene.combo = 3
		scene.player.die()
	if frames == 260:
		print("summary='", scene.get_node("UI/GameOver/FinalLabel").text.replace("\n", " | "), "'")
		print("panel=", scene.get_node("UI/GameOver").visible, " unlocked=", scene.unlocked)
		return true
	return false
