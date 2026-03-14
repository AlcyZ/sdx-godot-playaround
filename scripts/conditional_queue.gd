class_name ConditionalQueue extends RefCounted

var _tasks: Dictionary[StringName, Dictionary] = {}

func queue(category: Dictionary, task: int, condition: Callable, action: Callable):
	var cat = str(category)
	
	if not _tasks.has(cat):
		_tasks[cat] = {}
	
	if not _tasks[cat].has(task):
		_tasks[cat][task] = ConditionalQueueTask.new(condition, action)

func process() -> void:
	for category in _tasks.keys():
		var category_task = _tasks[category]
		
		for task_id in category_task.keys():
			var task = category_task[task_id]
			
			if task.try_execute():
				_tasks[category].erase(task_id)

class ConditionalQueueTask extends RefCounted:
	var _condition: Callable
	var _action: Callable

	func _init(condition: Callable, action: Callable) -> void:
		_condition = condition
		_action = action
	
	func try_execute():
		if _condition.call():
			_action.call()
			return true
		return false
