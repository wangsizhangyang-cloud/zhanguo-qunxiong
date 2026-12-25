extends SceneTree
# 临时截图：钢四式纸面地图 + 战报卡（美术套用验证用，非回归项）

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
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-map-paper.png"))
	# 战报卡：直接灌一份结算结果展示
	var pids: Array = main._province_by_id.keys()
	var fake := {
		"ok": true, "win": true,
		"attacker": "楚", "defender": "魏",
		"atk_unit": "乘广王卒(楚王车)", "def_unit": "魏武卒",
		"atk_troops": 1100, "def_troops": 450,
		"ratio": 1.86, "counter": 1.25,
		"terrain": "平原", "pass_mult": 1.0,
		"formation": "wedge",
		"atk_loss": 90, "def_loss": 450,
		"lines": ["楚师拔大梁，魏卒溃散", "乘广王卒正面突破武卒坚阵"],
	}
	main._show_battle_view(fake, str(pids[0]), str(pids[1]))
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-battle-report.png"))
	quit()
