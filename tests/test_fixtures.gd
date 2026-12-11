extends RefCounted

const TestFixturesScript: Script = preload("res://tests/support/test_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 1
	var storage: Variant = TestFixturesScript.create_isolated_storage("fixture_isolation")
	if not str(storage.get("error_message")).is_empty():
		failures.append("isolated storage: could not create the fixture root.")
		return {
			"tests_run": tests_run,
			"failures": failures
		}

	var test_path: String = str(storage.call("resolve_path", "case/save.json"))
	if test_path.is_empty() or not test_path.begins_with(str(storage.get("root_path"))):
		failures.append("isolated storage: valid paths must remain inside the unique fixture root.")
	if not str(storage.call("resolve_path", "..\\player_save.json")).is_empty():
		failures.append("isolated storage: traversal must not reach player save paths.")
	if not str(storage.call("resolve_path", "C:\\player_save.json")).is_empty():
		failures.append("isolated storage: absolute paths must be rejected.")

	storage.call("fail_on", "write")
	if not bool(storage.call("should_fail", "write")):
		failures.append("failure injection: configured storage operations must fail.")
	if storage.get("operation_log") != ["write"]:
		failures.append("failure injection: attempted operations must be recorded.")

	if not bool(storage.call("cleanup")):
		failures.append("isolated storage: fixture cleanup must only remove its private test directory.")

	return {
		"tests_run": tests_run,
		"failures": failures
	}
