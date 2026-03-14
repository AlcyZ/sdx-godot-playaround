class_name MageLock extends RefCounted

enum Chain {
	Attack,
}

var _locks: Array[Chain] = []

func lock(key: Chain) -> void:
	if not _locks.has(key):
		_locks.append(key)

func unlock(key: Chain) -> void:
	if _locks.has(key):
		_locks.erase(key)

func is_locked(key: Chain) -> bool:
	return _locks.has(key)
