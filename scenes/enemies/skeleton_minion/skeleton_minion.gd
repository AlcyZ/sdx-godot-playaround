class_name SkeletonMinion
extends CharacterBody3D

@export_group("Skeleton properties")
@export var walking_speed: float = 2.5
@export var running_speed: float = 5.0

@export_group("Patrol settings")
@export var wait_time: float = 5.0
@export var patrol_points: Array[Marker3D]

@export_group("Animation - General")
@export var anim_tree: AnimationTree
@export var path_playback_full_body: String
@export var path_playback_upper_body: String
@export var path_locomotion_full_body_blend: String
@export var path_upper_body_blend: String

@onready var agent: NavigationAgent3D = $NavigationAgent3D
@onready var pivot: Node3D = $Pivot

var _state_machine: SkeletonMinionStateMachine
var _anim: AnimationHandler
var _blend: BlendHandler

var _movement_blend := 0.0

func _ready() -> void:
	_state_machine = SkeletonMinionStateMachine.start_walking(
		self,
		walking_speed,
		wait_time,
	)
	_anim = AnimationFactory.create_animation_handler(anim_tree, path_playback_full_body, path_playback_upper_body)
	_blend = AnimationFactory.create_blend_handler(
		self, 
		anim_tree, 
		path_locomotion_full_body_blend,
		path_upper_body_blend
	)
	
	$Area3D.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	print("entererered: ", body.name)
	if body.is_in_group("player"):
		print("Aggrooooo")

func _physics_process(delta: float) -> void:
	_physics_process_gravity(delta)
	_physics_process_patrol(delta)
	
	var blend_target = Vector3(velocity.x, 0, velocity.z).length() / running_speed
	_movement_blend = lerp(_movement_blend, blend_target, delta * 10)
	_blend.blend_loco(_movement_blend)
	
	move_and_slide()

func _physics_process_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func _physics_process_patrol(delta: float) -> void:
	_state_machine.process(delta)

func _look_at(direction: Vector3, delta: float) -> void:
	var target_rotation = atan2(-direction.x, -direction.z)
	pivot.rotation.y = lerp_angle(pivot.rotation.y, target_rotation, delta * 10.5)

class AnimationHandler:
	var _full_body_playback: AnimationNodeStateMachinePlayback
	var _upper_body_playback: AnimationNodeStateMachinePlayback
	
	enum Mode {
		Travel,
		Start,
	}
	enum Playback {
		Fullbody,
		Upperbody,
	}
	
	func _init(
		full_body_playback: AnimationNodeStateMachinePlayback,
		upper_body_playback: AnimationNodeStateMachinePlayback,
	) -> void:
		_full_body_playback = full_body_playback
		_upper_body_playback = upper_body_playback
	
	func play_full_body(to_node: StringName, mode: Mode = Mode.Travel) -> void:
		_play(_full_body_playback, to_node, mode)
	
	func play_upper_body(to_node: StringName, mode: Mode) -> void:
		_play(_upper_body_playback, to_node, mode)
	
	func get_current_node(playback: Playback):
		match playback:
			Playback.Fullbody:
				return _full_body_playback.get_current_node()
			Playback.Upperbody:
				return _upper_body_playback.get_current_node()
		
		return null
	
	func _play(playback: AnimationNodeStateMachinePlayback, to_node: StringName, mode: Mode):
		match mode:
			Mode.Travel:
				playback.travel(to_node)
			Mode.Start:
				playback.start(to_node)

class BlendHandler:
	var _skeleton: SkeletonMinion
	var _tree: AnimationTree
	var _paths: AnimationBlendPaths
	
	func _init(skeleton: SkeletonMinion, tree: AnimationTree, paths: AnimationBlendPaths) -> void:
		_skeleton = skeleton
		_tree = tree
		_paths = paths
	
	func blend_loco(value: float) -> void:
		_tree.set(_paths.locomotion_full_body, value)
	
	func blend_upper_body(value: float, duration = 0.1) -> void:
		var tween = _skeleton.create_tween()
		tween.tween_property(_tree, _paths.upper_body, value, duration)

class AnimationBlendPaths:
	var locomotion_full_body: String
	var upper_body: String
	
	func _init(
		p_locomotion_full_body: String,
		p_upper_body: String,
	) -> void:
		locomotion_full_body = p_locomotion_full_body
		upper_body = p_upper_body

class AnimationFactory:
	static func create_animation_handler(
		anim_tree: AnimationTree,
		path_playback_full_body: String,
		path_playback_upper_body: String,
	) -> AnimationHandler:
		var full_body_playback = anim_tree.get(path_playback_full_body)
		var upper_body_playback = anim_tree.get(path_playback_upper_body)
		var prefix = "[ERROR][AnimationFactory::create_animation_handler('%s', '%s')]" % [path_playback_full_body, path_playback_upper_body]
		
		assert(full_body_playback != null, "%s - full_body playback not found at '%s'" % [prefix, path_playback_full_body])
		assert(upper_body_playback != null, "%s - upper_body playback not found at '%s'" % [prefix, path_playback_upper_body])
		
		return AnimationHandler.new(full_body_playback, upper_body_playback)
	
	static func create_blend_handler(
		skeleton: SkeletonMinion,
		tree: AnimationTree,
		path_locomotion_full_body: String,
		path_upper_body_blend: String
	) -> BlendHandler:
		var paths = AnimationBlendPaths.new(path_locomotion_full_body, path_upper_body_blend)
		return BlendHandler.new(skeleton, tree, paths)
