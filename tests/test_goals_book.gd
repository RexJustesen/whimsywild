extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("goals_book", errors)
	if context.is_empty():
		failures.append_array(errors)
	else:
		var session: GameSession = context["session"]
		var book: GoalsBook = GoalsBook.new()
		book.configure(session, "nursery")
		var current: Dictionary = session.current_goal("nursery")
		if current.is_empty() or book.current_label.text.is_empty() or book.progress_label.text.is_empty():
			failures.append("goals book: current goal and progress were not displayed.")
		var list_count: int = session.goal_list("nursery").size()
		if list_count < 1 or not book.list_label.text.contains("[ ]"):
			failures.append("goals book: the goal list or done flags were not shown.")
		book.free()
		session.finish_writer()
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": 1, "failures": failures}
