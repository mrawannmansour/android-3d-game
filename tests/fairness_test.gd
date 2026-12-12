extends SceneTree

var frames := 0
var scene: Node
var violations := 0
var checks := 0


func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5:
		scene._start_run()
		scene.score = 400.0
		# simulate many obstacle spawns and check pickups never land in a blocked lane
		for i in range(400):
			scene.spawn_count += 1
			var kind: String = scene._roll_spawn()
			if kind == "obstacle":
				scene._spawn_obstacle()
				continue
			var lane: int = scene._free_lane()
			checks += 1
			if scene.run_time - scene.blocked_at < 0.8 and scene.blocked_lanes.has(lane):
				violations += 1
		print("fairness: checks=", checks, " violations=", violations, " double_spawn_used=", scene.blocked_lanes.size())
		return true
	return false
