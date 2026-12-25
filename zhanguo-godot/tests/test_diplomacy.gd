extends SceneTree

## 无头自检：劝降 / 策反 / 离间 / 盟军

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	sc.gold = 99999.0
	sc.food = 99999.0
	# 秦与魏接壤；取一座魏城
	var adj: Dictionary = main._provinces_data.get("adj", {})
	var target_prov := ""
	for pid in adj.keys():
		var p = main._province_by_id.get(pid)
		if p == null or str(p.get("owner", "")) != "QIN":
			continue
		for q in adj[pid]:
			var qp = main._province_by_id.get(str(q))
			if qp != null and str(qp.get("owner", "")) == "WEI":
				target_prov = str(q)
				break
		if target_prov != "":
			break
	print("target_prov=", target_prov)
	if target_prov == "":
		quit(1)
		return
	sc.relations[sc.relation_key("QIN", "WEI")] = 100
	sc.policies["espionage"] = {"left": 3}
	var def_ok := false
	for i in range(80):
		var r = sc.defect_province("WEI", target_prov)
		if bool(r["ok"]):
			print("defect=", r["msg"], " i=", i)
			def_ok = true
			break
	print("defect_ok=", def_ok, " owner=", str(main._province_by_id[target_prov].get("owner", "")))
	# 策反武将（魏：吴起）
	var gen_ok := false
	for i in range(80):
		var r = sc.defect_general("WEI", "吴起")
		if bool(r["ok"]):
			print("general=", r["msg"], " i=", i)
			gen_ok = true
			break
	print("general_ok=", gen_ok, " recruited=", sc.recruited_generals)
	# 劝降：把魏国打到只剩 1 城（测试用）
	var wei_provs: Array = []
	for p in main._provinces:
		if str(p.get("owner", "")) == "WEI":
			wei_provs.append(p)
	for i in range(maxi(0, wei_provs.size() - 1)):
		wei_provs[i]["owner"] = "QIN"
	sc.relations[sc.relation_key("QIN", "WEI")] = 100
	var sur_ok := false
	for i in range(80):
		var r = sc.surrender("WEI")
		if bool(r["ok"]):
			print("surrender=", r["msg"], " i=", i)
			sur_ok = true
			break
	print("surrender_ok=", sur_ok, " wei_left=", sc.province_count("WEI"))
	# 离间与盟军
	sc.relations[sc.relation_key("QIN", "QI")] = 100
	print("sow=", sc.sow("QI"))
	sc.set_treaty("ally", "QI", 12)
	print("aid=", sc.aid("QI"))
	main._map_view.queue_redraw()
	quit()
