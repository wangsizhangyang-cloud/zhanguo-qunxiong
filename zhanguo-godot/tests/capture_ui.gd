extends SceneTree

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 1000))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	# 截图模式：跳过选国界面（等价于带用户参数启动）
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null
	main._apply_player("QIN", false)
	# 截图模式关闭新手引导，避免遮挡
	if main._tut_overlay != null:
		main._tut_overlay.visible = false
	await process_frame
	await process_frame
	await process_frame
	main._warfare.create_corps("xianyang", 300)
	main._refresh_army_provinces()
	main._refresh_corps()
	main._tab.current_tab = 0
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-focus.png"))
	main._select_province("xianyang")
	main._tab.current_tab = 1
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-province.png"))
	main._tab.current_tab = 2
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-army.png"))
	main._tab.current_tab = 3
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-statecraft.png"))
	main._tab.current_tab = 4
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-diplomacy.png"))
	# 战术演示
	main._show_battle_view({
		"ok": true, "win": true, "counter": 1.15, "formation": "wedge",
		"atk_unit": "秦锐士", "def_unit": "魏武卒", "terrain": "平原",
		"atk_troops": 1800, "def_troops": 900,
		"attacker": "QIN", "defender": "WEI", "atk_loss": 180, "def_loss": 360, "ratio": 2.10,
		"lines": ["北地：1800 兵（秦锐士）进攻 蒲阪：900 兵（魏武卒）", "战力比 2.10；攻损 180，守损 360"]
	}, "beidi", "puban")
	await create_timer(1.0).timeout
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-battle.png"))
	# 逐格战术
	main._tactical_battle.setup(
		{"unit": "秦锐士", "troops": 1800, "name": "北地", "stats": {"attack": 9, "defense": 8, "mobility": 5, "ranged": 2, "category": "步战·精锐"}},
		{"unit": "魏武卒", "troops": 900, "name": "蒲阪", "stats": {"attack": 8, "defense": 8, "mobility": 4, "ranged": 2, "category": "步战·精锐"}},
		"平原", "wedge")
	main._tactical_overlay.visible = true
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/preview-tactical.png"))
	quit()
