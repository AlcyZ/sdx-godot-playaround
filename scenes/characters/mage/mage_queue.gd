class_name MageQueue extends RefCounted

enum Task {
	Jump,
	Attack,
	Dash,
}

enum Conditional {
	FinishAttack,
}

var _tasks: Array[Task] = []

func queue(task: Task) -> void:
	if not _tasks.has(task):
		_tasks.append(task)

func consume(task: Task) -> bool:
	if _tasks.has(task):
		_tasks.erase(task)
		return true
	return false

func dequeue(task: Task) -> void:
	_tasks.erase(task)
