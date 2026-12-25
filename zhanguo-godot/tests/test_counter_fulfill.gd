extends SceneTree

## 无头自检：我方还价 → AI 接受后条款必须真正兑现（借道付金+开道；协同+盟军增援/共享视野）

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

	# 1) 假道还价：原提案金 120 → 还价金 240；接受后 passages_to=6 且 AI 付金 240
	sc.relations[sc.relation_key("QIN", "YAN")] = 100
	sc.trust["YAN"] = 100.0
	sc.ai_gold["YAN"] = 500.0
	var orig_pass := {"id": 1, "type": "pass", "from": "YAN", "target": "anyi",
		"terms": {"gold": 120}, "turns_left": 3, "counter": false}
	var counter_pass: Dictionary = sc.player_counter(orig_pass)
	sc.proposal_queue = [counter_pass]
	var ai_gold_before := float(sc.ai_gold["YAN"])
	var yan_n: int = sc.province_count("YAN")  # 回合开始 AI 经济 +26/城（燕=阴阳家，无金加成）
	seed(_pick_seed(0.80))  # 接受率约 0.90
	var rep1: Dictionary = sc.advance_turn(2, w)
	var replies1: Array = rep1.get("counter_replies", [])
	var expect_gold: float = ai_gold_before + float(yan_n) * 26.0 - 240.0
	var pass_ok: bool = sc.passages_to.has("YAN") and int(sc.passages_to.get("YAN", 0)) == 6 \
		and absf(float(sc.ai_gold["YAN"]) - expect_gold) < 0.01 \
		and not replies1.is_empty() and str(replies1[0]).contains("240")
	print("PASS_COUNTER_OK=", pass_ok, " replies=", replies1)
	ok = ok and pass_ok

	# 2) 协同还价：接受后 coordination 生效、共享视野开启、盟军增援 400 兵
	sc.relations[sc.relation_key("QIN", "QI")] = 100
	sc.trust["QI"] = 100.0
	var orig_coord := {"id": 2, "type": "ally_coord", "from": "QI", "target": "puban",
		"turns_left": 3, "counter": false}
	var counter_coord: Dictionary = sc.player_counter(orig_coord)
	sc.proposal_queue = [counter_coord]
	var allied_before := 0
	for c in w.corps:
		if str(c.get("owner", "")) == "QI" and bool(c.get("ai", false)):
			allied_before += 1
	seed(_pick_seed(0.80))
	var rep2: Dictionary = sc.advance_turn(3, w)
	var replies2: Array = rep2.get("counter_replies", [])
	var allied_after := 0
	var allied_troops := 0
	for c in w.corps:
		if str(c.get("owner", "")) == "QI" and bool(c.get("ai", false)):
			allied_after += 1
			allied_troops = maxi(allied_troops, int(c.get("troops", 0)))
	var coord_ok: bool = not sc.coordination.is_empty() \
		and str(sc.coordination.get("ally", "")) == "QI" \
		and str(sc.coordination.get("target", "")) == "puban" \
		and int(sc.coordination.get("turns", 0)) == 3 \
		and w.has_shared_vision("QI") \
		and allied_after == allied_before + 1 and allied_troops == 400 \
		and not replies2.is_empty() and str(replies2[0]).contains("400")
	print("COORD_COUNTER_OK=", coord_ok, " replies=", replies2, " troops=", allied_troops)
	ok = ok and coord_ok

	# 3) 还价被拒 → 对方反提案进入队列，且有效回合数完整为 3（不被当回合扣时/丢失）
	var reject_seed := -1
	for s in range(1, 1000):
		seed(s)
		if randf() > 0.95:
			reject_seed = s
			break
	if reject_seed < 0:
		reject_seed = 1
	sc.relations[sc.relation_key("QIN", "W")] = 100
	sc.trust["W"] = 100.0
	var orig_rej := {"id": 3, "type": "pass", "from": "W", "target": "anyi",
		"terms": {"gold": 120}, "turns_left": 3, "counter": false}
	var cnt_rej: Dictionary = sc.player_counter(orig_rej)
	sc.proposal_queue = [cnt_rej]
	seed(reject_seed)
	var rep3: Dictionary = sc.advance_turn(4, w)
	var replies3: Array = rep3.get("counter_replies", [])
	var back_ok := false
	for q in sc.proposal_queue:
		if bool(q.get("counter", false)) and str(q.get("from", "")) == "W" and str(q.get("type", "")) == "truce":
			back_ok = int(q.get("turns_left", 0)) == 3
	print("REJECT_COUNTER_QUEUED_OK=", back_ok, " replies=", replies3, " queue=", sc.proposal_queue.size())
	ok = ok and not replies3.is_empty() and str(replies3[0]).contains("拒绝") and back_ok

	SaveGame.clear()
	main.queue_free()
	await process_frame
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
