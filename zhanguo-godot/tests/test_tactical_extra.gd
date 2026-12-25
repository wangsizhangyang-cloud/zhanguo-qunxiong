extends SceneTree

## 无头自检：变阵 / 多线补给 / 战场迷雾

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var battle := TacticalBattle.new()
	root.add_child(battle)
	battle.setup(
		{"name": "秦", "unit": "秦锐士", "stats": {}, "troops": 1200},
		{"name": "魏", "unit": "魏武卒", "stats": {}, "troops": 1000},
		"平原", "line"
	)
	await process_frame
	var bold_ok: bool = battle._font != null and battle._font.font_weight == 700
	print("FONT_BOLD=", bold_ok)

	# --- 变阵 ---
	var r1 := battle.reform_formation("square")
	print("reform_ok=", r1.get("ok", false), " formation=", battle._formation)
	var r2 := battle.reform_formation("wedge")
	print("reform_once_blocked=", not bool(r2.get("ok", true)))
	var moved_all := true
	for u in battle._units:
		if str(u["side"]) == "A":
			moved_all = moved_all and bool(u["moved"]) and bool(u["acted"])
	print("reform_costs_turn=", moved_all)

	# --- 多线补给：上翼（y=1）孤立不连通时，走中路（y=3）仍可补给 ---
	var node_count := battle._supply_nodes("A").size()
	print("supply_nodes=", node_count)
	var top_unit := battle._unit_at(0, 1)
	if not top_unit.is_empty():
		print("top_supply=", battle._supply_ok(top_unit))

	# --- 迷雾 ---
	var visible_any := false
	for u in battle._units:
		if str(u["side"]) == "D" and battle._visible_to_a(u):
			visible_any = true
	print("fog_visible_some=", visible_any)
	battle._fog = false
	var visible_all := true
	for u in battle._units:
		if str(u["side"]) == "D" and not battle._visible_to_a(u):
			visible_all = false
	print("reveal_all=", visible_all)

	# --- 自动结算仍正常 ---
	battle.auto_resolve()
	print("auto_finished=", battle._finished)
	quit(0 if bold_ok else 1)
