extends SceneTree

## 无头自检：
## 1) 武将与文官严格分开（武将带兵/不可治城，文官治城创收/不可带兵）
## 2) 初始所在城邑按历史考据落位
## 3) 每回合只能移动 1 座城，跨多城调任需逐回合行进抵达后方能就任

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null
	main._apply_player("QIN", false)

	var sc = main._statecraft
	var w = main._warfare

	var gens: Array = w.player_generals()
	var offs: Array = sc.player_officials()
	var overlap := false
	for g in gens:
		if offs.has(g):
			overlap = true
			break
	print("GENS_COUNT=", gens.size(), " OFFS_COUNT=", offs.size(), " NO_OVERLAP=", not overlap)

	# 1) 验证历史初始驻地
	var hist_ok: bool = (
		w.general_location("白起") == "yong"
		and w.general_location("王翦") == "pinyang"
		and w.general_location("蒙恬") == "beidi"
		and w.general_location("司马错") == "chengdu"
		and sc.official_location("商鞅") == "yongyang"
		and sc.official_location("百里奚") == "yong"
		and sc.official_location("魏冉") == "wuguan"
		and sc.official_location("李斯") == "xianyang"
	)
	print("HIST_LOC_OK=", hist_ok,
		" 白起@", w.general_location("白起"),
		" 王翦@", w.general_location("王翦"),
		" 司马错@", w.general_location("司马错"),
		" 商鞅@", sc.official_location("商鞅"),
		" 魏冉@", sc.official_location("魏冉"))

	# 2) 武将可带兵（白起自雍行1城至咸阳当回合就任；同回合再调北地因移动力耗尽需下回合）
	var r_gen_ok: Dictionary = w.assign_general("xianyang", "白起")
	var baiqi_arrived_1hop: bool = bool(r_gen_ok.get("ok", false)) and not bool(r_gen_ok.get("in_transit", true)) and str(w.army_at("xianyang")["general"]) == "白起"
	var r_gen_same_turn: Dictionary = w.assign_general("beidi", "白起")
	var blocked_second_hop: bool = bool(r_gen_same_turn.get("in_transit", false)) and int(r_gen_same_turn.get("eta", 0)) == 1
	var r_off_lead_fail: Dictionary = w.assign_general("xianyang", "商鞅")
	print("GEN_1HOP_OK=", baiqi_arrived_1hop, " BLOCKED_2ND_HOP_SAME_TURN=", blocked_second_hop, " OFF_LEAD_BLOCKED=", not bool(r_off_lead_fail.get("ok", true)))

	# 3) 文官可治城创收（卸任咸阳守臣后重新任命李斯，再从栎阳调商鞅行1城至蓝田就任），武将不可治城
	var r_gen_gov_fail: Dictionary = sc.assign_official("xianyang", "白起")
	sc.assign_official("xianyang", "")
	sc.assign_official("yongyang", "")
	var inc_empty: Dictionary = sc.income()
	var pp_empty: float = float(sc.mods().get("ppTurn", 0.0))

	var r_off_gov_ok: Dictionary = sc.assign_official("xianyang", "商鞅")
	var inc_one: Dictionary = sc.income()
	var pp_one: float = float(sc.mods().get("ppTurn", 0.0))
	var yield_up: bool = int(inc_one["gold"]) > int(inc_empty["gold"]) and int(inc_one["food"]) > int(inc_empty["food"]) and pp_one > pp_empty
	print("GEN_GOV_BLOCKED=", not bool(r_gen_gov_fail.get("ok", true)),
		" OFF_GOV_OK=", r_off_gov_ok.get("ok", false) and not bool(r_off_gov_ok.get("in_transit", true)),
		" YIELD_UP=", yield_up, " gold:", inc_empty["gold"], "->", inc_one["gold"])

	# 4) 跨多城调任：司马错（成都 -> 咸阳，距3城）与 魏冉（武关 -> 北地，距3城），每回合仅移动 1 城
	var r_sima: Dictionary = w.assign_general("xianyang", "司马错")
	var r_weiran: Dictionary = sc.assign_official("beidi", "魏冉")
	var step0_ok: bool = bool(r_sima.get("in_transit", false)) and int(r_sima.get("eta", 0)) == 2 \
		and bool(r_weiran.get("in_transit", false)) and int(r_weiran.get("eta", 0)) == 2 \
		and str(w.army_at("xianyang")["general"]) != "司马错" and sc.official_at("beidi") != "魏冉"
	print("MULTI_HOP_START_OK=", step0_ok, " sima_loc=", w.general_location("司马错"), " weiran_loc=", sc.official_location("魏冉"))

	main._on_end_turn()
	var step1_ok: bool = w.general_transit.has("司马错") and sc.official_transit.has("魏冉")
	print("MULTI_HOP_TURN1_OK=", step1_ok, " sima_loc=", w.general_location("司马错"), " weiran_loc=", sc.official_location("魏冉"))

	main._on_end_turn()
	var step2_ok: bool = str(w.army_at("xianyang")["general"]) == "司马错" and sc.official_at("beidi") == "魏冉"
	print("MULTI_HOP_ARRIVED_OK=", step2_ok, " xianyang_gen=", w.army_at("xianyang")["general"], " beidi_off=", sc.official_at("beidi"))

	var all_ok: bool = (not overlap) and hist_ok and baiqi_arrived_1hop and blocked_second_hop \
		and (not bool(r_off_lead_fail.get("ok", true))) and (not bool(r_gen_gov_fail.get("ok", true))) \
		and yield_up and step0_ok and step1_ok and step2_ok
	print("PASS" if all_ok else "FAIL")
	quit(0 if all_ok else 1)
