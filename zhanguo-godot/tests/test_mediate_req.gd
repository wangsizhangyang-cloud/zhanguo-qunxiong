extends SceneTree

## 反向斡旋自检：AI 请玩家调停（mediate_req）接受后二国关系 +8、得金、信誉上升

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
	await process_frame
	var sc = main._statecraft
	# 构造两 AI 交恶
	var pair_key: String = sc.relation_key("ZHAO", "CHU")
	sc.relations[pair_key] = -60
	var rep0: float = sc.reputation
	var gold0: float = sc.gold
	var p := {"type": "mediate_req", "from": "ZHAO", "target": "CHU", "terms": {"gold": 120},
		"id": 999, "turns_left": 3, "counter": false,
		"text": "赵与楚积怨，请寡人居中斡旋。"}
	var r: Dictionary = sc.accept_mediation_request(p)
	print("accept=", r["ok"], " ", str(r["msg"]).contains("+8"))
	print("rel_pair=", sc.get_relation_pair("ZHAO", "CHU"), " (was -60)")
	print("gold_gain=", sc.gold - gold0, " rep_gain=", sc.reputation - rep0)
	var ok: bool = bool(r["ok"]) and sc.get_relation_pair("ZHAO", "CHU") == -52 \
		and (sc.gold - gold0) >= 0 and sc.reputation > rep0
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
