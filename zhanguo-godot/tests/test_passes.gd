extends SceneTree

## 无头自检：关塞通行（据守加成）

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var w = main._warfare

	# 1) 关塞省提取：函谷 / 武关（省名即关）+ 成皋·荥阳（制）等
	var pass_ids: Array = w.pass_provs.keys()
	print("pass_count=", pass_ids.size(), " hangu=", pass_ids.has("hangu"), " wuguan=", pass_ids.has("wuguan"), " chenggao=", pass_ids.has("chenggao"))
	print("hangu_cities=", w.pass_provs.get("hangu", []))

	# 2) 加成函数
	var m1: float = w.pass_defense_mult("hangu", "WEI")
	print("target_pass_mult=", m1)
	var m2: float = w.pass_defense_mult("puban", "WEI")
	print("adjacent_pass_mult=", m2)
	var m3: float = w.pass_defense_mult("xianyang", "QIN")
	print("no_pass_mult=", m3)

	# 3) 战报显示「之固」：把函谷交给魏，再从邻省进攻
	var hangu_prov: Dictionary = w._province("hangu")
	hangu_prov["owner"] = "WEI"
	w.armies["hangu"] = {"troops": 600, "unit": "魏武卒", "general": ""}
	print("hangu_owner_after=", str(w._province("hangu").get("owner", "")))
	var from_pid := ""
	for q in (w._adj_map.get("hangu", []) as Array):
		if str(w._province(str(q)).get("owner", "")) == w.player:
			from_pid = str(q)
			break
	print("from=", from_pid)
	if from_pid != "":
		w.armies[from_pid] = {"troops": 3000, "unit": "秦锐士", "general": "白起"}
		var r: Dictionary = w.attack(from_pid, "hangu", 3000)
		var report := str(r.get("msg", "")) + "\n" + "\n".join((r.get("lines", []) as Array))
		print("r=", r)
		print("attack_ok=", bool(r.get("ok", false)), " has_pass_note=", report.contains("之固"), " win=", bool(r.get("win", false)))
	quit()
