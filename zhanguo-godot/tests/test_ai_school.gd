extends SceneTree

## 无头自检：AI 本土学派被动加成（法家金 / 兵家攻 / 儒道阴阳民心 / 纵横提案 / 农家粮）
## 并验证 advance_turn 中 AI 经济与民心确实吃到了学派倍率。

func _init() -> void:
	call_deferred("_run")


func _near(a: float, b: float, eps := 0.001) -> bool:
	return absf(a - b) <= eps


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
	var ok := true

	# 1) 秦：法家 + 兵家 + 纵横家
	var mq: Dictionary = sc.ai_school_mods("QIN")
	var qin_ok: bool = _near(float(mq["gold"]), 1.08) and _near(float(mq["attack"]), 1.05) \
		and _near(float(mq["proposal_bias"]), 1.25) and _near(float(mq["stabilityTurn"]), 0.0) \
		and _near(float(mq["food"]), 1.0)
	print("QIN_MODS OK=", qin_ok)
	ok = ok and qin_ok

	# 2) 楚：道家 -> 民心 +0.15
	var mc: Dictionary = sc.ai_school_mods("CHU")
	var chu_ok: bool = _near(float(mc["stabilityTurn"]), 0.15) and _near(float(mc["gold"]), 1.0) \
		and _near(float(mc["attack"]), 1.0)
	print("CHU_MODS OK=", chu_ok)
	ok = ok and chu_ok

	# 3) 齐：儒家 + 道家 + 阴阳家 + 兵家 -> 民心 +0.35、攻 +5%
	var mqi: Dictionary = sc.ai_school_mods("QI")
	var qi_ok: bool = _near(float(mqi["stabilityTurn"]), 0.35) and _near(float(mqi["attack"]), 1.05) \
		and _near(float(mqi["gold"]), 1.0)
	print("QI_MODS OK=", qi_ok, " stab=", float(mqi["stabilityTurn"]))
	ok = ok and qi_ok

	# 4) 燕：阴阳家 -> 民心 +0.10；鲁：儒家 -> +0.10；宋：名家+道家 -> +0.15
	var yan_ok: bool = _near(float(sc.ai_school_mods("YAN")["stabilityTurn"]), 0.10)
	var lu_ok: bool = _near(float(sc.ai_school_mods("LU")["stabilityTurn"]), 0.10)
	var song_ok: bool = _near(float(sc.ai_school_mods("SONG")["stabilityTurn"]), 0.15)
	var zs_ok: bool = _near(float(sc.ai_school_mods("ZS")["attack"]), 1.0) \
		and _near(float(sc.ai_school_mods("ZS")["gold"]), 1.0) \
		and sc.ai_school_bonus_text("ZS") == "无"
	print("YAN_LU_SONG_ZS OK=", yan_ok and lu_ok and song_ok and zs_ok)
	ok = ok and yan_ok and lu_ok and song_ok and zs_ok

	# 5) 文案：秦含金/攻/提案加成，无学派的文案为「无」
	var txt: String = sc.ai_school_bonus_text("QIN")
	var txt_ok: bool = txt.contains("金+8%") and txt.contains("攻+5%") and txt.contains("提案倾向+25%")
	print("BONUS_TEXT OK=", txt_ok, " text=", txt)
	ok = ok and txt_ok

	# 6) advance_turn：换楚为玩家，则秦/燕为 AI；核对其增长吃到倍率
	main._apply_player("CHU", false)
	await process_frame
	sc = main._statecraft
	var qin_n: int = sc.province_count("QIN")
	var yan_n: int = sc.province_count("YAN")
	sc.ai_gold["QIN"] = 0.0
	sc.ai_food["QIN"] = 0.0
	sc.ai_gold["YAN"] = 0.0
	sc.ai_food["YAN"] = 0.0
	sc.ai_stability["YAN"] = 50.0
	sc.advance_turn(1)
	var gold_expect: float = float(qin_n) * 26.0 * 1.08
	var food_expect: float = float(qin_n) * 30.0
	var yan_stab_expect: float = 50.0 + 0.25 + 0.10
	var growth_ok: bool = (qin_n > 0 and yan_n > 0) \
		and _near(float(sc.ai_gold["QIN"]), gold_expect, 0.01) \
		and _near(float(sc.ai_food["QIN"]), food_expect, 0.01) \
		and _near(float(sc.ai_stability["YAN"]), yan_stab_expect, 0.001)
	print("AI_GROWTH OK=", growth_ok, " qin_gold=", float(sc.ai_gold["QIN"]), " expect=", gold_expect,
		" yan_stab=", float(sc.ai_stability["YAN"]), " expect=", yan_stab_expect)
	ok = ok and growth_ok

	# 7) 外交详情展示本土学派
	main._diplo_nation = "QIN"
	main._refresh_diplomacy_nations()
	var detail: String = str(main._diplo_detail.text)
	var detail_ok: bool = detail.contains("本土学派") and detail.contains("法家")
	print("DIPLO_DETAIL OK=", detail_ok)
	ok = ok and detail_ok

	main.queue_free()
	await process_frame
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
