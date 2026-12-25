extends SceneTree

## 存档/读档自检：改状态 → 自动存档 → 重置 → 读档 → 状态一致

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
	main._apply_player("QIN", false)
	await process_frame
	var sc = main._statecraft
	var w = main._warfare
	# 清旧档，改状态制造差异
	SaveGame.clear()
	sc.gold = 1234.0
	sc.pp = 77.0
	sc.enact_law("shang_nong", 1)
	sc.develop("xianyang")
	main._turn = 9
	# v4 状态：turn_no / 编年 / 共享视野 / 军团自增 ID
	sc.turn_no = 12
	main._annals = [{"turn": 5, "nation": "LU", "name": "鲁"}]
	main._chronicle = [{"turn": 3, "text": "居中斡旋：赵与楚修好"}]
	w.set_shared_vision("CHU", 3)
	w.next_corps_id = 7
	# 占一城
	for p in main._provinces:
		if str(p.get("id", "")) == "puban":
			p["owner"] = "QIN"
			break
	SaveGame.write(main)
	print("saved=", SaveGame.exists(), " path=", SaveGame._save_path())
	# 自检模式存档路径必须与玩家真实档隔离
	var iso_ok: bool = SaveGame._save_path().contains("save_test_")
	# 重置状态（换国家+回默认）
	main._apply_player("CHU", false)
	await process_frame
	print("after_reset law=", main._statecraft.law, " player=", main._statecraft.player)
	# 读档
	var ok := SaveGame.apply(main)
	await process_frame
	await process_frame
	print("applied=", ok, " player=", str(sc.player), " turn=", main._turn)
	print("gold=", int(sc.gold), " pp=", int(sc.pp), " law=", sc.law, " dev=", int(sc.dev.get("xianyang", -1)))
	print("puban_owner=", str(main._province_by_id.get("puban", {}).get("owner", "?")))
	print("focus_panel_nodes=", main._focus_panel.node_buttons.size())
	var annal_ok: bool = main._annals.size() == 1 and str(main._annals[0].get("nation", "")) == "LU"
	var chron_ok: bool = main._chronicle.size() == 1 and str(main._chronicle[0].get("text", "")).contains("斡旋")
	var v4_ok: bool = sc.turn_no == 12 and w.has_shared_vision("CHU") and w.next_corps_id == 7 and chron_ok
	print("v5_state annal=", annal_ok, " chron=", chron_ok, " turn_no=", sc.turn_no, " shared=", w.has_shared_vision("CHU"), " next_cid=", w.next_corps_id)
	# 损坏存档应安全失败（不能崩溃/半读）
	var bad_f := FileAccess.open(SaveGame._save_path(), FileAccess.WRITE)
	bad_f.store_string("{not valid json")
	bad_f = null
	var corrupt_safe: bool = not SaveGame.apply(main)
	print("CORRUPT_SAFE=", corrupt_safe)
	# v3 旧档兼容：删掉 v4/v5 新字段仍可读
	var snap: Dictionary = SaveGame.snapshot(main)
	snap["v"] = 3
	snap.erase("annals")
	snap.erase("chronicle")
	snap["warfare"].erase("shared_vision")
	snap["warfare"].erase("next_corps_id")
	snap["statecraft"].erase("turn_no")
	var old_f := FileAccess.open(SaveGame._save_path(), FileAccess.WRITE)
	old_f.store_string(JSON.stringify(snap))
	old_f = null
	var compat_ok: bool = SaveGame.apply(main)
	print("V3_COMPAT_OK=", compat_ok)
	var pass_all: bool = ok and iso_ok and corrupt_safe and compat_ok \
		and str(sc.player) == "QIN" and main._turn == 9 and int(sc.gold) == 1134 \
		and int(sc.pp) == 77 and sc.law == "shang_nong" \
		and str(main._province_by_id.get("puban", {}).get("owner", "")) == "QIN" \
		and annal_ok and v4_ok
	SaveGame.clear()
	print("PASS" if pass_all else "FAIL")
	quit(0 if pass_all else 1)
