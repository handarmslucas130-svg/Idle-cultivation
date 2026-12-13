extends Node

## Frame stats tool. Attach to a Label or run as --script.
## Measures wall-clock intervals between _process() callbacks.
## Target: < 16.67 ms per frame at 60 FPS.

const WINDOW_SIZE := 120
const BUDGET_MS := 16.67

var samples_usec: Array[int] = []
var previous_usec: int = -1
var refresh_elapsed: float = 0.0
var min_ms: float = 9999.0
var max_ms: float = 0.0
var total_ms: float = 0.0
var frame_count: int = 0

func _process(delta: float) -> void:
	var now_usec := Time.get_ticks_usec()

	if previous_usec >= 0:
		var interval := now_usec - previous_usec
		samples_usec.append(interval)
		if samples_usec.size() > WINDOW_SIZE:
			samples_usec.pop_front()

		var ms := interval / 1000.0
		if ms < min_ms:
			min_ms = ms
		if ms > max_ms:
			max_ms = ms
		total_ms += ms
		frame_count += 1

	previous_usec = now_usec
	refresh_elapsed += delta

	if refresh_elapsed < 0.5 or samples_usec.is_empty():
		return
	refresh_elapsed = 0.0

	var total_usec := 0
	for s in samples_usec:
		total_usec += s
	var avg_ms := float(total_usec) / samples_usec.size() / 1000.0
	var observed_fps := 1000.0 / avg_ms if avg_ms > 0.0 else 0.0

	var report := "=== Frame Stats ===\n"
	report += "Observed FPS: %.1f\n" % observed_fps
	report += "Engine FPS: %d\n" % Engine.get_frames_per_second()
	report += "TIME_PROCESS: %.2f ms\n" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	report += "Avg frame: %.2f ms\n" % avg_ms
	report += "Min frame: %.2f ms\n" % min_ms
	report += "Max frame: %.2f ms\n" % max_ms
	report += "Budget: %.2f ms\n" % BUDGET_MS
	report += "Over budget: %s\n" % ("YES" if max_ms > BUDGET_MS else "NO")
	report += "Frames sampled: %d\n" % frame_count
	report += "=================="

	print(report)

	if self is Label:
		text = report