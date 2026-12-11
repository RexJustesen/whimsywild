extends RefCounted


func run() -> Dictionary:
	var output: Array = []
	var exit_code: int = OS.execute(
		OS.get_executable_path(),
		[
			"--headless",
			"--path",
			ProjectSettings.globalize_path("res://"),
			"--quit-after",
			"120",
			"--script",
			"res://tests/support/runner_failure_probe.gd"
		],
		output,
		true
	)
	if exit_code != 1 or not "Captured 1 GDScript runtime error(s)." in str(output):
		return {"tests_run": 1, "failures": ["runner: script errors were not captured: %s" % str(output)]}
	return {"tests_run": 1, "failures": []}
