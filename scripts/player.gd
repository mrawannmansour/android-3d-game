extends CharacterBody3D

signal died

const LANE_WIDTH := 2.2
const GRAVITY := 60.0
const JUMP_VELOCITY := 15.5
const LANE_SPEED := 16.0

var target_lane := 0
var alive := true


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	var target_x := target_lane * LANE_WIDTH
	position.x = move_toward(position.x, target_x, LANE_SPEED * delta)
	velocity.z = 0.0
	move_and_slide()


func jump() -> void:
	if alive and is_on_floor():
		velocity.y = JUMP_VELOCITY


func shift_lane(dir: int) -> void:
	if not alive:
		return
	target_lane = clampi(target_lane + dir, -1, 1)


func die() -> void:
	if not alive:
		return
	alive = false
	velocity = Vector3.ZERO
	died.emit()
