extends SceneTree

const TEST_DIRECTORY: String = "res://tests"
const SUITE_PREFIX: String = "test_"

class ScriptErrorCapture extends Logger:
	var _mutex: Mutex = Mutex.new()
	var _count: int = 0

	func _log_error(
		_function: String, _file: String, _line: int, _code: String, _rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]
	) -> void:
		if error_type != Logger.ERROR_TYPE_SCRIPT:
			return
		_mutex.lock()
		_count += 1
		_mutex.unlock()

	func get_count() -> int:
		_mutex.lock()
		var count: int = _count
		_mutex.unlock()
		return count

var _script_errors: ScriptErrorCapture = ScriptErrorCapture.new()


func _initialize() -> void:
	OS.add_logger(_script_errors)
	call_deferred("_run")


func _run() -> void:
	var suite_paths: PackedStringArray = _discover_suites()
	if suite_paths.is_empty():
		push_error("No test suites found in %s." % TEST_DIRECTORY)
		quit(1)
		return

	var passed_count: int = 0
	var failed_count: int = 0
	var suite_count: int = 0
	for suite_path: String in suite_paths:
		suite_count += 1
		var suite_script: Script = load(suite_path) as Script
		if suite_script == null:
			failed_count += 1
			push_error("%s: could not load test suite." % suite_path)
			continue

		var suite: Variant = suite_script.new()
		if typeof(suite) != TYPE_OBJECT or not suite.has_method("run"):
			failed_count += 1
			push_error("%s: test suite must provide run() -> Dictionary." % suite_path)
			continue

		var result: Variant = suite.call("run")
		if typeof(result) != TYPE_DICTIONARY:
			failed_count += 1
			push_error("%s: run() must return a Dictionary." % suite_path)
			continue

		var test_count: int = int(result.get("tests_run", 0))
		var suite_failures: Variant = result.get("failures", [])
		if typeof(suite_failures) != TYPE_ARRAY:
			failed_count += 1
			push_error("%s: failures must be an Array." % suite_path)
			continue
		if test_count < suite_failures.size():
			failed_count += 1
			push_error("%s: tests_run cannot be less than the failure count." % suite_path)
			continue

		var suite_passed: int = test_count - suite_failures.size()
		passed_count += suite_passed
		failed_count += suite_failures.size()
		print("%s: %d passed, %d failed" % [suite_path, suite_passed, suite_failures.size()])
		for failure: Variant in suite_failures:
			push_error("%s: %s" % [suite_path, str(failure)])

	var script_error_count: int = _script_errors.get_count()
	if script_error_count > 0:
		failed_count += script_error_count
		printerr("Captured %d GDScript runtime error(s)." % script_error_count)
	OS.remove_logger(_script_errors)
	print("Test summary: %d suites, %d passed, %d failed." % [suite_count, passed_count, failed_count])
	quit(1 if failed_count > 0 else 0)


func _discover_suites() -> PackedStringArray:
	var suites: PackedStringArray = PackedStringArray()
	var directory: DirAccess = DirAccess.open(TEST_DIRECTORY)
	if directory == null:
		push_error("Could not open test directory %s." % TEST_DIRECTORY)
		return suites

	var file_names: PackedStringArray = directory.get_files()
	file_names.sort()
	for file_name: String in file_names:
		if file_name.begins_with(SUITE_PREFIX) and file_name.ends_with(".gd"):
			suites.append("%s/%s" % [TEST_DIRECTORY, file_name])
	return suites
