extends SceneTree

## 无头自检：借道 / 假途灭虢

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var w = main._warfare
	var sc = main._statecraft

	# 1) 无路径时非相邻攻击被拒
	sc.gold = 5000.0
	var r0: Dictionary = w.attack("xianyang", "linzi", 500)
	print("no_route_blocked=", not bool(r0.get("ok", true)))

	# 2) 请借道：关系拉满，多次尝试直到成功
	var nid := "YUE"
	sc.add_relation(nid, 100)
	var ok := false
	for i in range(40):
		sc.gold = 5000.0
		var rp: Dictionary = sc.request_passage(nid)
		if bool(rp.get("ok", false)):
			ok = true
			break
	print("passage_ok=", ok, " turns=", int(sc.passages.get(nid, -1)))

	# 3) 假途灭虢情境：周控 yongyang+luoyi 两邻省，借周道攻 luoyi
	sc.passages["ZHOU"] = 8
	w._province("yongyang")["owner"] = "ZHOU"
	w._province("luoyi")["owner"] = "ZHOU"
	var route: Array = w._passage_route("xianyang", "luoyi", 4)
	print("route=", route, " mid_owner=", str(w._province(str(route[1])).get("owner", "")) if route.size() > 1 else "-")
	w.armies["luoyi"] = {"troops": 400, "unit": "车下属徒(春秋徒兵)", "general": ""}
	w.armies["xianyang"] = {"troops": 4000, "unit": "秦锐士", "general": "白起"}
	var ra: Dictionary = w.attack("xianyang", "luoyi", 4000)
	var report := str(ra.get("msg", "")) + "\n" + "\n".join((ra.get("lines", []) as Array))
	print("remote_attack_ok=", bool(ra.get("ok", false)), " has_route_note=", report.contains("借道行军"))
	print("breach_in_report=", report.contains("假道伐虢"), " win=", bool(ra.get("win", false)))
	print("rep_down=", sc.reputation < 45.0, " zhou_trust_down=", sc.get_trust("ZHOU") < 0.0, " passage_revoked=", not sc.passages.has("ZHOU"))
	quit()
