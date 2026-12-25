extends SceneTree

## 无头自检：战报演示 BattleView 阶段划分与「逐项结算」行区间联动高亮

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var bv := BattleView.new()
	bv.size = Vector2(1280, 820)
	root.add_child(bv)
	await process_frame
	var ok := true

	# 1) 三阶段高亮区间：接战[0,2) 交锋[2,6) 胜负[6,9)
	var r0: Vector2i = bv.highlight_range(0.0)
	var r1: Vector2i = bv.highlight_range(0.99)
	var r2: Vector2i = bv.highlight_range(1.0)
	var r3: Vector2i = bv.highlight_range(2.19)
	var r4: Vector2i = bv.highlight_range(2.2)
	var r5: Vector2i = bv.highlight_range(3.2)
	var ranges_ok: bool = r0 == Vector2i(0, 2) and r1 == Vector2i(0, 2) \
		and r2 == Vector2i(2, 6) and r3 == Vector2i(2, 6) \
		and r4 == Vector2i(6, 9) and r5 == Vector2i(6, 9)
	print("HIGHLIGHT_RANGES_OK=", ranges_ok)
	ok = ok and ranges_ok

	# 2) 逐项结算 9 行且顺序固定
	var result := {
		"attacker": "秦", "defender": "韩", "atk_troops": 1800, "def_troops": 900,
		"atk_unit": "锐士", "def_unit": "强弩", "ratio": 1.35, "counter": 1.25,
		"terrain": "函谷关", "pass_mult": 1.2, "formation": "line",
		"atk_loss": 210, "def_loss": 430, "win": true,
	}
	bv.setup({"unit": "锐士", "troops": 1800}, {"unit": "强弩", "troops": 900}, "函谷关", "line", result)
	var rows: Array = bv._settlement_rows()
	var keys: Array = []
	for row in rows:
		keys.append(str(row[0]))
	var rows_ok: bool = rows.size() == 9 and keys == ["攻方", "守方", "战力比", "兵种克制", "地形", "阵型", "攻方损失", "守方损失", "结果"]
	print("SETTLEMENT_ROWS_OK=", rows_ok, " count=", rows.size())
	ok = ok and rows_ok
	# 关塞加成（pass_mult > 1）应显示在地形行
	var pass_ok: bool = rows.size() == 9 and str(rows[4][1]).contains("关塞加成") and str(rows[0][1]).contains("秦")
	print("PASS_MULT_ROW_OK=", pass_ok)
	ok = ok and pass_ok

	# 3) 高亮区间与行索引吻合：每阶段至少覆盖 1 行且不越界
	var cover_ok: bool = r0.y <= rows.size() and r2.y <= rows.size() and r4.y <= rows.size() \
		and r0.x < r0.y and r2.x < r2.y and r4.x < r4.y
	print("HIGHLIGHT_COVER_OK=", cover_ok)
	ok = ok and cover_ok

	# 4) setup 重置动画状态
	var reset_ok: bool = bv._t == 0.0 and not bv._done and bv._playing
	print("SETUP_RESET_OK=", reset_ok)
	ok = ok and reset_ok

	await process_frame
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
