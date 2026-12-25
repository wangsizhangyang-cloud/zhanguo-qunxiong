extends SceneTree

## 无头自检：信誉/背盟/阵型/兵种克制/盟军协同/战场视图

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	var w = main._warfare
	# 信誉与背盟
	sc.set_treaty("ally", "QI", 12)
	sc.record_event("QI", "gift", 8.0, "遣使赠礼")
	print("before_betray rep=", sc.reputation, " trust=", sc.get_trust("QI"))
	var br = sc.violate_treaty("QI")
	print("betray=", br.get("msg", ""), " rep=", sc.reputation, " trust=", sc.get_trust("QI"),
		" allied=", sc.is_allied("QI"), " mem=", sc.memory_summary("QI"))
	# 阵型 + 兵种克制 + 战场视图
	var adj: Dictionary = main._provinces_data.get("adj", {})
	var from_pid := ""
	var to_pid := ""
	for pid in adj.keys():
		var p = main._province_by_id.get(pid)
		if p == null or str(p.get("owner", "")) != "QIN":
			continue
		for q in adj[pid]:
			var qp = main._province_by_id.get(str(q))
			if qp != null and str(qp.get("owner", "")) not in ["QIN", "QI"]:
				from_pid = str(pid)
				to_pid = str(q)
				break
		if from_pid != "":
			break
	w.army_at(from_pid)["troops"] = 2400
	var r = w.attack(from_pid, to_pid, 1500, "wedge", 1.25)
	print("battle ok=", r.get("ok", false), " win=", r.get("win", false), " formation=", r.get("formation", ""),
		" counter=", r.get("counter", 0.0), " coord=", r.get("coord", 0.0))
	var bv = BattleView.new()
	bv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bv)
	bv.setup({"unit": str(r.get("atk_unit", "")), "troops": int(r.get("atk_troops", 0))},
		{"unit": str(r.get("def_unit", "")), "troops": int(r.get("def_troops", 0))},
		str(r.get("terrain", "平原")), str(r.get("formation", "line")), r)
	await process_frame
	print("battle_view_ready=", bv.is_inside_tree())
	# 盟军协同提案
	sc.set_treaty("ally", "QI", 12)
	sc.proposal_queue = [{"id": 1, "type": "ally_coord", "from": "QI", "target": to_pid,
		"text": "齐 请协同进攻", "turns_left": 3}]
	main._refresh_ai_proposals()
	main._on_ai_proposal(0, true)
	print("coordination=", sc.coordination, " bonus=", sc.coordination_bonus(to_pid))
	main._on_end_turn()
	print("turn=", main._turn, " rep=", sc.reputation)
	quit()
