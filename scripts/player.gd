extends CharacterBody3D

signal died

const LANE_WIDTH := 2.2
const GRAVITY := 60.0
const JUMP_VELOCITY := 15.5
const LANE_SPEED := 16.0
const COYOTE_TIME := 0.12

var target_lane := 0
var alive := true
var lean := 0.0
var coyote := 0.0
var has_shield := false
var invuln := 0.0


func _physics_process(delta: float) -> void:
	if invuln > 0.0:
		invuln = maxf(invuln - delta, 0.0)
		visible = int(invuln * 12.0) % 2 == 0
	elif not visible:
		visible = true
	if is_on_floor():
		coyote = COYOTE_TIME
	else:
		coyote = maxf(coyote - delta, 0.0)

	# Only pull the body down when it is not rising from a jump, otherwise the
	# jump velocity is wiped on the frame it was set.
	if is_on_floor() and velocity.y <= 0.0:
		velocity.y = -0.5
	else:
		velocity.y -= GRAVITY * delta

	var target_x := target_lane * LANE_WIDTH
	position.x = move_toward(position.x, target_x, LANE_SPEED * delta)
	velocity.z = 0.0
	lean = move_toward(lean, 0.0, delta * 1.8)
	rotation.z = lean
	move_and_slide()


func jump() -> void:
	if not alive:
		return
	if is_on_floor() or coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote = 0.0


func grant_shield() -> void:
	has_shield = true


func absorb_hit() -> bool:
	if not has_shield:
		return false
	has_shield = false
	invuln = 1.2
	return true


func shift_lane(dir: int) -> void:
	if not alive:
		return
	target_lane = clampi(target_lane + dir, -1, 1)
	lean = clampf(lean - float(dir) * 0.38, -0.45, 0.45)


func die() -> void:
	if not alive:
		return
	alive = false
	velocity = Vector3.ZERO
	died.emit()
