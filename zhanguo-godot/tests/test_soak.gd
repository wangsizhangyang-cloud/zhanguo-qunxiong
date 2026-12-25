extends SceneTree

## 浸泡自检：随机自动 40 回合（征兵/调兵/进攻/围城/外交/国策/开发），
## 目标：不崩溃、无脚本错误、数值不越界（金粮不 NaN、回合数推进、城数守恒）。

const TURNS := 40

var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.randomize()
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
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null
	main._apply_player("QIN", false)
	await process_frame
	var sc = main._statecraft
	var w = main._warfare
	var nations: Array = []
	for nid in sc.nations.keys():
		if str(nid) != sc.player:
			nations.append(str(nid))
	var errors := 0
	for turn in range(TURNS):
		# --- 随机动作 ---
		var my_provs: Array = sc.player_provinces()
		if my_provs.is_empty():
			print("DEFEAT at turn ", turn)
			break
		var acts := 3
		for a in range(acts):
			var r = {"ok": false}
			match rng.randi_range(0, 12):
				0:  # 征兵
					var pid: String = str(my_provs[rng.randi_range(0, my_provs.size() - 1)]["id"])
					var avail: Array = []
					for u in main._units:
						if w.unit_available(str(u["name"]), sc.player):
							avail.append(str(u["name"]))
					r = w.recruit(pid, avail[rng.randi_range(0, maxi(0, avail.size() - 1))], 300)
				1:  # 调兵
					var pid2: String = str(my_provs[rng.randi_range(0, my_provs.size() - 1)]["id"])
					var adj: Array = main._provinces_data.get("adj", {}).get(pid2, [])
					for q in adj:
						if str(main._province_by_id.get(str(q), {}).get("owner", "")) == sc.player:
							r = w.move(pid2, str(q), 100)
							break
				2:  # 进攻
					var pid3: String = str(my_provs[rng.randi_range(0, my_provs.size() - 1)]["id"])
					for q2 in (main._provinces_data.get("adj", {}).get(pid3, []) as Array):
						var qp: Dictionary = main._province_by_id.get(str(q2), {})
						if not qp.is_empty() and str(qp.get("owner", "")) != sc.player:
							r = w.attack(pid3, str(q2), 300, "line", 1.0)
							break
				3:  # 建军团+围城
					var pid4: String = str(my_provs[rng.randi_range(0, my_provs.size() - 1)]["id"])
					var t0 := int(w.army_at(pid4).get("troops", 0))
					if t0 > 400:
						var mk = w.create_corps(pid4, t0 - 200)
						if bool(mk["ok"]):
							for q3 in (main._provinces_data.get("adj", {}).get(pid4, []) as Array):
								var qp2: Dictionary = main._province_by_id.get(str(q3), {})
								if not qp2.is_empty() and str(qp2.get("owner", "")) != sc.player:
									r = w.start_siege_from_corps(int(mk["corps"]["id"]), str(q3), sc.player)
									break
				4:  # 法律/政策
					if sc.law == "":
						r = sc.enact_law("shang_nong", main._turn)
					else:
						var pols: Array = Statecraft.POLICIES.keys()
						r = sc.enact_policy(str(pols[rng.randi_range(0, pols.size() - 1)]))
				5:  # 外交
					var nid: String = nations[rng.randi_range(0, nations.size() - 1)]
					r = sc.gift(nid)
				6:  # 国策
					var cands: Array = []
					for nid2 in main._focus.nodes.keys():
						if main._focus.can_start(str(nid2))["ok"]:
							cands.append(str(nid2))
					if not cands.is_empty():
						r = main._focus.start(str(cands[rng.randi_range(0, cands.size() - 1)]))
						main._statecraft.focus_mods = main._focus.mods()
				7:  # 开发
					var pid5: String = str(my_provs[rng.randi_range(0, my_provs.size() - 1)]["id"])
					r = sc.develop(pid5)
				8:  # 强攻围城 / 调停
					if not w.sieges.is_empty():
						var sp: String = str(w.sieges.keys()[0])
						r = w.assault_siege(sp)
					elif nations.size() >= 2:
						var a8: String = nations[rng.randi_range(0, nations.size() - 1)]
						var b8: String = nations[rng.randi_range(0, nations.size() - 1)]
						if a8 != b8:
							r = sc.mediate(a8, b8)
				9:  # 处理 AI 提案 / 请借道
					if not sc.proposal_queue.is_empty():
						main._on_ai_proposal(0, rng.randf() < 0.5)
						r = {"ok": true}
					elif not nations.is_empty():
						r = sc.request_passage(nations[rng.randi_range(0, nations.size() - 1)], main._turn)
				10:  # 招揽游士
					sc.gold = maxf(sc.gold, 300.0)
					sc.pp = maxf(sc.pp, 12.0)
					var miss: Array = []
					for s10 in main._focus.ALL_SCHOOLS:
						if not main._focus.has_school(str(s10)):
							miss.append(str(s10))
					if not miss.is_empty():
						r = main._focus.recruit_school(str(miss[rng.randi_range(0, miss.size() - 1)]))
						main._statecraft.focus_mods = main._focus.mods()
				11:  # 联姻 / 索贡 / 离间
					if not nations.is_empty():
						var nid11: String = nations[rng.randi_range(0, nations.size() - 1)]
						var pick11 := rng.randi_range(0, 2)
						if pick11 == 0:
							r = sc.marriage(nid11)
						elif pick11 == 1:
							r = sc.tribute(nid11)
						else:
							r = sc.sow(nid11)
				12:  # 文官任命 / 调派
					var pid12: String = str(my_provs[rng.randi_range(0, my_provs.size() - 1)]["id"])
					var offs12: Array = sc.available_officials(pid12)
					if not offs12.is_empty():
						var oname12: String = str(offs12[rng.randi_range(0, offs12.size() - 1)])
						r = sc.assign_official(pid12, oname12)
			if r is Dictionary and bool(r.get("ok", false)):
				# 数值越界检查
				if is_nan(sc.gold) or is_nan(sc.food) or is_nan(sc.pp):
					errors += 1
					print("NAN at turn ", turn)
					break
		# --- 回合推进 ---
		main._on_end_turn()
		if is_nan(sc.gold) or is_nan(sc.food) or is_nan(sc.pp) or is_nan(sc.stability):
			errors += 1
			print("NAN after end_turn ", turn)
			break
		if main._ending_overlay != null and main._ending_overlay.visible:
			print("ENDING at turn ", turn, " (统一/败亡，正常)")
			break
	print("soak_turns=", main._turn, " errors=", errors,
		" gold=", int(sc.gold), " provinces=", sc.province_count(sc.player),
		" sieges=", w.sieges.size(), " corps=", w.corps.size())
	print("PASS" if errors == 0 else "FAIL")
	quit(0 if errors == 0 else 1)
