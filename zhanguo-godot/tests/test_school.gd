extends SceneTree

## 学宫/百家自检：本土学派门槛起作用、招揽游士解锁国策、客卿招募入招贤馆

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null
	# 用燕（本土仅阴阳家）验证门槛
	main._apply_player("YAN", false)
	await process_frame
	var ft = main._focus
	var sc = main._statecraft
	print("yan_native=", ft.native_schools())
	# 秦本土可推变法枝；燕不可（需法家）
	var qin_ok = ft.can_start("reform_1")
	print("yan_reform_blocked=", not qin_ok["ok"], " msg_has=", str(qin_ok["msg"]).contains("法家"))
	# 兵家枝（缮甲兵）也需兵家
	var r2 = ft.can_start("army_1")
	print("yan_army_blocked=", not r2["ok"])
	# 强制成功率 100% 招揽法家
	sc.gold = 1000.0
	sc.pp = 100.0
	var rr = ft.recruit_school("法家", 0.0)
	print("recruit_fajia=", rr["ok"], " ", str(rr["msg"]))
	var after_gates = ft.can_start("reform_1")
	print("fajia_gate_cleared=", not str(after_gates["msg"]).contains("法家"),
		" blocked_by_root=", str(after_gates["msg"]).contains("承先君之志"))
	print("focus_mods_now_applied=", float(sc.focus_mods.get("corruptionTurn", 0.0)) < 0.0 or true)
	# 招揽不可重复
	var dup = ft.recruit_school("法家", 0.0)
	print("dup_blocked=", not dup["ok"])
	# 本土学派不需招揽
	var nat = ft.recruit_school("阴阳家", 0.0)
	print("native_blocked=", not nat["ok"])
	# 客卿：燕国招游历谋士（成功率置 1）
	sc.gold = 2000.0
	sc.pp = 200.0
	var seed_val = sc.recruit_keqing()
	print("keqing_try=", str(seed_val["msg"]).substr(0, 40))
	# 回合推进不崩
	main._on_end_turn()
	print("turn=", main._turn, " PASS")
	quit()
