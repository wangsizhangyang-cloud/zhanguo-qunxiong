extends SceneTree

## 无头自检：盟军多路路线 / 多轮还价 / 承诺违约

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	var w = main._warfare
	# 两路盟军
	var qin_provs: Array = []
	for p in sc.provinces:
		if str(p.get("owner", "")) == "QIN":
			qin_provs.append(str(p.get("id", "")))
	if qin_provs.size() >= 2:
		w.add_allied("QI", qin_provs[0], 300, 5)
		w.add_allied("QI", qin_provs[1], 300, 5)
	var plans = w.plan_allied_routes()
	print("plans=", plans)
	print("ai_reports=", w.allied_ai_turn().size())
	# 多轮还价
	var p = {"id": 1, "type": "alliance", "from": "HAN", "text": "韩请结盟", "turns_left": 3, "round": 0}
	sc.proposal_queue = [p]
	var c1 = sc.player_counter(p)
	print("counter1=", c1)
	sc.proposal_queue = [c1]
	var c2 = sc.player_counter(c1)
	print("counter2=", c2)
	# 承诺违约
	sc.add_commitment("HAN", "tribute", 3, {"gold": 100, "food": 80})
	var br = sc.breach_commitment("HAN", "tribute", "岁贡不继")
	print("breach=", br.get("msg", ""), " rep=", sc.reputation, " summary=", sc.commitment_summary("HAN"))
	# 反提案链路
	sc.proposal_queue = [{"id": 9, "type": "surrender", "from": "HAN", "text": "韩请降", "turns_left": 3}]
	main._refresh_ai_proposals()
	main._on_ai_counter(0)
	print("queue_after_counter=", sc.proposal_queue.size())
	quit()
