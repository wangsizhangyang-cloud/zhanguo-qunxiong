extends SceneTree

## 无头自检：逐格战术 / 朝向 / 地形 / 自动结算

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var tb = TacticalBattle.new()
	root.add_child(tb)
	await process_frame
	var box: Array = []
	tb.battle_finished.connect(func(r): box.append(r))
	tb.setup(
		{"unit": "秦锐士", "troops": 1800, "name": "北地", "stats": {"attack": 9, "defense": 8, "mobility": 5, "ranged": 2, "category": "步战·精锐"}},
		{"unit": "魏武卒", "troops": 900, "name": "蒲阪", "stats": {"attack": 8, "defense": 8, "mobility": 4, "ranged": 2, "category": "步战·精锐"}},
		"平原", "wedge")
	tb.auto_resolve()
	print("tactical_units=", tb._units.size(), " finished=", tb._finished)
	print("result=", box)
	quit()
