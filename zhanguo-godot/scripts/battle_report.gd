extends Control
class_name BattleReport

## 战报卡：HOI4 式静态结算报告，替代原战斗演示画面。
## 胜负仍由 Warfare 结算；本卡只负责把结果与逐项结算成文展示。

signal closed

var _result := {}
var _from_name := ""
var _to_name := ""
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if OS.has_feature("web"):
		_font = load("res://assets/fonts/NotoSansSC-Bold-Sub.otf")
	else:
		_font = SystemFont.new()
		_font.font_names = PackedStringArray([
			"Microsoft YaHei UI", "Microsoft YaHei", "SimSun",
			"Noto Sans CJK SC", "Source Han Sans SC", "sans-serif"
		])
		_font.font_weight = 700


func setup(result: Dictionary, from_name: String, to_name: String) -> void:
	_result = result
	_from_name = from_name
	_to_name = to_name
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_close()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()


func _close() -> void:
	visible = false
	closed.emit()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05, 0.80))
	var w := minf(size.x - 120.0, 620.0)
	var h := minf(size.y - 140.0, 400.0)
	var origin := Vector2((size.x - w) * 0.5, (size.y - h) * 0.5)
	# 卡底：青铜双线 + 金角
	draw_rect(Rect2(origin, Vector2(w, h)), Color("#141b22"))
	draw_rect(Rect2(origin, Vector2(w, h)), Color("#6a5a2e"), false, 2.0)
	draw_rect(Rect2(origin + Vector2(3.0, 3.0), Vector2(w - 6.0, h - 6.0)), Color(1.0, 0.84, 0.31, 0.35), false, 1.0)
	var cw := 14.0
	draw_line(origin, origin + Vector2(cw, 0), Color("#ffd54f"), 3.0)
	draw_line(origin, origin + Vector2(0, cw), Color("#ffd54f"), 3.0)
	draw_line(origin + Vector2(w, h), origin + Vector2(w - cw, h), Color("#ffd54f"), 3.0)
	draw_line(origin + Vector2(w, h), origin + Vector2(w, h - cw), Color("#ffd54f"), 3.0)

	var x := origin.x + 20.0
	var y := origin.y + 34.0
	# 标题
	draw_string(_font, Vector2(x, y), "战 报", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#ffd54f"))
	draw_string(_font, Vector2(x + 78.0, y), "%s 攻 %s" % [_from_name, _to_name],
		HORIZONTAL_ALIGNMENT_LEFT, w - 120.0, 16, Color("#c9b98a"))
	# 结果大字（印鉴风）
	var win := bool(_result.get("win", false))
	var res_txt := "攻 方 胜" if win else "守 方 守 住"
	var res_col := Color("#8cbb6c") if win else Color("#e57373")
	var stamp := Rect2(Vector2(origin.x + w - 150.0, origin.y + 14.0), Vector2(132.0, 40.0))
	draw_rect(stamp, Color(0.12, 0.05, 0.04, 0.95))
	draw_rect(stamp, res_col, false, 2.0)
	draw_string(_font, stamp.position + Vector2(0, 27), res_txt,
		HORIZONTAL_ALIGNMENT_CENTER, stamp.size.x, 17, res_col)
	y += 30.0

	# 双方兵力行
	var atk_txt: String = "%s · %s · %d 兵" % [str(_result.get("attacker", "")), str(_result.get("atk_unit", "")), int(_result.get("atk_troops", 0))]
	var def_txt: String = "%s · %s · %d 兵" % [str(_result.get("defender", "")), str(_result.get("def_unit", "")), int(_result.get("def_troops", 0))]
	draw_string(_font, Vector2(x, y), "攻", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffd54f"))
	draw_string(_font, Vector2(x + 22.0, y), atk_txt, HORIZONTAL_ALIGNMENT_LEFT, w - 60.0, 15, Color("#e8e2cf"))
	y += 22.0
	draw_string(_font, Vector2(x, y), "守", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffd54f"))
	draw_string(_font, Vector2(x + 22.0, y), def_txt, HORIZONTAL_ALIGNMENT_LEFT, w - 60.0, 15, Color("#e8e2cf"))
	y += 16.0
	draw_line(Vector2(x, y), Vector2(origin.x + w - 20.0, y), Color(0.42, 0.35, 0.18, 0.8), 1.0)
	y += 22.0

	# 结算要素（两列）
	var pairs: Array = [
		["战力比", "%.2f" % float(_result.get("ratio", 0.0))],
		["兵种克制", "×%.2f" % float(_result.get("counter", 1.0))],
		["地形", str(_result.get("terrain", "")) + ("（关塞加成）" if float(_result.get("pass_mult", 1.0)) > 1.0 else "")],
		["阵型", _formation_name(str(_result.get("formation", "line")))],
		["攻方损失", "-%d" % int(_result.get("atk_loss", 0))],
		["守方损失", "-%d" % int(_result.get("def_loss", 0))],
	]
	var col_w := (w - 40.0) * 0.5
	for i in range(pairs.size()):
		var cx := x + (col_w + 16.0 if i % 2 == 1 else 0.0)
		var cy := y + float(i / 2) * 24.0
		draw_string(_font, Vector2(cx, cy), str(pairs[i][0]), HORIZONTAL_ALIGNMENT_LEFT, col_w * 0.5, 14, Color("#8fa3ad"))
		var loss_row: bool = i >= 4
		var vcol := Color("#e57373") if (loss_row and i == 4) else (Color("#8cbb6c") if loss_row else Color("#f2ecdc"))
		draw_string(_font, Vector2(cx + col_w * 0.5, cy), str(pairs[i][1]), HORIZONTAL_ALIGNMENT_LEFT, col_w * 0.5, 14, vcol)
	y += 3 * 24.0 + 4.0
	draw_line(Vector2(x, y), Vector2(origin.x + w - 20.0, y), Color(0.42, 0.35, 0.18, 0.8), 1.0)
	y += 22.0

	# 战报正文（战报文风三行）
	var lines: Array = _result.get("lines", [])
	for i in range(mini(3, lines.size())):
		draw_string(_font, Vector2(x, y), str(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, w - 40.0, 14, Color("#e8d9a8"))
		y += 20.0

	# 操作提示
	draw_string(_font, Vector2(origin.x + w - 150.0, origin.y + h - 14.0), "点击任意处 / Esc 关闭",
		HORIZONTAL_ALIGNMENT_RIGHT, 140.0, 12, Color("#7d8c96"))


func _formation_name(id: String) -> String:
	match id:
		"line": return "鱼丽"
		"wedge": return "雁行"
		"square": return "方圆"
		"arrow": return "锋矢"
	return id
