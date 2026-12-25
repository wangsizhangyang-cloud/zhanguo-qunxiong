extends Control
class_name BattleView

## 战术演示：战场格 + 阵型 + 兵种克制 + 简单位移动画。
## 实际胜负仍由 Warfare 结算；本视图负责把结算过程画出来。

signal finished

## 演示动画阶段时间节点（秒）：接战 → 交锋 → 胜负；逐项表随阶段联动高亮
const ATK_PHASE := "接战"
const CLASH_T := 1.0
const RESULT_T := 2.2

var _attacker := {}
var _defender := {}
var _result := {}
var _terrain := "平原"
var _formation := "line"
var _t := 0.0
var _playing := false
var _font: Font
var _done := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if OS.has_feature("web"):
		# Web 导出没有系统字体可回退，使用打包的 Noto Sans SC 子集（~1MB）
		_font = load("res://assets/fonts/NotoSansSC-Bold-Sub.otf")
	else:
		_font = SystemFont.new()
		_font.font_names = PackedStringArray([
			"Microsoft YaHei UI", "Microsoft YaHei", "SimSun",
			"Noto Sans CJK SC", "Source Han Sans SC", "sans-serif"
		])
		_font.font_weight = 700  # 全局加粗
	set_process(true)


func setup(attacker: Dictionary, defender: Dictionary, terrain: String, formation: String, result: Dictionary) -> void:
	_attacker = attacker
	_defender = defender
	_terrain = terrain
	_formation = formation
	_result = result
	_t = 0.0
	_done = false
	_playing = true


func _process(delta: float) -> void:
	if _playing:
		_t += delta
		if _t >= 3.2 and not _done:
			_done = true
			_playing = false
			finished.emit()
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.055, 0.07, 0.96))
	var w := minf(size.x - 80.0, 980.0)
	# 预留下方结果行 + 3 行战报 + 逐项结算表（约 300px），避免 900 高视口下表格被裁切
	var h := clampf(size.y - 420.0, 220.0, 560.0)
	var origin := Vector2((size.x - w) * 0.5, (size.y - h) * 0.5 - 20.0)
	# 战场底
	draw_rect(Rect2(origin, Vector2(w, h)), Color("#121b21"))
	var cols := 9
	var rows := 7
	var cw := w / cols
	var ch := h / rows
	var line_col := Color(0.30, 0.43, 0.50, 0.95)
	for i in range(cols):
		for j in range(rows):
			if (i + j) % 2 == 0:
				draw_rect(Rect2(origin + Vector2(i * cw, j * ch), Vector2(cw, ch)), Color(0.10, 0.16, 0.20, 0.55))
	for i in range(cols + 1):
		draw_line(origin + Vector2(i * cw, 0), origin + Vector2(i * cw, h), line_col, 2.0)
	for j in range(rows + 1):
		draw_line(origin + Vector2(0, j * ch), origin + Vector2(w, j * ch), line_col, 2.0)
	draw_rect(Rect2(origin, Vector2(w, h)), Color("#4d6877"), false, 2.0)

	var title := "战场 · %s · 阵型：%s" % [_terrain, _formation_name(_formation)]
	draw_string(_font, origin + Vector2(12, -18), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0c867"))
	var phase := ATK_PHASE if _t < CLASH_T else ("交锋" if _t < RESULT_T else "胜负")
	draw_string(_font, origin + Vector2(w - 120, -18), phase, HORIZONTAL_ALIGNMENT_RIGHT, 120, 16, Color("#a9bac6"))

	# 双方阵列：攻方在左，守方在右
	var atk_label := str(_attacker.get("unit", ""))
	var def_label := str(_defender.get("unit", ""))
	var atk_col := Color("#4f7396")
	var def_col := Color("#9e4a3f")
	var atk_x := origin.x + w * 0.18
	var def_x := origin.x + w * 0.82
	var mid_y := origin.y + h * 0.5
	var advance := clampf(_t / 1.4, 0.0, 1.0)
	var clash := clampf((_t - 1.0) / 1.2, 0.0, 1.0)
	var atk_pos: Vector2 = lerp(Vector2(atk_x, mid_y), Vector2(origin.x + w * 0.44, mid_y), advance)
	var def_pos: Vector2 = lerp(Vector2(def_x, mid_y), Vector2(origin.x + w * 0.56, mid_y), advance)
	_draw_block(atk_pos, atk_label, atk_col, 1.0 - clash * 0.25, "攻", int(_attacker.get("troops", 0)))
	_draw_block(def_pos, def_label, def_col, 1.0 - clash * 0.25, "守", int(_defender.get("troops", 0)))
	# 交锋闪光
	if _t > 1.0 and _t < 2.6:
		var a := 1.0 - absf(_t - 1.8) / 0.8
		draw_circle(Vector2(origin.x + w * 0.5, mid_y), 26.0 * maxf(0.2, a), Color(1.0, 0.82, 0.35, 0.35))
		draw_string(_font, Vector2(origin.x + w * 0.5 - 40, mid_y - 42), "斗", HORIZONTAL_ALIGNMENT_LEFT, -1, 33, Color("#ffd54f"))
	# 结果
	var res := "胜" if bool(_result.get("win", false)) else "败"
	var res_col := Color("#81c784") if res == "胜" else Color("#ef9a9a")
	var counter := float(_result.get("counter", 1.0))
	var ctext := "兵种克制 ×%.2f" % counter
	draw_string(_font, Vector2(origin.x + 12, origin.y + h + 24), "结果：%s    %s" % [res, ctext],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, res_col)
	var lines: Array = _result.get("lines", [])
	var y := origin.y + h + 44
	for i in range(mini(3, lines.size())):
		draw_string(_font, Vector2(origin.x + 12, y), str(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, w - 24, 15, Color("#e3eaf0"))
		y += 18
	# —— 逐项结算表（k/v 两列对齐） ——
	var table := _settlement_rows()
	if not table.is_empty():
		y += 10
		draw_string(_font, Vector2(origin.x + 12, y), "—— 逐项结算 ——", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f0c867"))
		y += 22
		var col_w := w * 0.5 - 24.0
		var half := int(ceil(table.size() / 2.0))
		var hl := highlight_range(_t)
		for i in range(table.size()):
			var row: Array = table[i]
			var cx := origin.x + 12.0 if i < half else origin.x + 12.0 + col_w + 24.0
			var cy := y + float(i % half) * 20.0
			var active := i >= hl.x and i < hl.y
			if active:
				draw_rect(Rect2(cx - 4.0, cy - 14.0, col_w + 4.0, 19.0), Color(0.94, 0.78, 0.4, 0.16))
			var key_col := Color("#f0c867") if active else Color("#adb9c4")
			var val_col := Color("#ffffff") if active else Color("#e8e2cf")
			draw_string(_font, Vector2(cx, cy), str(row[0]), HORIZONTAL_ALIGNMENT_LEFT, col_w * 0.55, 13, key_col)
			draw_string(_font, Vector2(cx + col_w * 0.55, cy), str(row[1]), HORIZONTAL_ALIGNMENT_LEFT, col_w * 0.45, 13, val_col)


## 当前演示阶段对应的「逐项结算」行区间 [起, 止)：
## 接战 = 攻方/守方（0–1）；交锋 = 战力比/兵种克制/地形/阵型（2–5）；胜负 = 损失/结果（6–8）
func highlight_range(t: float) -> Vector2i:
	if t < CLASH_T:
		return Vector2i(0, 2)
	if t < RESULT_T:
		return Vector2i(2, 6)
	return Vector2i(6, 9)


func _settlement_rows() -> Array:
	var rows: Array = []
	var r := _result
	if r.is_empty():
		return rows
	rows.append(["攻方", "%s：%d 兵（%s）" % [str(r.get("attacker", "")), int(r.get("atk_troops", 0)), str(r.get("atk_unit", ""))]])
	rows.append(["守方", "%s：%d 兵（%s）" % [str(r.get("defender", "")), int(r.get("def_troops", 0)), str(r.get("def_unit", ""))]])
	rows.append(["战力比", "%.2f" % float(r.get("ratio", 0.0))])
	rows.append(["兵种克制", "×%.2f" % float(r.get("counter", 1.0))])
	rows.append(["地形", str(r.get("terrain", "")) + ("（关塞加成）" if float(r.get("pass_mult", 1.0)) > 1.0 else "")])
	rows.append(["阵型", _formation_name(str(r.get("formation", "line")))])
	rows.append(["攻方损失", str(int(r.get("atk_loss", 0)))])
	rows.append(["守方损失", str(int(r.get("def_loss", 0)))])
	rows.append(["结果", "攻方胜" if bool(r.get("win", false)) else "守方守住"])
	return rows


func _draw_block(pos: Vector2, label: String, col: Color, scale: float, tag: String, troops := 0) -> void:
	var w := 110.0 * scale
	var h := 54.0 * scale
	var rect := Rect2(pos - Vector2(w * 0.5, h * 0.5), Vector2(w, h))
	draw_rect(rect, col)
	draw_rect(rect, Color("#d7e2e8"), false, 1.5)
	draw_string(_font, pos - Vector2(w * 0.5 - 8, 6), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffffff"))
	draw_string(_font, pos - Vector2(w * 0.5 - 26, 6), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffffff"))
	if troops > 0:
		draw_string(_font, pos + Vector2(-w * 0.5 + 8, h * 0.5 - 8), "%d 兵" % troops,
			HORIZONTAL_ALIGNMENT_LEFT, w - 16, 12, Color("#f4ead0"))


func _formation_name(id: String) -> String:
	match id:
		"line": return "鱼丽"
		"wedge": return "雁行"
		"square": return "方圆"
		"arrow": return "锋矢"
	return id
