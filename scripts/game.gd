extends Node3D

const OBSTACLE_SCENE := preload("res://scenes/obstacle.tscn")

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Camera3D
@onready var obstacles: Node3D = $Obstacles
@onready var score_label: Label = $UI/HUD/ScoreLabel
@onready var best_label: Label = $UI/HUD/BestLabel
@onready var game_over_panel: Control = $UI/GameOver
@onready var final_label: Label = $UI/GameOver/FinalLabel
@onready var restart_button: Button = $UI/GameOver/RestartButton

var speed := 14.0
var score := 0.0
var best := 0
var running := true
var spawn_timer := 0.0
var spawn_interval := 1.25

var touch_start := Vector2.ZERO
var touch_active := false


func _ready() -> void:
	camera.look_at(Vector3(0.0, 1.2, -6.0))
	best = int(load_best())
	game_over_panel.visible = false
	player.died.connect(_on_player_died)
	restart_button.pressed.connect(_on_restart)
	_update_labels()


func _process(delta: float) -> void:
	if not running:
		return
	speed = minf(speed + delta * 0.55, 42.0)
	score += delta * speed
	spawn_interval = maxf(1.25 - score * 0.0009, 0.55)
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = spawn_interval
		_spawn_obstacle()
	_update_labels()


func _spawn_obstacle() -> void:
	var obs := OBSTACLE_SCENE.instantiate()
	var lane := randi_range(-1, 1)
	obs.position = Vector3(lane * 2.2, 0.6, -48.0)
	obs.speed = speed
	obs.body_entered.connect(_on_obstacle_hit)
	obstacles.add_child(obs)


func _on_obstacle_hit(body: Node) -> void:
	if body == player:
		player.die()


func _on_player_died() -> void:
	running = false
	for o in obstacles.get_children():
		o.active = false
	if score > best:
		best = int(score)
		save_best(best)
	final_label.text = "Score: %d    Best: %d" % [int(score), best]
	game_over_panel.visible = true
	_update_labels()


func _on_restart() -> void:
	get_tree().reload_current_scene()


func _update_labels() -> void:
	score_label.text = "%d" % int(score)
	best_label.text = "Best %d" % best


func _unhandled_input(event: InputEvent) -> void:
	if not running:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start = event.position
			touch_active = true
		elif touch_active:
			touch_active = false
			_handle_swipe(event.position - touch_start)
	elif event is InputEventMouseButton and event.pressed:
		touch_start = event.position
		touch_active = true
	elif event is InputEventMouseButton and not event.pressed and touch_active:
		touch_active = false
		_handle_swipe(event.position - touch_start)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A:
				player.shift_lane(-1)
			KEY_RIGHT, KEY_D:
				player.shift_lane(1)
			KEY_SPACE, KEY_UP, KEY_W:
				player.jump()


func _handle_swipe(delta: Vector2) -> void:
	if delta.length() < 40.0:
		player.jump()
		return
	if absf(delta.x) > absf(delta.y):
		player.shift_lane(-1 if delta.x < 0.0 else 1)
	else:
		if delta.y < 0.0:
			player.jump()
		else:
			player.shift_lane(-1 if delta.x < 0.0 else 1)


func save_best(value: int) -> void:
	var f := FileAccess.open("user://save.cfg", FileAccess.WRITE)
	if f:
		f.store_line(str(value))


func load_best() -> int:
	if not FileAccess.file_exists("user://save.cfg"):
		return 0
	var f := FileAccess.open("user://save.cfg", FileAccess.READ)
	if f == null:
		return 0
	return int(f.get_line())
