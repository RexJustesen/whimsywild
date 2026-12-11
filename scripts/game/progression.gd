extends RefCounted
class_name Progression


func apply_action(progress: ProgressState, action: Dictionary) -> Dictionary:
	var milestone: int = -1
	if action.get("status") == "generated" and action.get("item_id") == "moonflower_seed":
		milestone = 0
	elif action.get("status") == "merged":
		match str(action.get("item_id", "")):
			"moonflower_sprout":
				milestone = 1
			"moonflower_bloom":
				milestone = 2
	var completed: Array[int] = []
	var data: Dictionary = progress.to_data()
	if milestone >= 0:
		var flags: Array = data["milestone_completion"]
		for index: int in range(milestone + 1):
			if not bool(flags[index]):
				flags[index] = true
				completed.append(index)
		data["badge_awarded"] = bool(flags[2])
		if not progress.load_data(data):
			return {"ok": false, "error": progress.error_message}
	return {
		"ok": true,
		"completed": completed,
		"badge_awarded": completed.has(2)
	}
