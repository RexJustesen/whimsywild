extends RefCounted


func run() -> Dictionary:
	_cause_script_error()
	return {"tests_run": 1, "failures": []}


func _cause_script_error() -> void:
	var object: Variant = RefCounted.new()
	object.call("method_that_does_not_exist")
