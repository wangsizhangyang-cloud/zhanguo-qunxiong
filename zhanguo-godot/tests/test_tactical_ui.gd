extends SceneTree

## 无头自检：战术急攻 UI 挂接

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var adj: Dictionary = main._provinces_data.get("adj", {})
	var from_pid := ""
	var to_pid := ""
	for pid in adj.keys():
		var p = main._province_by_id.get(pid)
		if p == null or str(p.get("owner", "")) != "QIN":
			continue
		for q in adj[pid]:
			var qp = main._province_by_id.get(str(q))
			if qp != null and str(qp.get("owner", "")) not in ["QIN", "QI"]:
				from_pid = str(pid)
				to_pid = str(q)
				break
		if from_pid != "":
			break
	if from_pid == "":
		quit(1)
		return
	main._army_pid = from_pid
	main._refresh_army_detail()
	var idx := -1
	for i in range(main._army_target_select.item_count):
		if str(main._army_target_select.get_item_metadata(i)) == to_pid:
			idx = i
			break
	print("target_index=", idx)
	main._army_target_select.select(idx)
	main._army_troop_spin.value = 300
	main._warfare.army_at(from_pid)["troops"] = 1200
	main._on_army_tactical()
	print("overlay=", main._tactical_overlay.visible)
	main._on_tactical_auto()
	await process_frame
	print("overlay_after=", main._tactical_overlay.visible, " owner=", str(main._province_by_id[to_pid].get("owner", "")))
	quit()
