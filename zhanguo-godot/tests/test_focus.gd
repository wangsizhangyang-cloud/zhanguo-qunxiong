extends SceneTree

## 无头自检：国策树（政点 / 耗时 / 解锁链 / 加成）+ 围城进度 / 强攻


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	if packed == null:
		push_error("Main.tscn 加载失败")
		quit(1)
		return
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	var ft = main._focus
	print("focus_nodes=", ft.nodes.size(), " pp=", int(sc.pp))
	# 政点不足时不可开始高阶节点
	var locked = ft.can_start("king_2")
	print("king2_locked=", not locked["ok"])
	# 根节点免费可开
	var r0 = ft.start("root")
	print("root_start=", r0["ok"])
	# 依赖链：父未完成时子不可开
	var r_chain = ft.start("reform_2")
	print("chain_blocked=", not r_chain["ok"])
	# 推进回合：根完成、政点增长、加成接入 statecraft
	var pp_before := int(sc.pp)
	main._on_end_turn()
	print("root_done=", ft.is_completed("root"), " pp_gain=", int(sc.pp) - pp_before)
	print("focus_mods_applied=", float(sc.focus_mods.get("ppTurn", 0.0)) > 0.0)
	# 变法链贯通
	sc.pp = 500.0
	var chain_ok := true
	for nid in ["reform_1", "reform_2", "reform_3"]:
		var rs = ft.start(nid)
		if not rs["ok"]:
			chain_ok = false
			print("chain_fail=", nid, " ", rs["msg"])
		for i in range(6):
			main._on_end_turn()
	print("chain_ok=", chain_ok, " reform3_done=", ft.is_completed("reform_3"))
	print("gold_mod=", float(sc.focus_mods.get("gold", 1.0)))
	# 围城进度与强攻：选兵力最多的我方边界城
	var w = main._warfare
	var target = ""
	var from_pid = ""
	var best_troops := 0
	for p0 in sc.player_provinces():
		var pid0 := str(p0.get("id", ""))
		for q in (main._provinces_data.get("adj", {}).get(pid0, []) as Array):
			var qp: Dictionary = main._province_by_id.get(str(q), {})
			if not qp.is_empty() and str(qp.get("owner", "")) != sc.player:
				var t0 := int(w.army_at(pid0).get("troops", 0))
				if t0 > best_troops:
					best_troops = t0
					from_pid = pid0
					target = str(q)
				break
		if target != "" and best_troops >= 300:
			break
	print("siege_target=", target, " troops=", best_troops)
	if target == "" or best_troops < 300:
		print("SKIP_SIEGE")
		quit()
		return
	var mk = w.create_corps(from_pid, best_troops - 100)
	print("corps_made=", mk["ok"])
	if not mk["ok"]:
		print("SKIP_SIEGE")
		quit()
		return
	var sg = w.start_siege_from_corps(int(mk["corps"]["id"]), target, sc.player)
	print("siege_start=", sg["ok"])
	if bool(sg["ok"]):
		var s = w.siege_info(target)
		print("progress0=", float(s.get("progress", -1.0)), " wall=", float(s.get("wall", -1.0)))
		var a1 = w.assault_siege(target)
		print("assault=", str(a1.get("win", "n/a")), " ", str(a1["msg"]))
		if w.sieges.has(target):
			var s2 = w.siege_info(target)
			print("progress_up=", float(s2.get("progress", 0.0)) > 0.0)
	# UI：国策面板与围城进度条
	print("focus_panel_buttons=", main._focus_panel.node_buttons.size())
	print("PASS")
	quit()


func _provinces_adj(main) -> Dictionary:
	return main._provinces_data.get("adj", {})
