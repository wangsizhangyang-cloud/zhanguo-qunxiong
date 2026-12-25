extends SceneTree

## 截图：地图（选中省展开城邑名）

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	# 切到地图页（第 0 页）并选中成皋·荥阳展开城名
	main._tab.current_tab = 0
	await process_frame
	main._select_province("chenggao")
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-cities.png"))
	# 再选上党（多城）
	main._select_province("shangdang")
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-cities2.png"))
	quit()
