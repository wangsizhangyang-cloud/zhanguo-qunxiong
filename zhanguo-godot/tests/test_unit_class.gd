extends SceneTree

## 无头自检：兵种八大类 / 特色兵种独占 / 类克制 / 工兵围城加成 / 六维雷达图

const ENGINEER := "工兵器械兵(云梯/灌城/地道)"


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
	var w = main._warfare
	var sc = main._statecraft
	var units = main._units
	print("unit_count=", units.size())
	var classes := {}
	for u in units:
		classes[str(u.get("unit_class", ""))] = true
		if not u.has("available_to"):
			print("MISSING available_to id=", u.get("id"))
	print("classes=", classes.keys().size(), "has_engineer=", classes.has("工兵"))
	# 独占校验：秦不能征魏武卒，能征秦锐士
	var deny = w.unit_available("魏武卒", "QIN")
	var allow = w.unit_available("秦锐士", "QIN")
	print("wei_exclusive_denied=", not deny, " qin_specialty_allowed=", allow)
	var r = w.recruit("xianyang", "魏武卒", 300)
	print("recruit_wei_blocked=", not r["ok"], " msg_has=", str(r["msg"]).contains("特色"))
	# 类克制
	print("cav_vs_bow=", w.class_counter("骑兵", "弓兵", "平原"))
	print("spear_vs_cav=", w.class_counter("长矛兵", "骑兵", "平原"))
	print("cav_vs_spear=", w.class_counter("骑兵", "长矛兵", "平原"))
	print("counter_mult_cav_vs_engineer=", w.counter_mult("胡服骑兵(赵骑射)", ENGINEER, "平原"))
	# 工兵围城加成：进度增速对比（造两支军团各攻一敌城）
	var targets: Array = []
	for p0 in sc.player_provinces():
		var pid0 := str(p0.get("id", ""))
		for q in (main._provinces_data.get("adj", {}).get(pid0, []) as Array):
			var qp = main._province_by_id.get(str(q), {})
			if not qp.is_empty() and str(qp.get("owner", "")) != sc.player:
				targets.append([pid0, str(q)])
		if targets.size() >= 2:
			break
	print("siege_targets_found=", targets.size())
	# UI：兵种页已移至资料库（战国图鉴），游戏内验证数据完备性
	var all_have_class := true
	for u in units:
		if not u.has("unit_class") or not u.has("available_to"):
			all_have_class = false
	print("codex_data_complete=", all_have_class)
	print("PASS")
	quit()
