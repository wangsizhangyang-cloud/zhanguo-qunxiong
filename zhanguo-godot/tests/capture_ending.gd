extends SceneTree

## 截图：天下一统结算画面

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	# 模拟灭国编年：先灭两国，再灭全部
	var first := ""
	for nid in sc.nations.keys():
		if str(nid) != sc.player:
			first = str(nid)
			break
	for p in sc.provinces:
		if str(p.get("owner", "")) == first:
			p["owner"] = sc.player
	main._turn = 42
	main._check_annexation()
	for p2 in sc.provinces:
		if str(p2.get("owner", "")) != sc.player:
			p2["owner"] = sc.player
	main._check_annexation()
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-ending.png"))
	quit()
