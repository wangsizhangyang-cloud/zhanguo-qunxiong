extends SceneTree
# 临时截图：地图缩小视角时真实舆图底图淡入效果（美术套用验证用，非回归项）

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main._apply_player("CHU", true)
	await process_frame
	await process_frame
	# 缩到全域最小视角：底图应最明显
	main._map_view._zoom = 0.75
	main._map_view._pan = Vector2.ZERO
	main._map_view.queue_redraw()
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-map-backdrop.png"))
	# 正常视角：底图应几乎不可见
	main._map_view._zoom_at(Vector2(720, 500), 1.3)
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-map-normal.png"))
	quit()
