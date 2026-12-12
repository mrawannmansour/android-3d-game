extends SceneTree

var frames := 0
var scene: Node


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5:
		scene._start_run()
		var counts := {"coin": 0, "shield": 0, "magnet": 0, "obstacle": 0}
		var gap := 0
		var max_gap := 0
		for i in range(1000):
			scene.spawn_count += 1
			var kind: String = scene._roll_spawn()
			counts[kind] += 1
			if kind == "coin":
				max_gap = maxi(max_gap, gap)
				gap = 0
			else:
				gap += 1
		print("over 1000 spawns: ", counts, " coin%=", snappedf(counts["coin"] / 10.0, 0.1), " max_gap=", max_gap)
		return true
	return false
