extends SceneTree

var frames := 0
var scene: Node


func _initialize() -> void:
	var f := FileAccess.open("user://save.cfg", FileAccess.WRITE)
	if f:
		f.store_line("420")
		f.store_line("160")
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 20:
		print("loaded best=", scene.best, " total_coins=", scene.total_coins, " unlocked=", scene.unlocked)
		print("menu_sub='", scene.get_node("UI/StartScreen/Sub").text.replace("\n", " | "), "'")
		scene._start_run()
		scene.score = 900.0
		scene.coins = 3
		scene.player.die()
	if frames == 300:
		print("after run: best=", scene.best, " total_coins=", scene.total_coins, " unlocked=", scene.unlocked)
		var g := FileAccess.open("user://save.cfg", FileAccess.READ)
		if g:
			print("saved: line1=", g.get_line(), " line2=", g.get_line())
		return true
	return false
