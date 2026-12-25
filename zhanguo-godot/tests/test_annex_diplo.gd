extends SceneTree

## 无头自检：非战斗吞并（接受 AI 请降 / 玩家策反最后一城）即时写入灭国编年并触发结局

func _init() -> void:
	call_deferred("_run")


func _free_overlay(main) -> void:
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null


func _has_annal(main, nid: String) -> bool:
	for a in main._annals:
		if str(a.get("nation", "")) == nid:
			return true
	return false


func _run() -> void:
	var ok := true

	# —— 路径一：接受 AI 请降提案 ——
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_free_overlay(main)
	main._apply_player("QIN", false)
	await process_frame
	var sc = main._statecraft
	# 玩家占尽除燕之外的城；燕仅余都城
	for p in main._provinces:
		if str(p.get("owner", "")) != "YAN":
			p["owner"] = "QIN"
	# 降前先挂上与燕的条约/承诺/借道/协同，验证归附后一并清理
	sc.set_treaty("ally", "YAN", 12)
	sc.add_commitment("YAN", "ally", 12)
	sc.passages["YAN"] = 4
	sc.coordination = {"ally": "YAN", "target": "puban", "turns": 3}
	sc.proposal_queue = [{"type": "surrender", "from": "YAN", "id": 1, "turns_left": 3,
		"counter": false, "text": "燕遣使请降"}]
	main._on_ai_proposal(0, true)
	await process_frame
	var a1: bool = _has_annal(main, "YAN") and main._annals.size() >= 1
	var e1: bool = main._ending_overlay != null and main._ending_overlay.visible
	var q1: bool = sc.province_count("YAN") == 0
	var c1: bool = not sc.is_allied("YAN") and not sc.commitments.has("YAN") \
		and not sc.passages.has("YAN") and sc.coordination.is_empty()
	print("AI_SURRENDER annal=", a1, " ending=", e1, " annexed=", q1, " cleaned=", c1)
	ok = ok and a1 and e1 and q1 and c1
	main.queue_free()
	await process_frame
	SaveGame.clear()

	# —— 路径二：玩家策反其最后一城（外交页 on_action 按钮路径） ——
	var main2 = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main2)
	await process_frame
	await process_frame
	_free_overlay(main2)
	main2._apply_player("QIN", false)
	await process_frame
	var sc2 = main2._statecraft
	# 留鲁国一城，其余归秦；把鲁都的邻城全部设为秦以保接壤
	var lu_pid := ""
	for p in main2._provinces:
		if str(p.get("owner", "")) == "LU":
			lu_pid = str(p.get("id", ""))
			break
	for p in main2._provinces:
		p["owner"] = "QIN"
	# 只留鲁国这一城（其余鲁城亦归秦，保证策反后鲁即灭国）
	for p in main2._provinces:
		if str(p.get("id", "")) == lu_pid:
			p["owner"] = "LU"
			break
	sc2.ai_stability["LU"] = 0.0
	sc2.relations[sc2.relation_key("QIN", "LU")] = 100
	sc2.gold = 5000.0
	main2._warfare.army_at(lu_pid)["general"] = "曹沫"  # 鲁将驻守献城，转属后应清理其任职
	# 选一个首个 randf() 小于 0.40 的种子，确保策反成功率（≥0.47）命中
	var chosen_seed := -1
	for s in range(1, 500):
		seed(s)
		if randf() < 0.40:
			chosen_seed = s
			break
	seed(chosen_seed)
	main2._diplo_nation = "LU"
	main2._refresh_diplomacy_nations()
	await process_frame
	if main2._diplo_province_select != null:
		main2._diplo_province_select.select(0)
	main2._on_diplo_action("defect_province")
	await process_frame
	var a2: bool = _has_annal(main2, "LU") and main2._annals.size() >= 1
	var e2: bool = main2._ending_overlay != null and main2._ending_overlay.visible
	var q2: bool = sc2.province_count("LU") == 0
	var g2: bool = str(main2._warfare.army_at(lu_pid).get("general", "")) == ""
	print("PLAYER_DEFECT seed=", chosen_seed, " annal=", a2, " ending=", e2, " annexed=", q2, " foreign_gen_cleared=", g2)
	ok = ok and a2 and e2 and q2 and g2

	main2.queue_free()
	await process_frame
	SaveGame.clear()

	# —— 路径三：战术破城（_on_tactical_finished）夺其最后一城 ——
	var main3 = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main3)
	await process_frame
	await process_frame
	_free_overlay(main3)
	main3._apply_player("QIN", false)
	await process_frame
	if main3._tut_overlay != null:
		main3._tut_overlay.visible = false
	var sc3 = main3._statecraft
	var lu3_pid := ""
	for p in main3._provinces:
		if str(p.get("owner", "")) == "LU":
			lu3_pid = str(p.get("id", ""))
			break
	for p in main3._provinces:
		p["owner"] = "QIN"
	for p in main3._provinces:
		if str(p.get("id", "")) == lu3_pid:
			p["owner"] = "LU"
			break
	# 找一个与 LU 相邻的我方城作为出发城
	var from3 := ""
	for q in (main3._provinces_data.get("adj", {}).get(lu3_pid, []) as Array):
		if str(main3._province_by_id.get(str(q), {}).get("owner", "")) == "QIN":
			from3 = str(q)
			break
	main3._warfare.army_at(from3)["troops"] = 600
	main3._tac_from = from3
	main3._tac_to = lu3_pid
	main3._tac_send = 300
	main3._on_tactical_finished({"win": true, "atk_survivors": 220, "def_survivors": 0, "summary": "测试破城"})
	await process_frame
	var a3: bool = _has_annal(main3, "LU") and main3._annals.size() >= 1
	var e3: bool = main3._ending_overlay != null and main3._ending_overlay.visible
	var q3: bool = sc3.province_count("LU") == 0
	print("TACTICAL_CAPTURE annal=", a3, " ending=", e3, " annexed=", q3)
	ok = ok and a3 and e3 and q3
	main3.queue_free()
	await process_frame
	SaveGame.clear()
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
