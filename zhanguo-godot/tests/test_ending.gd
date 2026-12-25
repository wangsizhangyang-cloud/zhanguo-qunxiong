extends SceneTree

## 无头自检：灭国编年 + 天下一统结算（含史证引文与史官纪事）

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var ok := true
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft

	# 1) 灭一国 → 编年记录
	var first_other := ""
	for nid in sc.nations.keys():
		if str(nid) != sc.player:
			first_other = str(nid)
			break
	for p in sc.provinces:
		if str(p.get("owner", "")) == first_other:
			p["owner"] = sc.player
	main._check_annexation()
	var annal_one: bool = main._annals.size() == 1
	print("annals_one=", annal_one, " name=", str(main._annals[0].get("name", "")) if main._annals.size() > 0 else "-")
	ok = ok and annal_one

	# 2) 灭全部 → ending overlay 可见（带一条史官纪事）
	main._chronicle.append({"turn": 2, "text": "居中斡旋：赵与楚修好"})
	for p2 in sc.provinces:
		if str(p2.get("owner", "")) != sc.player:
			p2["owner"] = sc.player
	main._check_annexation()
	var annal_more: bool = main._annals.size() >= 2
	var ending_visible: bool = main._ending_overlay != null and main._ending_overlay.visible
	print("annals_more=", annal_more, " ending_visible=", ending_visible)
	ok = ok and annal_more and ending_visible

	var rich = null
	if main._ending_overlay != null:
		for c in main._ending_overlay.get_children():
			if c is RichTextLabel:
				rich = c
				break
	var quote_ok := false
	var annals_ok := false
	var chron_ok := false
	if rich != null:
		var txt := str(rich.text)
		quote_ok = txt.contains("初并天下为三十六郡") and txt.contains("六王咸伏其辜")
		annals_ok = txt.contains("灭国编年")
		chron_ok = txt.contains("史官纪事") and txt.contains("居中斡旋")
		print("quote_shihuang_liuwang=", quote_ok)
		print("annals_listed=", annals_ok, " chron_listed=", chron_ok)
	ok = ok and quote_ok and annals_ok and chron_ok

	SaveGame.clear()
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
