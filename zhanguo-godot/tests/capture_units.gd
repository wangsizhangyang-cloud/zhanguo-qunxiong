extends SceneTree
# 临时截图脚本：兵种图鉴图标预览

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	await process_frame
	main._tab.current_tab = 2
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-units-icons.png"))
	# 图标总览图
	var sheet := Image.create(16 * 68, 68, false, Image.FORMAT_RGBA8)
	var ids: Array = main._units
	for i in range(ids.size()):
		var u: Dictionary = ids[i]
		var tex: Texture2D = UnitIcons.icon(int(u.get("id", 0)), str(u.get("category", "")))
		var img: Image = tex.get_image()
		sheet.blit_rect(img, Rect2i(0, 0, 64, 64), Vector2i(2 + i * 68, 2))
	sheet.save_png(ProjectSettings.globalize_path("res://docs/preview-unit-icons-sheet.png"))
	quit()
