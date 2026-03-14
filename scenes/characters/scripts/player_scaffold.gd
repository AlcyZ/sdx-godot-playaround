extends CharacterBody3D

@onready var pivot = $Pivot

@export_group("Player properties")
@export var max_speed = 5.0
@export var jump_velocity = 4.5

@export_group("Look At")
@export var reverse_axis := true
@export var look_at_weight := 10.0

func _physics_process(delta: float) -> void:
	_physics_process_gravity(delta)
	_physics_process_air(delta)
	_physics_process_movement(delta)

func _physics_process_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func _physics_process_air(_delta: float) -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

func _physics_process_movement(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * max_speed
		velocity.z = direction.z * max_speed
		_look_at(direction, delta)
	else:
		velocity.x = move_toward(velocity.x, 0, max_speed)
		velocity.z = move_toward(velocity.z, 0, max_speed)
	
	move_and_slide()

# physic processing helper scaffold
func _physics_process_(_delta: float) -> void:
	pass

func _look_at(direction: Vector3, delta: float) -> void:
	var target_rotation = _direction_atan2(direction)
	pivot.rotation.y = lerp_angle(pivot.rotation.y, target_rotation, delta * look_at_weight)

func _direction_atan2(direction: Vector3) -> float:
	if reverse_axis:
		return atan2(-direction.x, -direction.z)
	return atan2(direction.x, direction.z)
