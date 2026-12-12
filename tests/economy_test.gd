extends SceneTree

var frames := 0
var scene: Node
var coins_spawned := 0
var shields := 0
var magnets := 0
var obstacles := 0
var last_count := 0


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5:
		scene._start_run()
	if frames > 5:
		for c in scene.get_node("Obstacles").get_children():
			pass
	# count by script name once per frame using group-free approach
	if frames > 5 and frames % 30 == 0:
		var kinds := {"coin": 0, "shield": 0, "magnet": 0, "obstacle": 0}
		for c in scene.get_node("Obstacles").get_children():
			var path := ""
			if c.get_script():
				path = c.get_script().resource_path
			if path.contains("coin"):
				kinds["coin"] += 1
			elif path.contains("shield"):
				kinds["shield"] += 1
			elif path.contains("magnet"):
				kinds["magnet"] += 1
			else:
				kinds["obstacle"] += 1
		coins_spawned = maxi(coins_spawned, kinds["coin"])
		shields = maxi(shields, kinds["shield"])
		magnets = maxi(magnets, kinds["magnet"])
	if frames == 3000:
		print("at 3000 frames: score=", int(scene.score), " run_time=", snappedf(scene.run_time, 0.1), " spawns=", scene.spawn_count)
		print("peak live children: coins=", coins_spawned, " shields=", shields, " magnets=", magnets)
		print("spawn interval now=", snappedf(scene.spawn_interval, 0.01), " speed=", snappedf(scene.speed, 0.1))
		return true
	return false
