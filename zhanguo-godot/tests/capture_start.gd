extends SceneTree
# 临时截图：选国界面 + 开局后的地图（缩放聚焦）

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-nation-select.png"))
	# 模拟点选 楚（ CHU ）
	main._apply_player("CHU", true)
	main._map_view._zoom_at(Vector2(700, 400), 1.3)
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-start-chu.png"))
	# 侧栏收起
	main._toggle_side()
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-side-hidden.png"))
	quit()
