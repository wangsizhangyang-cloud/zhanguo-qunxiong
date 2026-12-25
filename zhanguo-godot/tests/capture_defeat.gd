extends SceneTree

## 截图：社稷倾覆结算画面

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	for p in sc.provinces:
		if str(p.get("owner", "")) == sc.player:
			p["owner"] = "WEI"
	main._turn = 55
	main._on_end_turn()
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-defeat.png"))
	quit()
