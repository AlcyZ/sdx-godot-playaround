class_name DbgHelper
extends RefCounted

var _call_counter = 0
func do_after(cb: Callable, count: int) -> void:
	if _call_counter >= count:
		cb.call()
		_call_counter = 0
	else:
		_call_counter += 1

var _once_called = false
func only_once(cb: Callable):
	if not _once_called:
		cb.call()
		_once_called = true
