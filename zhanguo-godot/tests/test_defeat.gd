extends SceneTree

## 无头自检：社稷倾覆（败亡结局）——回合开始败亡 + 回合内失尽诸城即时败亡

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var ok := true
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	# 诸城全失 → 结束回合入口即触发败亡（过秦论 + 社稷为墟双史证）
	for p in sc.provinces:
		if str(p.get("owner", "")) == sc.player:
			p["owner"] = "WEI"
	sc.add_relation("WEI", 100)  # 避免开战分支干扰败亡判定
	main._on_end_turn()
	var visible_ok: bool = main._ending_overlay != null and main._ending_overlay.visible
	var rich = null
	for c in main._ending_overlay.get_children():
		if c is RichTextLabel:
			rich = c
			break
	var quote_ok := false
	var restart_ok := false
	if rich != null:
		var txt := str(rich.text)
		quote_ok = txt.contains("仁义不施而攻守之势异也") and txt.contains("社稷为墟")
		restart_ok = main._ending_overlay.get_children().any(func(c2): return c2 is Button and str(c2.text) == "再启一局")
	print("DEFEAT_VISIBLE=", visible_ok, " QUOTES=", quote_ok, " RESTART_BTN=", restart_ok)
	ok = ok and visible_ok and quote_ok and restart_ok
	main.queue_free()
	await process_frame

	# 回合内失尽诸城：_check_annexation 应即时判败（不必等下次结束回合）
	var main2 = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main2)
	await process_frame
	await process_frame
	var sc2 = main2._statecraft
	for p in sc2.provinces:
		if str(p.get("owner", "")) == sc2.player:
			p["owner"] = "WEI"
	main2._check_annexation()
	var mid_ok: bool = main2._ending_overlay != null and main2._ending_overlay.visible
	print("MIDTURN_DEFEAT_OK=", mid_ok)
	ok = ok and mid_ok
	main2.queue_free()
	await process_frame

	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
