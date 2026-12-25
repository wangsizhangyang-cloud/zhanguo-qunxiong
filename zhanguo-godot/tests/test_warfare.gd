extends SceneTree

## 无头自检：征兵 / 调兵 / 派将 / 攻城 / 盟军 / AI 提案

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	var w = main._warfare
	print("warfare=", w != null, " tabs=", main._tab.get_tab_count())
	# 找一座秦城与一座相邻敌城
	var adj: Dictionary = main._provinces_data.get("adj", {})
	var from_pid := ""
	var to_pid := ""
	for pid in adj.keys():
		var p = main._province_by_id.get(pid)
		if p == null or str(p.get("owner", "")) != "QIN":
			continue
		for q in adj[pid]:
			var qp = main._province_by_id.get(str(q))
			if qp != null and str(qp.get("owner", "")) != "QIN":
				from_pid = str(pid)
				to_pid = str(q)
				break
		if from_pid != "":
			break
	print("from=", from_pid, " to=", to_pid)
	if from_pid == "":
		quit(1)
		return
	# 兵力不足的无效进攻不得触发背盟/扣信誉
	var to_nid := str(main._province_by_id.get(to_pid, {}).get("owner", ""))
	sc.set_treaty("ally", to_nid, 12)
	var rep_before := float(sc.reputation)
	var r_bad: Dictionary = w.attack(from_pid, to_pid, 50)
	var invalid_attack_ok: bool = not bool(r_bad.get("ok", true)) and sc.is_allied(to_nid) \
		and absf(float(sc.reputation) - rep_before) < 0.001
	sc.treaties.erase("ally:QIN:%s" % to_nid)
	sc.treaties.erase("ally:%s:QIN" % to_nid)
	print("INVALID_ATTACK_TREATY_OK=", invalid_attack_ok)
	if not invalid_attack_ok:
		quit(1)
		return
	# O(1) 缓存与相邻调兵约束
	var non_adj := ""
	for p in main._provinces:
		var pid_n := str(p.get("id", ""))
		if str(p.get("owner", "")) == "QIN" and pid_n != from_pid \
				and not (adj.get(from_pid, []) as Array).has(pid_n):
			non_adj = pid_n
			break
	var cache_ok: bool = str(w._province(from_pid).get("id", "")) == from_pid \
		and not w.unit_data("秦锐士").is_empty() and not w.general_data("白起").is_empty()
	var move_blocked: bool = non_adj != "" and not bool(w.move(from_pid, non_adj, 100).get("ok", true))
	print("CACHE_OK=", cache_ok, " MOVE_BLOCKED=", move_blocked)
	if not cache_ok or not move_blocked:
		quit(1)
		return
	# 都城陷落后 _capital_of 应退守行在（不能返回空导致 AI 停摆）
	var ai_nid := ""
	for nid in sc.nations.keys():
		if str(nid) != "QIN" and sc.province_count(str(nid)) >= 2:
			ai_nid = str(nid)
			break
	var cap_fallback_ok := false
	if ai_nid != "":
		var ai_cap: String = str(w._capital_of(ai_nid))
		var old_owner: String = str(main._province_by_id[ai_cap].get("owner", ""))
		main._province_by_id[ai_cap]["owner"] = "QIN"
		cap_fallback_ok = w._capital_of(ai_nid) != "" and sc.province_count(ai_nid) >= 1
		main._province_by_id[ai_cap]["owner"] = old_owner
	print("CAP_FALLBACK_OK=", cap_fallback_ok, " ai=", ai_nid)
	if not cap_fallback_ok:
		quit(1)
		return
	sc.gold = 99999.0
	sc.food = 99999.0
	var a = w.army_at(from_pid)
	var before := int(a["troops"])
	print("recruit=", w.recruit(from_pid, "秦锐士", 300))
	print("troops_before=", before, " after=", int(w.army_at(from_pid)["troops"]))
	print("assign=", w.assign_general(from_pid, "白起"))
	print("general=", str(w.army_at(from_pid)["general"]))
	# 盟军 800 作为独立军团进驻，强攻
	w.add_allied("QI", from_pid, 800, 5)
	var allied_n := 0
	for c in w.corps:
		if bool(c.get("ai", false)):
			allied_n += 1
	print("allied_corps=", allied_n)
	w.army_at(from_pid)["troops"] = 3000
	var r = w.attack(from_pid, to_pid, 2500)
	print("attack_ok=", bool(r.get("ok", false)), " win=", bool(r.get("win", false)))
	print("report=", str(r.get("msg", "")))
	print("owner_after=", str(main._province_by_id[to_pid].get("owner", "")))
	# AI 提案：构造三条，测试接受/拒绝
	sc.proposal_queue = [
		{"id": 1, "type": "alliance", "from": "HAN", "text": "韩 请结盟", "turns_left": 3},
		{"id": 2, "type": "surrender", "from": "HAN", "text": "韩 请降", "turns_left": 3},
		{"id": 3, "type": "defect", "from": "LU", "target": "内史腾", "text": "鲁 请内史腾", "turns_left": 3}
	]
	main._refresh_ai_proposals()
	main._on_ai_proposal(0, true)
	print("alliance=", sc.is_allied("HAN"))
	main._on_ai_proposal(0, true)
	print("surrender_han_left=", sc.province_count("HAN"))
	main._on_ai_proposal(0, true)
	print("lost_generals=", w.lost_generals)
	# 请盟军：应在我方都城出现盟军
	sc.set_treaty("ally", "QI", 12)
	main._diplo_nation = "QI"
	var gold_before_aid := float(sc.gold)
	main._on_diplo_action("aid")
	var aid_cost_ok: bool = absf((gold_before_aid - float(sc.gold)) - float(Statecraft.ACTION_COST["aid"])) < 0.01
	var cap_pid := ""
	for p in sc.provinces:
		if str(p.get("owner", "")) == "QIN" and bool(p.get("cap", false)):
			cap_pid = str(p.get("id", ""))
			break
	var aid_corps := 0
	for c in w.corps:
		if bool(c.get("ai", false)) and str(c.get("location", "")) == cap_pid:
			aid_corps += 1
	print("aid_allied=", aid_corps, " AID_COST_OK=", aid_cost_ok)
	if not aid_cost_ok or aid_corps < 1:
		quit(1)
		return
	# 回合推进
	main._on_end_turn()
	print("turn=", main._turn, " gold=", int(sc.gold), " player_provs=", sc.province_count("QIN"))
	quit()
