extends SceneTree

## 临时自检：Esc 退栈 / 结束回合确认 + 防抖 / InputMap action 注册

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
	if main._tut_overlay != null:
		main._tut_overlay.visible = false
	await process_frame
	var ok := true

	# 1) InputMap：新 action 均已注册且含事件
	for act in ["end_turn", "close_overlay", "tab_1", "tab_5", "tab_army", "tab_diplo"]:
		var evs := InputMap.action_get_events(act)
		if evs.is_empty():
			ok = false
			print("ACT_MISSING=", act)
	print("INPUTMAP_OK=", ok)

	# 2) Esc 退栈：选城 → Esc 逻辑（直接调 _clear_map_selection 等价路径）
	main._select_province("xianyang")
	main._clear_map_selection()
	await process_frame
	var esc_ok: bool = main._selected_province == "" and main._prov_action_box.get_child_count() == 0
	print("ESC_DESELECT_OK=", esc_ok)
	ok = ok and esc_ok

	# 3) 结束回合确认：有未动军团时应弹确认而非直接结算
	main._warfare.corps.append({"id": 999, "owner": "QIN", "location": "xianyang",
		"troops": 200, "moves_left": 1, "unit": "车兵"})
	var has_orders: bool = main._has_unfinished_orders()
	var turn_before := int(main._turn)
	main._end_confirm_skip = false
	main._last_end_ms = 0
	main._request_end_turn()
	await process_frame
	var confirm_ok: bool = main._end_confirm != null and main._end_confirm.visible and has_orders \
		and int(main._turn) == turn_before
	print("GATE_OK=", confirm_ok, " has_orders=", has_orders)
	ok = ok and confirm_ok
	# 确认 → 回合推进
	main._confirm_end_turn(true)
	await process_frame
	var adv_ok: bool = int(main._turn) == turn_before + 1 and not main._end_confirm.visible
	print("CONFIRM_ADV_OK=", adv_ok)
	ok = ok and adv_ok

	# 4) 防抖：600ms 内再次请求应被拦下（回合数不变）
	main._end_confirm_skip = true
	main._last_end_ms = Time.get_ticks_msec()
	var t2 := int(main._turn)
	main._request_end_turn()
	var deb_ok: bool = int(main._turn) == t2
	print("DEBOUNCE_OK=", deb_ok)
	ok = ok and deb_ok

	# 5) 省份快捷卡：赠礼按钮金额必须与 Statecraft.ACTION_COST 一致
	var enemy_pid := ""
	for p in main._provinces:
		if str(p.get("owner", "")) != main._statecraft.player:
			enemy_pid = str(p.get("id", ""))
			break
	var gift_cost_ok := false
	if enemy_pid != "":
		main._select_province(enemy_pid)
		await process_frame
		var btns: Array = main._prov_action_box.find_children("*", "Button", true, false)
		for b in btns:
			if b is Button and str(b.text).begins_with("礼·"):
				gift_cost_ok = str(b.text).contains(str(int(Statecraft.ACTION_COST["gift"])))
				break
	print("GIFT_COST_TEXT_OK=", gift_cost_ok)
	ok = ok and gift_cost_ok

	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
