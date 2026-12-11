extends RefCounted
class_name Milestones


func describe(progress: Dictionary) -> String:
	var completed: Array = progress["milestone_completion"]
	if bool(progress["badge_awarded"]):
		return "BADGE EARNED!"
	if not bool(completed[0]):
		return "1/3: Generate a seed."
	if not bool(completed[1]):
		return "2/3: Merge two seeds."
	return "3/3: Merge two sprouts."
