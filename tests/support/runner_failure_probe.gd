extends "res://tests/run_tests.gd"


func _discover_suites() -> PackedStringArray:
	return PackedStringArray(["res://tests/support/runtime_error_suite.gd"])
