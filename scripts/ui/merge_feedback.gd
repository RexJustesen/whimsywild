extends Node
class_name MergeFeedback

signal feedback_changed(kind: String, message: String, revision: int)

const SAMPLE_RATE: int = 22050
const TONE_DURATION_SECONDS: float = 0.18
const TWO_PI: float = TAU

var last_kind: String = ""
var last_message: String = ""
var revision: int = 0
var audio_player: AudioStreamPlayer


func _ready() -> void:
	audio_player = AudioStreamPlayer.new()
	audio_player.name = "GeneratedMergeTone"
	audio_player.stream = build_merge_tone()
	add_child(audio_player)


func report_merge(item_name: String) -> void:
	_publish("merge", "MERGE! Created %s." % item_name)
	if audio_player != null:
		audio_player.play()


func report_rejection(message: String) -> void:
	_publish("rejected", "NOT MERGED — %s" % message)


func report_board_full(message: String) -> void:
	_publish("board_full", "BOARD FULL — %s" % message)


func report_fulfilled(message: String) -> void:
	_publish("fulfilled", "REQUEST COMPLETE! %s" % message)
	if audio_player != null:
		audio_player.play()


func report_request_blocked(message: String) -> void:
	_publish("rejected", "NOT YET — %s" % message)


func report_sent(message: String) -> void:
	_publish("sent", "SENT — %s" % message)
	if audio_player != null:
		audio_player.play()


func report_tray_full(message: String) -> void:
	_publish("tray_full", "TRAY FULL — %s" % message)


func report_installed(message: String) -> void:
	_publish("installed", "UPGRADE INSTALLED — %s" % message)
	if audio_player != null:
		audio_player.play()


func report_message(message: String) -> void:
	_publish("message", message)


func build_merge_tone() -> AudioStreamWAV:
	var sample_count: int = int(SAMPLE_RATE * TONE_DURATION_SECONDS)
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(sample_count * 2)
	var phase: float = 0.0
	for index: int in range(sample_count):
		var progress: float = float(index) / float(sample_count)
		var frequency: float = lerpf(660.0, 1100.0, progress)
		phase += TWO_PI * frequency / float(SAMPLE_RATE)
		var envelope: float = (1.0 - progress) * minf(progress * 18.0 + 0.1, 1.0)
		var sample_value: float = sin(phase) * envelope * 0.42
		samples.encode_s16(index * 2, int(sample_value * 32767.0))

	var tone: AudioStreamWAV = AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = SAMPLE_RATE
	tone.stereo = false
	tone.data = samples
	return tone


func _publish(kind: String, message: String) -> void:
	last_kind = kind
	last_message = message
	revision += 1
	feedback_changed.emit(kind, message, revision)
