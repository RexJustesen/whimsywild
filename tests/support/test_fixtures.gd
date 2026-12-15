extends RefCounted
class_name TestFixtures

const TEST_ROOT: String = "user://moonflower_test_runs"
static var _created_storages: Array = []


static func moonflower_definitions() -> Array[Dictionary]:
	return [
		{
			"id": "moonflower_seed",
			"display_name": "Moonflower Seed",
			"tier": 1,
			"next_id": "moonflower_sprout"
		},
		{
			"id": "moonflower_sprout",
			"display_name": "Potted Moonflower Sprout",
			"tier": 2,
			"next_id": "moonflower_bloom"
		},
		{
			"id": "moonflower_bloom",
			"display_name": "Moonflower Bloom",
			"tier": 3,
			"next_id": null
		}
	]


static func empty_board(width: int = 5, height: int = 6) -> Dictionary:
	return {
		"width": width,
		"height": height,
		"cells": []
	}


static func initial_progress() -> Dictionary:
	return {
		"milestone_completion": [false, false, false],
		"badge_awarded": false
	}


# A generator that has not been placed, so boards in persistence tests may be empty.
static func inactive_generator() -> Dictionary:
	return {
		"generator_id": "moonflower_generator",
		"level": 1,
		"remaining_cooldown_seconds": 0,
		"active": false
	}


static func active_generator() -> Dictionary:
	var generator: Dictionary = inactive_generator()
	generator["active"] = true
	return generator


static func initial_orders() -> Dictionary:
	return {"active_order_id": "moonflower_first_request", "completed_order_ids": []}


static func initial_economy() -> Dictionary:
	return {"balances": {"bronze_marks": 0, "silver_marks": 0, "gold_marks": 0}}


# Builds a validated format 2 snapshot; omitted state defaults to the initial values.
static func create_snapshot(
	service: Variant,
	catalog: Variant,
	generation: int,
	board: Dictionary,
	progress: Variant = null,
	generator: Variant = null,
	orders: Variant = null,
	economy: Variant = null
) -> Dictionary:
	var result: Dictionary = service.call(
		"create",
		generation,
		board,
		initial_progress() if progress == null else progress,
		inactive_generator() if generator == null else generator,
		initial_orders() if orders == null else orders,
		initial_economy() if economy == null else economy,
		catalog
	)
	return result.get("snapshot", {})


static func create_isolated_storage(label: String) -> IsolatedStorage:
	var storage: IsolatedStorage = IsolatedStorage.new()
	_created_storages.append(storage)
	var safe_label: String = label.validate_filename()
	if safe_label.is_empty():
		safe_label = "suite"
	var unique_id: String = "%s_%d_%d" % [
		safe_label,
		Time.get_unix_time_from_system(),
		randi()
	]
	var absolute_root: String = ProjectSettings.globalize_path(TEST_ROOT.path_join(unique_id))
	while DirAccess.dir_exists_absolute(absolute_root) or FileAccess.file_exists(absolute_root):
		unique_id = "%s_%d" % [unique_id, randi()]
		absolute_root = ProjectSettings.globalize_path(TEST_ROOT.path_join(unique_id))
	var make_directory_error: Error = DirAccess.make_dir_recursive_absolute(absolute_root)
	storage.configure(absolute_root)
	if make_directory_error != OK and make_directory_error != ERR_ALREADY_EXISTS:
		storage.error_message = "Could not create isolated test storage: %s" % error_string(make_directory_error)
	return storage


static func cleanup_created_storages() -> void:
	for storage: Variant in _created_storages:
		if typeof(storage) == TYPE_OBJECT and storage.has_method("cleanup"):
			storage.call("cleanup")
	_created_storages.clear()


class IsolatedStorage extends RefCounted:
	var root_path: String = ""
	var error_message: String = ""
	var failure_operations: Dictionary = {}
	var failure_counts: Dictionary = {}
	var operation_callbacks: Dictionary = {}
	var operation_delays: Dictionary = {}
	var backup_source_bytes: Dictionary = {}
	var operation_log: Array[String] = []


	func configure(absolute_root: String) -> void:
		root_path = absolute_root.simplify_path()


	func fail_on(operation: String) -> void:
		failure_operations[operation] = true


	func fail_next(operation: String, count: int = 1) -> void:
		failure_counts[operation] = maxi(1, count)


	func clear_failure(operation: String) -> void:
		failure_operations.erase(operation)
		failure_counts.erase(operation)


	func set_operation_callback(operation: String, callback: Callable) -> void:
		operation_callbacks[operation] = callback


	func delay_on(operation: String, milliseconds: int) -> void:
		operation_delays[operation] = maxi(0, milliseconds)


	func should_fail(operation: String) -> bool:
		operation_log.append(operation)
		var delay_msec: int = int(operation_delays.get(operation, 0))
		if delay_msec > 0:
			operation_delays.erase(operation)
			OS.delay_msec(delay_msec)
		if operation_callbacks.has(operation):
			var callback: Callable = operation_callbacks[operation]
			operation_callbacks.erase(operation)
			callback.call()
		if bool(failure_operations.get(operation, false)):
			return true
		var remaining: int = int(failure_counts.get(operation, 0))
		if remaining <= 0:
			return false
		if remaining == 1:
			failure_counts.erase(operation)
		else:
			failure_counts[operation] = remaining - 1
		return true


	func resolve_path(relative_path: String) -> String:
		var normalized_path: String = relative_path.replace("\\", "/")
		if root_path.is_empty() or normalized_path.is_empty():
			return ""
		if normalized_path.begins_with("/") or normalized_path.contains(":"):
			return ""
		for segment: String in normalized_path.split("/"):
			if segment == "." or segment == ".." or segment.is_empty():
				return ""
		return root_path.path_join(normalized_path).simplify_path()


	func file_exists(relative_path: String) -> bool:
		var absolute_path: String = resolve_path(relative_path)
		return not absolute_path.is_empty() and FileAccess.file_exists(absolute_path)


	func directory_exists(relative_path: String) -> bool:
		if relative_path.is_empty():
			return not root_path.is_empty() and DirAccess.dir_exists_absolute(root_path)
		var absolute_path: String = resolve_path(relative_path)
		return not absolute_path.is_empty() and DirAccess.dir_exists_absolute(absolute_path)


	func check_access() -> Dictionary:
		if should_fail("access") or not DirAccess.dir_exists_absolute(root_path):
			return {"ok": false, "error": "Injected or actual isolated-storage access failure."}
		return {"ok": true, "error": ""}


	func make_directory(relative_path: String) -> Dictionary:
		var absolute_path: String = resolve_path(relative_path)
		if absolute_path.is_empty():
			return {"ok": false, "error": "Invalid isolated directory path."}
		var result: Error = DirAccess.make_dir_recursive_absolute(absolute_path)
		if result != OK and result != ERR_ALREADY_EXISTS:
			return {"ok": false, "error": "Could not create isolated directory: %s" % error_string(result)}
		return {"ok": true, "error": ""}


	func read_bytes(relative_path: String, operation: String = "open") -> Dictionary:
		var absolute_path: String = resolve_path(relative_path)
		if absolute_path.is_empty():
			return {"ok": false, "bytes": PackedByteArray(), "error": "Invalid isolated file path."}
		if should_fail(operation) or (operation != "open" and should_fail("open")):
			error_message = "Injected %s failure while opening %s." % [operation, relative_path]
			return {"ok": false, "bytes": PackedByteArray(), "error": error_message}
		var file: FileAccess = FileAccess.open(absolute_path, FileAccess.READ)
		if file == null:
			error_message = "Could not open %s: %s" % [relative_path, error_string(FileAccess.get_open_error())]
			return {"ok": false, "bytes": PackedByteArray(), "error": error_message}
		var bytes: PackedByteArray = file.get_buffer(file.get_length())
		var read_error: Error = file.get_error()
		file.close()
		if read_error != OK:
			error_message = "Could not read %s: %s" % [relative_path, error_string(read_error)]
			return {"ok": false, "bytes": PackedByteArray(), "error": error_message}
		if operation == "backup" and _is_save_artifact(relative_path):
			backup_source_bytes[relative_path] = bytes.duplicate()
		return {"ok": true, "bytes": bytes, "error": ""}


	func write_bytes(
		relative_path: String,
		bytes: PackedByteArray,
		operation: String = "write"
	) -> Dictionary:
		var absolute_path: String = resolve_path(relative_path)
		if absolute_path.is_empty():
			return {"ok": false, "error": "Invalid isolated file path.", "uncertain": false}
		if should_fail("open") or should_fail(operation):
			error_message = "Injected %s failure while opening %s." % [operation, relative_path]
			return {"ok": false, "error": error_message, "uncertain": false}
		var parent_path: String = absolute_path.get_base_dir()
		var directory_error: Error = DirAccess.make_dir_recursive_absolute(parent_path)
		if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
			error_message = "Could not create directory for %s: %s" % [relative_path, error_string(directory_error)]
			return {"ok": false, "error": error_message, "uncertain": false}
		var file: FileAccess = FileAccess.open(absolute_path, FileAccess.WRITE)
		if file == null:
			error_message = "Could not open %s: %s" % [relative_path, error_string(FileAccess.get_open_error())]
			return {"ok": false, "error": error_message, "uncertain": false}
		file.store_buffer(bytes)
		var write_error: Error = file.get_error()
		file.flush()
		var flush_error: Error = file.get_error()
		file.close()
		if write_error != OK or flush_error != OK:
			error_message = "Could not write or flush %s." % relative_path
			return {"ok": false, "error": error_message, "uncertain": true}
		if should_fail("flush"):
			error_message = "Injected flush failure after writing %s." % relative_path
			return {"ok": false, "error": error_message, "uncertain": true}
		return {"ok": true, "error": "", "uncertain": false}


	func remove_file(relative_path: String) -> bool:
		var absolute_path: String = resolve_path(relative_path)
		if absolute_path.is_empty() or not FileAccess.file_exists(absolute_path):
			return false
		return DirAccess.remove_absolute(absolute_path) == OK


	func artifact_bytes() -> Dictionary:
		var result: Dictionary = {}
		for artifact: String in ["slot_a.json", "slot_b.json", "commit_a.json", "commit_b.json"]:
			if not file_exists(artifact):
				continue
			var read_result: Dictionary = read_bytes(artifact, "open")
			if bool(read_result.get("ok", false)):
				result[artifact] = read_result["bytes"]
		return result


	func backup_matches_originals(backup_path: String) -> bool:
		if backup_path.is_empty():
			return false
		for source_path: String in backup_source_bytes:
			var backup_path_for_file: String = "%s/%s" % [backup_path, source_path]
			var read_result: Dictionary = read_bytes(backup_path_for_file, "open")
			if (
				not bool(read_result.get("ok", false))
				or read_result.get("bytes") != backup_source_bytes[source_path]
			):
				return false
		return not backup_source_bytes.is_empty()


	func _is_save_artifact(relative_path: String) -> bool:
		return relative_path in ["slot_a.json", "slot_b.json", "commit_a.json", "commit_b.json"]


	func cleanup() -> bool:
		var allowed_root: String = ProjectSettings.globalize_path(TEST_ROOT).simplify_path()
		var allowed_prefix: String = allowed_root.trim_suffix("/") + "/"
		if not root_path.begins_with(allowed_prefix) or not DirAccess.dir_exists_absolute(root_path):
			return false
		return _remove_directory_tree(root_path)


	func _remove_directory_tree(directory_path: String) -> bool:
		var directory: DirAccess = DirAccess.open(directory_path)
		if directory == null:
			return false
		var file_names: PackedStringArray = directory.get_files()
		var directory_names: PackedStringArray = directory.get_directories()
		directory = null
		for file_name: String in file_names:
			var file_path: String = directory_path.path_join(file_name)
			if DirAccess.remove_absolute(file_path) != OK:
				return false
		for child_name: String in directory_names:
			var child_path: String = directory_path.path_join(child_name)
			if not _remove_directory_tree(child_path):
				return false
		return DirAccess.remove_absolute(directory_path) == OK
