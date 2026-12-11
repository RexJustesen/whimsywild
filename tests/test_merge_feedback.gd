extends RefCounted

const FEEDBACK_PATH: String = "res://scripts/ui/merge_feedback.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	var feedback_script: Script = load(FEEDBACK_PATH) as Script if ResourceLoader.exists(FEEDBACK_PATH) else null

	tests_run += 1
	_test_merge_and_rejection_are_distinguishable(feedback_script, failures)
	tests_run += 1
	_test_generated_tone_has_audio_samples(feedback_script, failures)
	tests_run += 1
	_test_merge_action_starts_the_placeholder_audio(feedback_script, failures)

	return {
		"tests_run": tests_run,
		"failures": failures
	}


func _test_merge_and_rejection_are_distinguishable(feedback_script: Script, failures: Array[String]) -> void:
	var feedback: Variant = _new_feedback(feedback_script, failures, "distinct feedback")
	if feedback == null:
		return
	feedback.call("report_merge", "Moonflower Sprout")
	var success_message: String = str(feedback.get("last_message"))
	var success_kind: String = str(feedback.get("last_kind"))
	feedback.call("report_rejection", "items do not match")
	if success_kind != "merge" or not success_message.contains("MERGE"):
		failures.append("distinct feedback: successful merges must have explicit non-color text.")
	if feedback.get("last_kind") != "rejected" or not str(feedback.get("last_message")).contains("NOT MERGED"):
		failures.append("distinct feedback: rejections must differ textually from successful merges.")
	feedback.free()


func _test_generated_tone_has_audio_samples(feedback_script: Script, failures: Array[String]) -> void:
	var feedback: Variant = _new_feedback(feedback_script, failures, "generated audio")
	if feedback == null:
		return
	var tone: Variant = feedback.call("build_merge_tone")
	if not tone is AudioStreamWAV:
		failures.append("generated audio: merge feedback must provide an in-memory WAV stream.")
		feedback.free()
		return
	var wav: AudioStreamWAV = tone
	if wav.mix_rate != 22050 or wav.format != AudioStreamWAV.FORMAT_16_BITS:
		failures.append("generated audio: expected a supported 16-bit, 22050 Hz placeholder stream.")
	if wav.data.size() < 2000:
		failures.append("generated audio: placeholder tone must contain nontrivial generated sample data.")
	else:
		var has_audible_sample: bool = false
		for offset: int in range(0, wav.data.size(), 2):
			if wav.data.decode_s16(offset) != 0:
				has_audible_sample = true
				break
		if not has_audible_sample:
			failures.append("generated audio: placeholder sample data is silent.")
	feedback.free()


func _test_merge_action_starts_the_placeholder_audio(feedback_script: Script, failures: Array[String]) -> void:
	var feedback: Variant = _new_feedback(feedback_script, failures, "merge audio trigger")
	if feedback == null:
		return
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		failures.append("merge audio trigger: the test requires the headless SceneTree runner.")
		feedback.free()
		return
	tree.root.add_child(feedback)
	feedback.call("report_merge", "Moonflower Sprout")
	var player: Variant = feedback.get("audio_player")
	if player == null or not bool(player.get("playing")):
		failures.append("merge audio trigger: a successful merge did not start its generated audio.")
	if player != null:
		player.stop()
	feedback.free()


func _new_feedback(feedback_script: Script, failures: Array[String], test_name: String) -> Variant:
	if feedback_script == null:
		failures.append("%s: MergeFeedback implementation is not present yet." % test_name)
		return null
	return feedback_script.new()
