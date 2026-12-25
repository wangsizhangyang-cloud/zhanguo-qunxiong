extends SceneTree

## 无头自检：AI 借道提案 + AI 假道远征

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var w = main._warfare
	var sc = main._statecraft

	# 1) 提案生成：先与各国修好（rel>15 才会求借道），再强推多回合
	for nid0 in sc.nations.keys():
		if str(nid0) != sc.player:
			sc.add_relation(str(nid0), 60)
	# 1) 提案生成：构造一个必然产生的情境（强推多回合直到出现 pass 提案，最多 200 次）
	var found := false
	for i in range(200):
		var props: Array = sc.generate_ai_proposals(6, w)
		for pp in props:
			if str(pp.get("type", "")) == "pass":
				found = true
				sc.proposal_queue.clear()  # 清掉其他，保留这条继续测试
				sc.proposal_queue.append(pp)
				break
		if found:
			break
	print("ai_pass_proposal=", found)
	print("dbg_queue=", str(sc.proposal_queue))

	# 2) 玩家接受：passages_to 建立、得金
	if found:
		var p0: Dictionary = sc.proposal_queue[0]
		var nid := str(p0.get("from", ""))
		sc.ai_gold[nid] = 1000.0
		var gold0: float = sc.gold
		# 通过 UI 层（同玩家点击接受）
		main._dip_ui.on_ai_proposal(0, true)
		print("passages_to=", int(sc.passages_to.get(nid, -1)), " gold_gain=", sc.gold > gold0)

	# 3) AI 假道远征：遍历找与秦接壤的借道国
	var aid := ""
	var pick: Dictionary = {}
	for cand in ["HAN", "WEI", "CHU", "ZHAO", "QI", "YAN", "SONG", "W"]:
		sc.passages_to[str(cand)] = 6
		for pr2 in w.provinces:
			if str(pr2.get("owner", "")) == str(cand):
				w.armies[str(pr2.get("id", ""))] = {"troops": 5000, "unit": w.unit_for_nation(str(cand)), "general": ""}
		var pk: Dictionary = w._ai_passage_pick(str(cand))
		if not pk.is_empty():
			aid = str(cand)
			pick = pk
			break
		sc.passages_to.erase(str(cand))
	print("aid=", aid, " pick=", pick)
	if aid != "":
		# 削弱目标，保证压制成功；循环调用直到 12% 概率分支命中
		w.armies[str(pick["to"])] = {"troops": 200, "unit": "车下属徒(春秋徒兵)", "general": ""}
		var has_breach := false
		for tries in range(80):
			w.armies[str(pick["from"])] = {"troops": 5000, "unit": w.unit_for_nation(aid), "general": ""}
			if sc.passages_to.is_empty():
				sc.passages_to[aid] = 6
			var reports: Array = w.ai_turn(7)
			for rep in reports:
				if str(rep).contains("假道") or str(rep).contains("警之"):
					has_breach = true
			if has_breach:
				break
		print("ai_breach_report=", has_breach, " passages_to_revoked=", not sc.passages_to.has(aid))
	quit()
