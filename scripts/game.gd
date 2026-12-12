extends Node3D

const OBSTACLE_SCENE := preload("res://scenes/obstacle.tscn")
const COIN_SCENE := preload("res://scenes/coin.tscn")
const SHIELD_SCENE := preload("res://scenes/shield.tscn")
const SFX_JUMP := preload("res://assets/sfx/jump.wav")
const SFX_COIN := preload("res://assets/sfx/coin.wav")
const SFX_HIT := preload("res://assets/sfx/hit.wav")

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Camera3D
@onready var obstacles: Node3D = $Obstacles
@onready var score_label: Label = $UI/HUD/ScoreLabel
@onready var best_label: Label = $UI/HUD/BestLabel
@onready var game_over_panel: Control = $UI/GameOver
@onready var final_label: Label = $UI/GameOver/FinalLabel
@onready var restart_button: Button = $UI/GameOver/RestartButton
@onready var start_screen: Control = $UI/StartScreen
@onready var start_sub: Label = $UI/StartScreen/Sub
@onready var flash_label: Label = $UI/HUD/FlashLabel
@onready var new_best_label: Label = $UI/GameOver/NewBestLabel
@onready var world_env: WorldEnvironment = $WorldEnvironment

var speed := 14.0
var score := 0.0
var best := 0
var coins := 0
var total_coins := 0
var combo := 1
var coins_since_hit := 0
var paused_for_focus := false
var next_milestone := 100.0
var running := false
var in_menu := true
var spawn_timer := 0.0
var spawn_interval := 1.25
var spawn_count := 0
var last_obstacle_lane := 0
var last_obstacle_at := -10.0
var run_time := 0.0

var touch_start := Vector2.ZERO
var touch_active := false
var camera_base := Vector3.ZERO
var shake := 0.0

var input_label: Label
var last_input := "none"

var sfx_jump: AudioStreamPlayer
var sfx_coin: AudioStreamPlayer
var sfx_hit: AudioStreamPlayer


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and running:
		paused_for_focus = true
		get_tree().paused = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and paused_for_focus:
		paused_for_focus = false
		get_tree().paused = false


func _ready() -> void:
	camera.look_at(Vector3(0.0, 1.2, -6.0))
	camera_base = camera.position
	sfx_jump = _make_player(SFX_JUMP)
	sfx_coin = _make_player(SFX_COIN)
	sfx_hit = _make_player(SFX_HIT)
	input_label = Label.new()
	input_label.position = Vector2(28.0, 656.0)
	input_label.add_theme_font_size_override("font_size", 22)
	input_label.text = "input: none"
	$UI/HUD.add_child(input_label)
	best = int(load_best())
	total_coins = int(load_total_coins())
	game_over_panel.visible = false
	start_screen.visible = true
	if new_best_label:
		new_best_label.visible = false
	score_label.visible = false
	best_label.visible = false
	player.died.connect(_on_player_died)
	restart_button.pressed.connect(_on_restart)
	_update_labels()


func _make_player(stream: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	return p


func _process(delta: float) -> void:
	if shake > 0.01:
		shake = maxf(shake - delta * 2.4, 0.0)
		camera.position = camera_base + Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * shake * 0.35
	else:
		camera.position = camera_base
	if not running:
		return
	run_time += delta
	speed = minf(14.0 + run_time * 0.5, 38.0)
	if world_env and world_env.environment:
		world_env.environment.fog_density = lerpf(0.008, 0.024, clampf((speed - 14.0) / 24.0, 0.0, 1.0))
	score += delta * speed
	if score >= next_milestone:
		next_milestone += 100.0
		_flash("%d!" % int(next_milestone - 100.0))
	spawn_interval = maxf(1.25 - score * 0.0009, 0.55)
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = spawn_interval
		spawn_count += 1
		if spawn_count % 7 == 0:
			_spawn_shield()
		elif spawn_count % 3 == 0:
			_spawn_coin()
		else:
			_spawn_obstacle()
	_update_labels()


func _free_lane() -> int:
	# Never drop a pickup into the lane an obstacle just came from.
	var lane := randi_range(-1, 1)
	if run_time - last_obstacle_at < 0.8 and lane == last_obstacle_lane:
		lane = lane + 1 if lane < 1 else lane - 1
	return lane


func _spawn_obstacle() -> void:
	var obs := OBSTACLE_SCENE.instantiate()
	var lane := randi_range(-1, 1)
	last_obstacle_lane = lane
	last_obstacle_at = run_time
	obs.position = Vector3(lane * 2.2, 0.6, -48.0)
	obs.speed = speed
	obs.body_entered.connect(_on_obstacle_hit)
	obstacles.add_child(obs)
	if randf() < 0.3:
		obs.set_low()


func _spawn_coin() -> void:
	var coin := COIN_SCENE.instantiate()
	var lane := _free_lane()
	coin.position = Vector3(lane * 2.2, 1.0, -48.0)
	coin.speed = speed
	coin.body_entered.connect(_on_coin_picked.bind(coin))
	obstacles.add_child(coin)


func _spawn_shield() -> void:
	var s := SHIELD_SCENE.instantiate()
	s.position = Vector3(_free_lane() * 2.2, 1.1, -48.0)
	s.speed = speed
	s.body_entered.connect(_on_shield_picked.bind(s))
	obstacles.add_child(s)


func _on_shield_picked(body: Node, node: Node) -> void:
	if body != player:
		return
	player.grant_shield()
	sfx_coin.play()
	if node:
		node.active = false
		node.queue_free()
	_update_labels()


func _on_coin_picked(body: Node, coin: Node) -> void:
	if body != player:
		return
	coins += 1
	coins_since_hit += 1
	combo = clampi(1 + coins_since_hit / 5, 1, 3)
	score += 10.0 * combo
	sfx_coin.play()
	if coin:
		coin.active = false
		coin.queue_free()
	_update_labels()


func _on_obstacle_hit(body: Node) -> void:
	if body != player:
		return
	if player.invuln > 0.0:
		return
	if player.absorb_hit():
		shake = 0.5
		sfx_hit.play()
		Input.vibrate_handheld(90)
		_update_labels()
		return
	player.die()


func _on_player_died() -> void:
	running = false
	for o in obstacles.get_children():
		o.active = false
	sfx_hit.play()
	Input.vibrate_handheld(180)
	shake = 1.0
	combo = 1
	coins_since_hit = 0
	if score > best:
		best = int(score)
	total_coins += coins
	save_progress(best, total_coins)
	var is_best := int(score) >= best and int(score) > 0
	final_label.text = "Score %d    Best %d\nCoins %d    Total %d" % [int(score), best, coins, total_coins]
	if new_best_label:
		new_best_label.visible = is_best
	var tween := create_tween()
	tween.tween_property(player, "scale", Vector3(1.5, 0.3, 1.5), 0.22)
	tween.parallel().tween_property(player, "rotation", Vector3(0.0, 0.0, 0.7), 0.22)
	tween.tween_interval(0.4)
	tween.tween_callback(func() -> void: game_over_panel.visible = true)
	_update_labels()


func _on_restart() -> void:
	get_tree().reload_current_scene()


func _flash(text: String) -> void:
	flash_label.text = text
	flash_label.modulate = Color(1, 1, 1, 1)
	var t := create_tween()
	t.tween_property(flash_label, "modulate:a", 0.0, 0.7)


func _start_run() -> void:
	in_menu = false
	running = true
	start_screen.visible = false
	score_label.visible = true
	best_label.visible = true
	score = 0.0
	coins = 0
	run_time = 0.0
	speed = 14.0
	spawn_timer = 0.0
	spawn_count = 0
	next_milestone = 100.0
	_update_labels()


func _update_labels() -> void:
	score_label.text = "%d" % int(score)
	var shield_text := "  SHIELD" if player.has_shield else ""
	var combo_text := "  x%d" % combo if combo > 1 else ""
	best_label.text = "Best %d  Coins %d%s%s" % [best, coins + total_coins, shield_text, combo_text]
	if start_sub:
		start_sub.text = "Best %d   Coins %d" % [best, total_coins]


func _input(event: InputEvent) -> void:
	if in_menu:
		if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed and not event.echo):
			_set_input("start")
			_start_run()
		return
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
				_do_lane(-1)
			KEY_RIGHT, KEY_D:
				_do_lane(1)
			KEY_SPACE, KEY_UP, KEY_W:
				_do_jump()


func _handle_swipe(delta: Vector2) -> void:
	var threshold := maxf(24.0, get_viewport().get_visible_rect().size.x * 0.035)
	if delta.length() < threshold:
		_set_input("tap")
		_do_jump()
		return
	if absf(delta.x) > absf(delta.y):
		_set_input("swipe " + ("L" if delta.x < 0.0 else "R"))
		_do_lane(-1 if delta.x < 0.0 else 1)
	else:
		if delta.y < 0.0:
			_set_input("swipe up")
			_do_jump()
		else:
			_set_input("swipe down")
			_do_lane(-1 if delta.x < 0.0 else 1)


func _set_input(text: String) -> void:
	last_input = text
	if input_label:
		input_label.text = "input: " + text


func _do_jump() -> void:
	player.jump()
	sfx_jump.play()


func _do_lane(dir: int) -> void:
	player.shift_lane(dir)


func save_progress(best_value: int, coins_value: int) -> void:
	var f := FileAccess.open("user://save.cfg", FileAccess.WRITE)
	if f:
		f.store_line(str(best_value))
		f.store_line(str(coins_value))


func load_total_coins() -> int:
	if not FileAccess.file_exists("user://save.cfg"):
		return 0
	var f := FileAccess.open("user://save.cfg", FileAccess.READ)
	if f == null:
		return 0
	f.get_line()
	var line := f.get_line()
	return int(line) if line != "" else 0


func load_best() -> int:
	if not FileAccess.file_exists("user://save.cfg"):
		return 0
	var f := FileAccess.open("user://save.cfg", FileAccess.READ)
	if f == null:
		return 0
	return int(f.get_line())
