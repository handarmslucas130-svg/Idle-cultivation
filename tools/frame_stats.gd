extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path := args[0] if args.size() > 0 else "res://scenes/main.tscn"
	var frames := int(args[1]) if args.size() > 1 else 600
	var budget_ms := float(args[2]) if args.size() > 2 else 16.6
	OS.low_processor_usage_mode_sleep_usec = 0
	root.add_child(load(scene_path).instantiate())
	for i in 60:
		await process_frame
	var ms := PackedFloat64Array()
	var last := Time.get_ticks_usec()
	for i in frames:
		await process_frame
		var now := Time.get_ticks_usec()
		ms.append((now - last) / 1000.0)
		last = now
	ms.sort()
	var avg := 0.0
	for v in ms:
		avg += v / ms.size()
	var p95 := ms[int(ms.size() * 0.95)]
	var p99 := ms[int(ms.size() * 0.99)]
	var over := ms.size() - ms.bsearch(budget_ms, false)
	print("FRAME avg=%.2fms p95=%.2fms p99=%.2fms max=%.2fms over_budget=%d/%d"
			% [avg, p95, p99, ms[-1], over, ms.size()])
	quit(1 if p95 > budget_ms else 0)