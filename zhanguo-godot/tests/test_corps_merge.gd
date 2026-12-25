extends SceneTree

## 无头自检：军团并入驻军（保留建制，兵力回归原城，已并军团不可重复并入）

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var w = main._warfare
	var cap := ""
	for p in w.provinces:
		if str(p.get("owner", "")) == w.player and bool(p.get("cap", false)):
			cap = str(p.get("id", ""))
			break
	var troops0 := int(w.army_at(cap)["troops"])
	var r: Dictionary = w.create_corps(cap, 500)
	var create_ok: bool = bool(r.get("ok", false))
	var cid := int(r.get("corps", {}).get("id", -1))
	var rm: Dictionary = w.merge_corps(cid)
	var merge_ok: bool = bool(rm.get("ok", false))
	var troops_back: bool = int(w.army_at(cap)["troops"]) == troops0
	var r2: Dictionary = w.merge_corps(cid)
	var gone_blocked: bool = not bool(r2.get("ok", true))
	var ok: bool = create_ok and merge_ok and troops_back and gone_blocked
	print("create=", create_ok, " merge=", merge_ok, " troops_back=", troops_back, " gone_blocked=", gone_blocked)
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
