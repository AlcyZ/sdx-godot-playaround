class_name AnimationUtil extends RefCounted

enum Play {
	Travel,
	Start,
}

class Playback:
	var _playback: AnimationNodeStateMachinePlayback
	
	func _init(playback: AnimationNodeStateMachinePlayback) -> void:
		_playback = playback
	
	func play(to_node: StringName, mode: AnimationUtil.Play):
		match mode:
			Play.Travel:
				_playback.travel(to_node)
			Play.Start:
				_playback.start(to_node)
	
	func get_current_node() -> StringName:
		return _playback.get_current_node()
