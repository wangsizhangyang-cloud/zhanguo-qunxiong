extends SceneTree

## 无头自检：武将去职/策反时清理其在驻军与军团中的主将任职（不残留 AI 加成）；
## 调停成功写入史官纪事 `_chronicle`

func _init() -> void:
	call_deferred("_run")


func _pick_seed(limit: float) -> int:
	for s in range(1, 1000):
		seed(s)
		if randf() < limit:
			return s
	return 1


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null
	main._apply_player("QIN", false)
	await process_frame
	if main._tut_overlay != null:
		main._tut_overlay.visible = false
	var sc = main._statecraft
	var w = main._warfare
	var ok := true

	# 1) remove_general：驻军 + 独立军团主将同时清除，并记入 lost_generals
	var zhao_cap: String = w._capital_of("ZHAO")
	w.army_at(zhao_cap)["general"] = "廉颇"
	w.corps.append({"id": 900, "owner": "ZHAO", "location": zhao_cap, "troops": 500,
		"general": "廉颇", "ai": true})
	w.remove_general("廉颇")
	var r1_ok: bool = str(w.army_at(zhao_cap).get("general", "")) == "" \
		and str(w.corps[w.corps.size() - 1].get("general", "")) == "" \
		and w.lost_generals.has("廉颇")
	print("REMOVE_GENERAL_OK=", r1_ok)
	ok = ok and r1_ok

	# 2) 外交页策反武将成功：入招贤馆，且 AI 驻军/军团主将任职清空
	sc.gold = 5000.0
	sc.relations[sc.relation_key("QIN", "ZHAO")] = 100
	var target_g := ""
	for g in sc.nation_generals("ZHAO"):
		if str(g.get("name", "")) == "赵奢":
			target_g = "赵奢"
	if target_g == "":
		for g in sc.nation_generals("ZHAO"):
			if not w.lost_generals.has(str(g.get("name", ""))):
				target_g = str(g.get("name", ""))
				break
	w.army_at(zhao_cap)["general"] = target_g
	w.corps.append({"id": 901, "owner": "ZHAO", "location": zhao_cap, "troops": 300,
		"general": target_g, "ai": true})
	main._diplo_nation = "ZHAO"
	main._refresh_diplomacy_nations()
	var gi := -1
	for i in range(main._diplo_general_select.item_count):
		if str(main._diplo_general_select.get_item_metadata(i)) == target_g:
			gi = i
			break
	if gi >= 0:
		main._diplo_general_select.select(gi)
	var def_seed := _pick_seed(0.25)  # 成功率 0.08+100/350≈0.366
	seed(def_seed)
	main._on_diplo_action("defect_general")
	var corps_cleared := true
	for c in w.corps:
		if str(c.get("general", "")) == target_g:
			corps_cleared = false
	var r2_ok: bool = target_g != "" and sc.recruited_generals.has(target_g) \
		and str(w.army_at(zhao_cap).get("general", "")) == "" and corps_cleared
	print("DEFECT_GENERAL_OK=", r2_ok, " target=", target_g, " seed=", def_seed)
	ok = ok and r2_ok

	# 3) 请第三方调停成功 → 史官纪事增一条
	sc.gold = 5000.0
	sc.relations[sc.relation_key("QIN", "QI")] = 100
	sc.relations[sc.relation_key("QIN", "CHU")] = 100
	sc.trust["QI"] = 100.0
	sc.trust["CHU"] = 0.0
	main._diplo_nation = "CHU"
	main._refresh_diplomacy_nations()
	var mi := -1
	for i in range(main._diplo_mediator_select.item_count):
		if str(main._diplo_mediator_select.get_item_metadata(i)) == "QI":
			mi = i
			break
	if mi >= 0:
		main._diplo_mediator_select.select(mi)
	var chron_before: int = main._chronicle.size()
	var med_seed := _pick_seed(0.80)  # 成功率约 0.90
	seed(med_seed)
	main._on_diplo_action("mediate")
	var chron_ok: bool = main._chronicle.size() == chron_before + 1 \
		and str(main._chronicle[main._chronicle.size() - 1].get("text", "")).contains("调停")
	print("MEDIATE_CHRONICLE_OK=", chron_ok, " size=", main._chronicle.size())
	ok = ok and chron_ok

	# 4) 建军主将随军（原城不再重复任职）；并入驻军后主将回归；外交转入城邑清残留敌将
	var home_pid := ""
	for p in sc.player_provinces():
		if bool(p.get("cap", false)):
			home_pid = str(p.get("id", ""))
			break
	w.army_at(home_pid)["troops"] = 1000
	w.army_at(home_pid)["general"] = "白起"
	var mc: Dictionary = w.create_corps(home_pid, 300)
	var new_cid: int = int(mc.get("corps", {}).get("id", -1)) if bool(mc.get("ok", false)) else -1
	var transfer_ok: bool = new_cid >= 0 and str(w.army_at(home_pid).get("general", "")) == "" \
		and str(w.corps_by_id(new_cid).get("general", "")) == "白起"
	var mm: Dictionary = w.merge_corps(new_cid)
	var restore_ok: bool = bool(mm.get("ok", false)) and str(w.army_at(home_pid).get("general", "")) == "白起"
	w.army_at(home_pid)["general"] = "廉颇"
	w.sanitize_player_assignments()
	var sanitize_ok: bool = str(w.army_at(home_pid).get("general", "")) == ""
	print("GENERAL_TRANSFER_OK=", transfer_ok and restore_ok, " SANITIZE_OK=", sanitize_ok)
	ok = ok and transfer_ok and restore_ok and sanitize_ok

	SaveGame.clear()
	main.queue_free()
	await process_frame
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
