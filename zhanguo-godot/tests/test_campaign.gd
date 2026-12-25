extends SceneTree

## 无头自检：独立军团 / 多回合围城 / 补给 / 盟军 AI / 提案队列

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	var w = main._warfare
	sc.gold = 99999.0
	sc.food = 99999.0
	print("tabs=", main._tab.get_tab_count(), " corps_ui=", main._corps_list != null)
	# 找秦—敌邻接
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
	print("front=", from_pid, "->", to_pid)
	# 建军
	w.army_at(from_pid)["troops"] = 3200
	var cr = w.create_corps(from_pid, 1800)
	print("create=", cr.get("msg", ""))
	var cid := int(cr.get("corps", {}).get("id", -1)) if bool(cr.get("ok", false)) else -1
	print("corps=", cid, " count=", w.corps.size())
	# 围城
	var sr = w.start_siege_from_corps(cid, to_pid, "QIN")
	print("siege=", sr.get("msg", ""), " has=", w.sieges.has(to_pid))
	print("supply_net=", w._supply_network("QIN").size(), " line=", w._has_supply_line("QIN", to_pid), " cap=", w._capital_of("QIN"))
	for i in range(10):
		var reps = w.siege_tick()
		if not w.sieges.has(to_pid):
			print("siege_end_round=", i, " owner=", str(main._province_by_id[to_pid].get("owner", "")))
			break
	# 盟军独立军团
	var cap := ""
	for p in sc.provinces:
		if str(p.get("owner", "")) == "QIN" and bool(p.get("cap", false)):
			cap = str(p.get("id", ""))
			break
	w.add_allied("QI", cap, 500, 5)
	var allied_count := 0
	for c in w.corps:
		if bool(c.get("ai", false)):
			allied_count += 1
	print("allied_corps=", allied_count, " ai_reports=", w.allied_ai_turn().size())
	# 玩家不得指挥 AI 盟军军团（移动/解散/并入驻军/派将/围城）
	var allied_id := -1
	for c in w.corps:
		if bool(c.get("ai", false)):
			allied_id = int(c.get("id", -1))
			break
	var ai_guard_ok := false
	if allied_id >= 0:
		var ac: Dictionary = w.corps_by_id(allied_id)
		var aloc := str(ac.get("location", ""))
		var aloc_adj: Array = adj.get(aloc, [])
		var dest := str(aloc_adj[0]) if not aloc_adj.is_empty() else aloc
		ai_guard_ok = not bool(w.move_corps(allied_id, dest).get("ok", true)) \
			and not bool(w.disband_corps(allied_id).get("ok", true)) \
			and not bool(w.merge_corps(allied_id).get("ok", true)) \
			and not bool(w.assign_corps_general(allied_id, "").get("ok", true)) \
			and not bool(w.start_siege_from_corps(allied_id, to_pid, "QIN").get("ok", true))
	print("AI_CORPS_GUARD_OK=", ai_guard_ok)
	# 敌方 AI 围城军团不应被盟军逻辑误删/误报「盟军撤离」
	var enemy_c: Dictionary = w.spawn_corps("WEI", cap, 300, "魏武卒", "", true, 0)
	w.corps.append(enemy_c)
	var reports_ai: Array = w.allied_ai_turn()
	var enemy_kept: bool = not w.corps_by_id(int(enemy_c["id"])).is_empty()
	var bogus_ally_report := false
	for rr in reports_ai:
		if str(rr).contains("魏") and str(rr).contains("撤离"):
			bogus_ally_report = true
	w.corps.erase(enemy_c)
	var enemy_ai_ok: bool = enemy_kept and not bogus_ally_report
	print("ENEMY_AI_CORPS_OK=", enemy_ai_ok)
	# 敌方围城不得由玩家强攻/撤围
	w.sieges[cap] = {"attacker": "WEI", "corps_id": -1, "troops": 500, "unit": "魏武卒",
		"general": "", "rounds": 0, "supply": 100, "source": cap, "formation": "line",
		"coord": 1.0, "progress": 0.0, "wall": 100.0}
	var enemy_siege_guard: bool = not bool(w.assault_siege(cap).get("ok", true)) \
		and not bool(w.abandon_siege(cap).get("ok", true))
	# 缔结和约占城即解围
	var cancelled: int = w.cancel_sieges_by("WEI")
	var cancel_ok: bool = cancelled == 1 and not w.sieges.has(cap)
	print("ENEMY_SIEGE_GUARD_OK=", enemy_siege_guard, " CANCEL_SIEGE_OK=", cancel_ok)
	# 条约约束：同盟/互不侵犯期间 AI 不主动进攻玩家
	sc.set_treaty("ally", "QI", 12)
	sc.set_treaty("truce", "WEI", 8)
	var treaty_guard: bool = not w._ai_can_attack_player("QI") \
		and not w._ai_can_attack_player("WEI") and w._ai_can_attack_player("HAN")
	print("AI_TREATY_GUARD_OK=", treaty_guard)
	# 已亡之国的残存围城应自动解除，不得凭围城复国
	for p_w in sc.provinces:
		if str(p_w.get("owner", "")) == "WEI":
			p_w["owner"] = "QIN"
	w.sieges[cap] = {"attacker": "WEI", "corps_id": -1, "troops": 300, "unit": "魏武卒",
		"general": "", "rounds": 0, "supply": 100, "source": cap, "formation": "line",
		"coord": 1.0, "progress": 99.0, "wall": 100.0}
	var cap_owner_before := str(main._province_by_id[cap].get("owner", ""))
	w.siege_tick()
	var dead_siege_ok: bool = not w.sieges.has(cap) \
		and str(main._province_by_id[cap].get("owner", "")) == cap_owner_before
	print("DEAD_ATTACKER_SIEGE_OK=", dead_siege_ok)
	var guards_ok: bool = ai_guard_ok and enemy_siege_guard and cancel_ok and treaty_guard \
		and dead_siege_ok and enemy_ai_ok
	# 提案队列 + 反提案
	sc.relations[sc.relation_key("QIN", "HAN")] = 40
	sc.ai_gold["HAN"] = 10.0
	var props: Array = []
	for i in range(40):
		props = sc.generate_ai_proposals(6, w)
		if not props.is_empty():
			break
	print("queue=", sc.proposal_queue.size(), " props=", props.size())
	if not props.is_empty():
		var before: int = sc.proposal_queue.size()
		main._on_ai_proposal(0, false)
		print("after_reject_queue=", sc.proposal_queue.size(), " before=", before, " counter=", sc.proposal_queue[sc.proposal_queue.size() - 1].get("counter", false))
	# 回合推进
	main._on_end_turn()
	print("turn=", main._turn, " sieges=", w.sieges.size(), " corps=", w.corps.size())
	quit(0 if guards_ok else 1)
