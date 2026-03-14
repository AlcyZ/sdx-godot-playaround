extends Node3D

@export var speed: float = 20.0
@export var lifespan: float = 5.0

func _ready() -> void:
	get_tree().create_timer(lifespan).timeout.connect(queue_free)

func _process(delta: float) -> void:
	var forward = -global_transform.basis.z
	global_position += forward * speed * delta
