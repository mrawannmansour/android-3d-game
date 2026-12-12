extends Node3D

const OBSTACLE_SCENE := preload("res://scenes/obstacle.tscn")
const COIN_SCENE := preload("res://scenes/coin.tscn")
const SHIELD_SCENE := preload("res://scenes/shield.tscn")
const MAGNET_SCENE := preload("res://scenes/magnet.tscn")

const SFX_JUMP := preload("res://assets/sfx/jump.wav")
const SFX_COIN := preload("res://assets/sfx/coin.wav")
const SFX_HIT := preload("res://assets/sfx/hit.wav")
const SFX_SHIELD := preload("res://assets/sfx/shield.wav")
const SFX_MAGNET := preload("res://assets/sfx/magnet.wav")
const SFX_SECTOR := preload("res://assets/sfx/sector.wav")
const SFX_UNLOCK := preload("res://assets/sfx/unlock.wav")

const PLAYER_COLORS := [Color(0.3, 0.8, 1.0), Color(1.0, 0.58, 0.3), Color(0.55, 1.0, 0.5), Color(1.0, 0.45, 0.85)]
const UNLOCK_AT := [0, 50, 150, 300]
const SECTOR_SKY := [Color(0.07, 0.1, 0.18), Color(0.14, 0.07, 0.2), Color(0.05, 0.14, 0.13), Color(0.2, 0.08, 0.09)]
const SECTOR_FOG := [Color(0.2, 0.25, 0.35), Color(0.3, 0.2, 0.4), Color(0.14, 0.32, 0.27), Color(0.4, 0.2, 0.16)]
const SECTOR_LENGTH := 500.0

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Camera3D
@onready var obstacles: Node3D = $Obstacles
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var score_label: Label = $UI/HUD/ScoreLabel
@onready var best_label: Label = $UI/HUD/BestLabel
@onready var coin_label: Label = $UI/HUD/CoinLabel
@onready var combo_label: Label = $UI/HUD/ComboLabel
@onready var sector_label: Label = $UI/HUD/SectorLabel
@onready var flash_label: Label = $UI/HUD/FlashLabel
@onready var start_screen: Control = $UI/StartScreen
@onready var start_sub: Label = $UI/StartScreen/Sub
@onready var game_over_panel: Control = $UI/GameOver
@onready var final_label: Label = $UI/GameOver/FinalLabel
@onready var new_best_label: Label = $UI/GameOver/NewBestLabel
@onready var restart_button: Button = $UI/GameOver/RestartButton

var speed := 14.0
var score := 0.0
var best := 0
var coins := 0
var total_coins := 0
var combo := 1
var coins_since_hit := 0
var best_combo := 1
var running := false
var in_menu := true
var run_time := 0.0
var distance := 0.0
var sector := 1
var spawn_timer := 0.0
var spawn_interval := 1.25
var spawn_count := 0
var last_coin_spawn := -10
var last_obstacle_lane := 0
var last_obstacle_at := -10.0
var blocked_lanes: Array[int] = []
var blocked_at := -10.0
var next_milestone := 100.0
var magnet_time := 0.0
var paused_for_focus := false
var unlocked := 1

var touch_start := Vector2.ZERO
var touch_active := false
var camera_base := Vector3.ZERO
var shake := 0.0

var sfx_jump: AudioStreamPlayer
var sfx_coin: AudioStreamPlayer
var sfx_hit: AudioStreamPlayer
var sfx_shield: AudioStreamPlayer
var sfx_magnet: AudioStreamPlayer
var sfx_sector: AudioStreamPlayer
var sfx_unlock: AudioStreamPlayer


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
	sfx_shield = _make_player(SFX_SHIELD)
	sfx_magnet = _make_player(SFX_MAGNET)
	sfx_sector = _make_player(SFX_SECTOR)
	sfx_unlock = _make_player(SFX_UNLOCK)
	best = int(load_line(0))
	total_coins = int(load_line(1))
	unlocked = _unlocked_count(total_coins)
	player.set_body_color(PLAYER_COLORS[clampi(unlocked - 1, 0, PLAYER_COLORS.size() - 1)])
	game_over_panel.visible = false
	start_screen.visible = true
	new_best_label.visible = false
	score_label.visible = false
	best_label.visible = false
	coin_label.visible = false
	combo_label.visible = false
	sector_label.visible = false
	player.died.connect(_on_player_died)
	restart_button.pressed.connect(_on_restart)
	_apply_sector(1)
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
	score += delta * speed
	distance += delta * speed * 0.4
	if score >= next_milestone:
		next_milestone += 100.0
		_flash("%d" % int(next_milestone - 100.0))
	var wanted_sector := int(score / SECTOR_LENGTH) + 1
	if wanted_sector != sector:
		sector = wanted_sector
		_apply_sector(sector)
		_flash("SECTOR %d" % sector)
		sfx_sector.play()
		Input.vibrate_handheld(40)

	if magnet_time > 0.0:
		magnet_time = maxf(magnet_time - delta, 0.0)
		for c in obstacles.get_children():
			if c.has_method("attract_to"):
				c.attract_to(player.global_position + Vector3(0, 1, 0), delta, 26.0)

	spawn_interval = maxf(1.25 - score * 0.0009, 0.55)
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = spawn_interval
		spawn_count += 1
		var kind := _roll_spawn()
		match kind:
			"coin":
				_spawn_coin()
			"shield":
				_spawn_shield()
			"magnet":
				_spawn_magnet()
			_:
				_spawn_obstacle()
	_update_labels()


func _apply_sector(index: int) -> void:
	if world_env == null or world_env.environment == null:
		return
	var i := (index - 1) % SECTOR_SKY.size()
	var env := world_env.environment
	env.fog_light_color = SECTOR_FOG[i]
	env.fog_density = lerpf(0.008, 0.024, clampf((speed - 14.0) / 24.0, 0.0, 1.0))
	if env.sky and env.sky.sky_material is ProceduralSkyMaterial:
		var sky := env.sky.sky_material as ProceduralSkyMaterial
		sky.sky_top_color = SECTOR_SKY[i]
		sky.sky_horizon_color = SECTOR_FOG[i].lightened(0.25)


func _roll_spawn() -> String:
	# Coins are a reward, not a guarantee: a weighted table with a floor so a
	# dry spell never runs longer than four spawns.
	if spawn_count - last_coin_spawn >= 4:
		last_coin_spawn = spawn_count
		return "coin"
	var roll := randf()
	if roll < 0.16:
		last_coin_spawn = spawn_count
		return "coin"
	elif roll < 0.21:
		return "shield"
	elif roll < 0.24:
		return "magnet"
	return "obstacle"


func _free_lane() -> int:
	# Never drop a pickup into a lane an obstacle (single or double) just came from.
	var open: Array[int] = []
	for l in [-1, 0, 1]:
		if run_time - blocked_at < 0.8 and blocked_lanes.has(l):
			continue
		open.append(l)
	if open.is_empty():
		return randi_range(-1, 1)
	return open[randi_range(0, open.size() - 1)]


func _spawn_obstacle() -> void:
	var lane := randi_range(-1, 1)
	last_obstacle_lane = lane
	last_obstacle_at = run_time
	var roll := randf()
	blocked_lanes = [lane]
	blocked_at = run_time
	if roll < 0.25 and score > 120.0:
		# Two lanes blocked, one free lane to read and take.
		var second := lane + 1 if lane < 1 else lane - 1
		blocked_lanes = [lane, second]
		for l in blocked_lanes:
			_add_obstacle(l, false)
	else:
		_add_obstacle(lane, roll < 0.55)


func _add_obstacle(lane: int, low: bool) -> void:
	var obs := OBSTACLE_SCENE.instantiate()
	obs.position = Vector3(lane * 2.2, 0.6, -48.0)
	obs.speed = speed
	obs.body_entered.connect(_on_obstacle_hit)
	obstacles.add_child(obs)
	if low:
		obs.set_low()


func _spawn_coin() -> void:
	var coin := COIN_SCENE.instantiate()
	var lane := _free_lane()
	if randf() < 0.35:
		lane = player.target_lane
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


func _spawn_magnet() -> void:
	var m := MAGNET_SCENE.instantiate()
	m.position = Vector3(_free_lane() * 2.2, 1.1, -48.0)
	m.speed = speed
	m.body_entered.connect(_on_magnet_picked.bind(m))
	obstacles.add_child(m)


func _on_coin_picked(body: Node, coin: Node) -> void:
	if body != player:
		return
	coins += 1
	coins_since_hit += 1
	combo = clampi(1 + coins_since_hit / 5, 1, 3)
	best_combo = maxi(best_combo, combo)
	score += 10.0 * combo
	sfx_coin.play()
	Input.vibrate_handheld(15)
	if coin:
		coin.active = false
		coin.queue_free()
	_update_labels()


func _on_shield_picked(body: Node, node: Node) -> void:
	if body != player:
		return
	player.grant_shield()
	sfx_shield.play()
	Input.vibrate_handheld(30)
	if node:
		node.active = false
		node.queue_free()
	_update_labels()


func _on_magnet_picked(body: Node, node: Node) -> void:
	if body != player:
		return
	magnet_time = 6.0
	sfx_magnet.play()
	Input.vibrate_handheld(30)
	_flash("MAGNET")
	if node:
		node.active = false
		node.queue_free()


func _on_obstacle_hit(body: Node) -> void:
	if body != player:
		return
	if player.invuln > 0.0:
		return
	if player.absorb_hit():
		shake = 0.5
		sfx_shield.play()
		Input.vibrate_handheld(90)
		_flash("SHIELD USED")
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
	var previous_best := best
	if int(score) > best:
		best = int(score)
	var was_unlock := _unlocked_count(total_coins + coins)
	total_coins += coins
	var now_unlock := _unlocked_count(total_coins)
	save_progress(best, total_coins)
	unlocked = now_unlock
	if now_unlock > was_unlock:
		sfx_unlock.play()
		player.set_body_color(PLAYER_COLORS[clampi(unlocked - 1, 0, PLAYER_COLORS.size() - 1)])
		_flash("NEW LOOK UNLOCKED")
	var next_text := _next_unlock_text()
	final_label.text = "Score %d    Best %d\nCoins %d    Total %d\nSector %d    Best combo x%d\n%s" % [int(score), best, coins, total_coins, sector, best_combo, next_text]
	if new_best_label:
		new_best_label.visible = int(score) >= previous_best and int(score) > 0
	var tween := create_tween()
	tween.tween_property(player, "scale", Vector3(1.5, 0.3, 1.5), 0.22)
	tween.parallel().tween_property(player, "rotation", Vector3(0.0, 0.0, 0.7), 0.22)
	tween.tween_interval(0.4)
	tween.tween_callback(func() -> void: game_over_panel.visible = true)
	_update_labels()


func _unlocked_count(coin_total: int) -> int:
	var count := 1
	for i in range(UNLOCK_AT.size()):
		if coin_total >= UNLOCK_AT[i]:
			count = i + 1
	return clampi(count, 1, PLAYER_COLORS.size())


func _next_unlock_text() -> String:
	var next_index := clampi(unlocked, 0, UNLOCK_AT.size() - 1)
	if unlocked >= PLAYER_COLORS.size():
		return "All looks unlocked"
	return "Next look at %d coins" % UNLOCK_AT[next_index]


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
	coin_label.visible = true
	combo_label.visible = true
	sector_label.visible = true
	score = 0.0
	coins = 0
	run_time = 0.0
	distance = 0.0
	sector = 1
	speed = 14.0
	spawn_timer = 0.0
	spawn_count = 0
	next_milestone = 100.0
	last_coin_spawn = -10
	combo = 1
	coins_since_hit = 0
	best_combo = 1
	magnet_time = 0.0
	_apply_sector(1)
	_update_labels()


func _on_restart() -> void:
	get_tree().reload_current_scene()


func _update_labels() -> void:
	score_label.text = "%d" % int(score)
	var shield_text := "  SHIELD" if player.has_shield else ""
	best_label.text = "Best %d%s" % [best, shield_text]
	coin_label.text = "Run %d\nTotal %d" % [coins, coins + total_coins]
	combo_label.text = ("x%d" % combo) if combo > 1 else ""
	sector_label.text = "Sector %d" % sector
	if start_sub:
		start_sub.text = "Best %d   Coins %d\n%s" % [best, total_coins, _next_unlock_text()]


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
	var label := get_node_or_null("UI/HUD/InputLabel") as Label
	if label:
		label.text = "input: " + text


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


func load_line(index: int) -> String:
	if not FileAccess.file_exists("user://save.cfg"):
		return "0"
	var f := FileAccess.open("user://save.cfg", FileAccess.READ)
	if f == null:
		return "0"
	var value := "0"
	for i in range(index + 1):
		if f.eof_reached():
			break
		value = f.get_line()
	return value if value != "" else "0"
