extends SceneTree

## 无头自检：内政 / 外交 / 回合 / UI 构建

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	if packed == null:
		push_error("Main.tscn 加载失败")
		quit(1)
		return
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	print("statecraft=", main._statecraft != null)
	print("tabs=", main._tab.get_tab_count())
	print("realm_children=", main._realm_box.get_child_count())
	print("diplo_nations=", main._diplo_nation_select.item_count)
	main._on_enact_law("shang_nong")
	print("law=", main._statecraft.law, " gold=", main._statecraft.gold)
	main._on_enact_policy("light_tax")
	print("policies=", main._statecraft.policies)
	main._statecraft.gold = 1000.0
	var r1 = main._statecraft.gift("ZHAO")
	print("gift=", r1)
	var r2 = main._statecraft.develop("xianyang")
	print("develop=", r2, " lv=", main._statecraft.dev.get("xianyang"))
	main._on_end_turn()
	print("turn=", main._turn, " gold=", main._statecraft.gold, " stab=", main._statecraft.stability)
	print("diplo_nations_after=", main._diplo_nation_select.item_count)
	quit()
