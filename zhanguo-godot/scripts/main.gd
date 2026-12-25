extends Control

## 战国群雄 · Godot 4 垂直切片
## 目标：先把真实省份地图、数据浏览和回合骨架跑起来，再逐步移植 sim_layer.js。

## HOI4 式暗色调：深灰面板 + 金色强调 + 细边框（文字加粗提亮保证可读性）
const C_BG := Color("#16181d")
const C_PANEL := Color("#1e2127")
const C_PANEL_2 := Color("#262a31")
const C_LINE := Color("#3b4049")
const C_TEXT := Color("#e9eef4")
const C_DIM := Color("#b3bfca")
const C_GOLD := Color("#f0c867")
const C_RED := Color("#c96a5e")
const C_GREEN := Color("#8cbb6c")

var _provinces_data: Dictionary = {}
var _provinces: Array = []
var _province_by_id: Dictionary = {}
var _generals: Array = []
var _units: Array = []
var _nations: Dictionary = {}

var _map_view: MapView
var _tab: TabContainer
var _turn := 1
var _turn_label: Label
var _top_chips: Dictionary = {}     # HOI4 顶栏资源章：key -> {label, gain}
var _focus: FocusTree               # 国策树
var _focus_panel: FocusPanel        # 国策树绘制面板
var _focus_scroll: ScrollContainer  # 国策树横向滚动容器
var _focus_summary: RichTextLabel
var _rail_buttons: Dictionary = {}  # 左侧 HOI4 图标列：tab_index -> Button
var _siege_box: VBoxContainer       # 围城进度面板
var _siege_selected_pid := ""       # 记住围城下拉的选中项，刷新后恢复
var _log: RichTextLabel
var _province_detail: RichTextLabel
var _statecraft: Statecraft
var _warfare: Warfare
var _realm_box: VBoxContainer
var _army_province_select: OptionButton
var _army_detail: RichTextLabel
var _army_unit_select: OptionButton
var _army_target_select: OptionButton
var _army_general_select: OptionButton
var _army_troop_spin: SpinBox
var _army_formation_select: OptionButton
var _army_pid := ""
var _battle_overlay: Control
const BattleReport := preload("res://scripts/battle_report.gd")
var _annals: Array = []  # 灭国编年：{turn, nation, name}
var _chronicle: Array = []  # 史官纪事：{turn, text}（调停斡旋、称王建制等）
var _ending_overlay: Control
var _battle_report: BattleReport
var _tactical_overlay: Control
var _tactical_battle: TacticalBattle
var _tac_from := ""
var _tac_to := ""
var _tac_send := 0
var _corps_list: ItemList
var _corps_detail: RichTextLabel
var _corps_target_select: OptionButton
var _corps_general_select: OptionButton
var _siege_select: OptionButton
var _corps_selected_id := -1
var _proposal_box: VBoxContainer
var _ai_proposals: Array = []
var _diplomacy_box: VBoxContainer
var _dip_ui: DiplomacyUI
var _diplo_nation_select: OptionButton
var _diplo_mediator_select: OptionButton
var _diplo_province_select: OptionButton
var _diplo_general_select: OptionButton
var _diplo_detail: RichTextLabel
var _diplo_nation := ""
var _selected_province := ""
var _font: Font
var _rail_group: ButtonGroup
var _tut_overlay: Control
var _tut_step := 0
var _tut_title: Label
var _tut_body: RichTextLabel
var _tut_page: Label
var _tut_never: CheckBox

## 新手引導：分頁提示，可跳过并可从顶栏「?」重开
const TUT_STEPS := [
	["欢迎来到战国群雄（文明式操作）", "目标：以{国}立国，扫灭列国，「初并天下」。\n{味}\n• [b]左键点选城邑[/b]：直接征兵、兴修、派将、外交，一站式完成。\n• [b]右键点相邻省[/b]：选中我城后，右键友城直接调兵，右键敌城直接挥师进攻！\n• [b]空格 / 回车[/b]：推进下一回合。  [b]Esc[/b]：取消选城、关闭浮层。"],
	["顶栏与智能待办", "「金/粮」供征兵与兴修；「政」推行国策；「民/腐/信」影响内政与外交。\n顶栏右侧设有[b]智能待办提示[/b]（如「择定国策」「待批使节」），点一下即可直达待办事项。"],
	["左键选城 · 一站式指令", "左键点击地图上任一【我方城邑】，右侧直接弹出城池指令卡：\n可一键[b]征兵、兴修开发、换主将、分出军团[/b]，也可直接点邻省按钮出击或调防，无需在多个标签页间来回翻找。"],
	["右键地图 · 调兵与进攻", "选中我方有驻军的城邑（或军团）后：\n• 地图上[color=#81c784]绿框邻省[/color]：右键直接调派主力前往并跟随选中；\n• 地图上[color=#ef9a9a]红框邻省[/color]：右键直接挥师进攻或围城！"],
	["国策与百家学宫", "每回合政点 +2 起步。在「国策」页点已解锁的国策开始推行。\n先点免费的「承先君之志」；缺的学派可在「内政」页招揽百家游士。"],
	["围城与战术指挥", "可派独立军团多回合围城（或强攻），也可点「战术指挥」进入棋盘战场（左/右键点格移动、点敌军行进攻击）。\n棋盘内：[b]Tab[/b] 键切换下一支可动部队；[b]Shift+点击[/b] 强制行进——不自动行进攻击、不自动收兵，保持选中以便再补一刀。"],
	["下一回合（空格）", "按键盘[b]空格 / 回车[/b]或点顶栏「下一回合 ▶ [空格]」结算。\n军团未行动时结束回合会先[b]确认一次[/b]（可勾「本局不再询问」），空格连按有防抖防误触。\n每回合自动存档——谋定而后动，祝君成就帝业！\n快捷键速记：空格=结束回合 · Esc=退栈取消 · 1~5=页签 · E=军队页 · D=外交页 · Tab=战术切部队。"],
]

## 各国史味开场句（附在引导第 0 页；出处：《史记》等原句或近原文概括）
const NATION_TUT_FLAVOR := {
	"QIN": "「奋六世之余烈，振长策而御宇内。」——《过秦论》",
	"CHU": "「楚虽三户，亡秦必楚。」——《史记·项羽本纪》",
	"ZHAO": "胡服骑射，北破林胡、楼烦——《史记·匈奴列传》",
	"QI": "「齐地方二千余里，带甲数十万。」——《史记·苏秦列传》",
	"WEI": "魏氏武卒，天下之强军——《荀子·议兵》",
	"HAN": "「天下之强弓劲弩皆从韩出。」——《史记·苏秦列传》",
	"YAN": "燕昭王筑台求士，乐毅以下将相至——《史记·燕召公世家》",
	"YUE": "越王勾践，卧薪尝胆，君子死士六千——《史记·越王句践世家》",
	"W": "吴王阖闾，西破强楚，北威齐晋——《史记·吴太伯世家》",
	"SONG": "宋，膏腴之地，四战之国也——《战国策》",
	"ZHOU": "周天子，天下共主——奉天子之名，号令诸侯",
	"LU": "鲁，礼仪之邦，周公之后——《史记·鲁周公世家》",
	"ZS": "中山，千乘之国，扼燕赵之要冲——《战国策》",
}
var _side_panel: PanelContainer
var _side_toggle: Button
var _nation_overlay: Control
var _nation_flag: Label
var _prov_action_box: VBoxContainer
var _smart_btn: Button
var _end_btn: Button
var _end_confirm: Control        # 结束回合确认浮层
var _end_never: CheckBox         # 「本局不再询问」勾选
var _end_confirm_skip := false   # 本局跳过确认
var _last_end_ms := 0            # 回合结束防抖（空格连按/双击）


func _ready() -> void:
	if OS.has_feature("web"):
		# Web 导出没有系统字体可回退：使用 Noto Sans SC Bold 子集（全部文字加粗）
		_font = load("res://assets/fonts/NotoSansSC-Bold-Sub.otf")
		# 关闭低功耗模式：战报动画/战术层需要连续帧（默认按需重绘会冻结动画）
		OS.low_processor_usage_mode = false
	else:
		_font = SystemFont.new()
		_font.font_names = PackedStringArray([
			"Microsoft YaHei UI", "Microsoft YaHei", "SimSun",
			"Noto Sans CJK SC", "Source Han Sans SC", "sans-serif"
		])
		_font.font_weight = 700  # 全局加粗
	_apply_theme()
	_load_data()
	_statecraft = Statecraft.new()
	_statecraft.setup(_provinces_data, _generals, "QIN")
	_statecraft.set_adj(_provinces_data.get("adj", {}))
	_warfare = Warfare.new()
	_warfare.setup(_provinces_data, _units, _generals, _statecraft, "QIN")
	_warfare.set_adj(_provinces_data.get("adj", {}))
	_rail_group = ButtonGroup.new()
	_focus = FocusTree.new()
	_focus.setup(_statecraft)
	_statecraft.focus_mods = _focus.mods()
	_build_ui()
	_refresh_resources()
	_refresh_realm()
	_refresh_army_provinces()
	_refresh_corps()
	_refresh_diplomacy_nations()
	_refresh_ai_proposals()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tab="):
			_tab.current_tab = clampi(int(arg.get_slice("=", 1)), 0, 5)
	if not _provinces.is_empty():
		_select_province(str(_provinces[0].get("id", "")))
	_log_line("[color=#f0c867]Godot 4 原型启动：左键点击省份查看资料。[/color]")
	# 测试/截图模式（带命令行参数）跳过选国界面；正常启动先选国家
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		_show_nation_select()
	else:
		_apply_player("QIN", false)


## 开局国家选择界面：全屏覆盖，点选国家即开始
func _show_nation_select() -> void:
	if _nation_overlay != null:
		return
	_nation_overlay = Control.new()
	_nation_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nation_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.10, 0.97)
	_nation_overlay.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 18)
	_nation_overlay.add_child(box)

	var title := Label.new()
	title.text = "选 择 国 家"
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", C_GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	# 继续上次战局
	if SaveGame.exists():
		var cont := Button.new()
		cont.text = "▶ 继续上次战局"
		cont.custom_minimum_size = Vector2(240, 44)
		cont.add_theme_stylebox_override("normal", _stylebox(Color("#43341f"), C_GOLD, 3, 2))
		cont.add_theme_stylebox_override("hover", _stylebox(Color("#5c4a2b"), C_GOLD, 3, 2))
		cont.add_theme_color_override("font_color", C_GOLD)
		cont.add_theme_font_size_override("font_size", 17)
		cont.pressed.connect(func() -> void:
			Sounds.play("click")
			# 成功时 SaveGame.apply 内部 _apply_player 会关闭选国界面；
			# 失败（损坏/版本不兼容）则保留界面，提示后仍可重新选国。
			if not SaveGame.apply(self):
				_log_line("[color=#ef9a9a]读档失败：存档损坏或版本不兼容，请重新选国[/color]"))
		box.add_child(cont)
	var sub := Label.new()
	sub.text = "点击国家卡牌即以该国开局 · 滚轮缩放地图 · 中键拖动平移"
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", C_DIM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)

	# 有省份的国家按实力排序
	var list: Array = []
	for nid in _nations:
		var n: Dictionary = _nations[nid]
		var cnt := 0
		for p in _provinces:
			if str(p.get("owner", "")) == nid:
				cnt += 1
		if cnt > 0:
			list.append({"id": nid, "name": str(n.get("name", nid)), "cnt": cnt, "color": str(n.get("color", "#9a8f78"))})
	list.sort_custom(func(a, b): return int(a["cnt"]) > int(b["cnt"]))

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)
	for it in list:
		var b := Button.new()
		b.text = "%s\n%d 省" % [str(it["name"]), int(it["cnt"])]
		b.custom_minimum_size = Vector2(120, 74)
		var col := Color(str(it["color"]))
		var sb := _stylebox(Color(col.r * 0.5, col.g * 0.5, col.b * 0.5, 0.85), col.lightened(0.35), 3, 2)
		b.add_theme_stylebox_override("normal", sb)
		var sb_h := _stylebox(Color(col.r * 0.7, col.g * 0.7, col.b * 0.7, 1.0), col.lightened(0.6), 3, 2)
		b.add_theme_stylebox_override("hover", sb_h)
		var sb_p := _stylebox(Color(col.r * 0.8, col.g * 0.8, col.b * 0.8, 1.0), C_GOLD, 3, 3)
		b.add_theme_stylebox_override("pressed", sb_p)
		b.add_theme_color_override("font_color", Color("#f2ecdc"))
		b.add_theme_font_size_override("font_size", 19)
		var nid := str(it["id"])
		b.pressed.connect(func() -> void:
			_apply_player(nid, true))
		grid.add_child(b)
	add_child(_nation_overlay)


func _apply_player(nid: String, center := true) -> void:
	if _nation_overlay != null:
		_nation_overlay.queue_free()
		_nation_overlay = null
	_statecraft.setup(_provinces_data, _generals, nid)
	_statecraft.set_adj(_provinces_data.get("adj", {}))
	_warfare.setup(_provinces_data, _units, _generals, _statecraft, nid)
	_warfare.set_adj(_provinces_data.get("adj", {}))
	_focus = FocusTree.new()
	_focus.setup(_statecraft)
	_statecraft.focus_mods = _focus.mods()
	if _focus_panel != null:
		_focus_panel.focus_tree = _focus
		_focus_panel.rebuild()
	_turn = 1
	_annals.clear()
	_chronicle.clear()
	if _focus_scroll != null:
		_focus_scroll.scroll_horizontal = 0
	if _nation_flag != null:
		_nation_flag.text = str(_nations.get(nid, {}).get("name", nid))
	_refresh_resources()
	_refresh_realm()
	_refresh_army_provinces()
	_refresh_corps()
	_refresh_diplomacy_nations()
	_refresh_ai_proposals()
	_refresh_focus()  # 刷新国策摘要（政点/已定国策数）与面板
	# 选中并聚焦本国的首都（无首都则任一本国省份）
	var home := ""
	for p in _provinces:
		if str(p.get("owner", "")) == nid:
			if bool(p.get("cap", false)) or home == "":
				home = str(p.get("id", ""))
			if bool(p.get("cap", false)):
				break
	if home != "":
		_select_province(home)
		if center:
			_map_view.center_on(home, 2.0)
			if _tab != null:
				_tab.current_tab = 1
				_sync_rail()
	# 选国完成后：首次弹新手引导；启动国风战曲
	if not _tut_done():
		_tut_show(0)
	Sounds.play_music()
	if center:
		_log_line("[color=#f0c867]已选择 %s 开局。左键选城一键操作，右键相邻友城调兵、右键敌城进攻，空格推进下一回合。[/color]" % str(_nations.get(nid, {}).get("name", nid)))


func _load_data() -> void:
	_provinces_data = _load_json("res://data/provinces.json")
	_provinces = _provinces_data.get("provinces", [])
	_nations = _provinces_data.get("nations", {})
	_province_by_id.clear()
	for p in _provinces:
		_province_by_id[str(p.get("id", ""))] = p
	_generals = _load_json("res://data/generals.json")
	_units = _load_json("res://data/units.json")


func _load_json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("无法读取数据文件：" + path)
		return []
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed == null:
		push_error("JSON 解析失败：" + path)
		return []
	return parsed


func _apply_theme() -> void:
	var t := Theme.new()
	t.default_font = _font
	t.default_font_size = 18
	# 全局文字描边：深底上任何配色都保持高对比
	for cls in ["Label", "Button", "ItemList", "LineEdit", "RichTextLabel"]:
		t.set_constant("outline_size", cls, 3)
		t.set_color("font_outline_color", cls, Color(0.0, 0.0, 0.0, 0.92))
	t.set_color("font_color", "Label", C_TEXT)
	t.set_color("font_color", "Button", C_TEXT)
	t.set_color("font_hover_color", "Button", Color("#ffffff"))
	t.set_color("font_pressed_color", "Button", C_GOLD)
	t.set_font_size("font_size", "Button", 17)
	t.set_stylebox("normal", "Button", _stylebox(Color("#33373e"), C_LINE))
	t.set_stylebox("hover", "Button", _stylebox(Color("#41464e"), Color("#5c6470")))
	t.set_stylebox("pressed", "Button", _stylebox(Color("#3d4436"), C_GOLD))
	t.set_stylebox("panel", "PanelContainer", _stylebox(C_PANEL, C_LINE))
	t.set_stylebox("panel", "TabContainer", _stylebox(C_PANEL, C_LINE))
	t.set_stylebox("tab_selected", "TabContainer", _stylebox(C_PANEL_2, C_GOLD, 2, 2))
	t.set_stylebox("tab_unselected", "TabContainer", _stylebox(Color("#0f171c"), C_LINE, 4, 1))
	t.set_color("font_selected_color", "TabContainer", C_GOLD)
	t.set_color("font_unselected_color", "TabContainer", C_DIM)
	t.set_font_size("font_size", "TabContainer", 17)
	t.set_color("default_color", "RichTextLabel", C_TEXT)
	t.set_font_size("normal_font_size", "RichTextLabel", 18)
	t.set_color("font_color", "ItemList", C_TEXT)
	t.set_color("font_selected_color", "ItemList", Color("#fff3cf"))
	t.set_color("guide_color", "ItemList", Color(1, 1, 1, 0.04))
	t.set_stylebox("panel", "ItemList", _stylebox(Color("#1e2126"), C_LINE))
	t.set_stylebox("selected", "ItemList", _stylebox(Color("#3a3f47"), C_GOLD))
	t.set_stylebox("selected_focus", "ItemList", _stylebox(Color("#3a3f47"), C_GOLD))
	t.set_stylebox("normal", "LineEdit", _stylebox(Color("#1e2126"), C_LINE))
	t.set_stylebox("focus", "LineEdit", _stylebox(Color("#1e2126"), C_GOLD))
	t.set_color("font_color", "LineEdit", C_TEXT)
	t.set_color("font_placeholder_color", "LineEdit", Color(0.55, 0.63, 0.67, 0.75))
	t.set_color("caret_color", "LineEdit", C_GOLD)
	self.theme = t


func _stylebox(bg: Color, border: Color, radius := 2, border_w := 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 7.0
	sb.content_margin_bottom = 7.0
	return sb


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)

	# ---------- 顶栏（HOI4 式资源章） ----------
	var top := PanelContainer.new()
	top.custom_minimum_size = Vector2(0, 58)
	root.add_child(top)
	var top_margin := MarginContainer.new()
	top_margin.add_theme_constant_override("margin_left", 14)
	top_margin.add_theme_constant_override("margin_right", 14)
	top_margin.add_theme_constant_override("margin_top", 8)
	top_margin.add_theme_constant_override("margin_bottom", 8)
	top.add_child(top_margin)
	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	top_margin.add_child(top_h)

	# 国旗块：国名大字
	var nation_name := str(_nations.get(_statecraft.player, {}).get("name", _statecraft.player))
	var flag := PanelContainer.new()
	var flag_sb := _stylebox(Color("#43341f"), C_GOLD, 2, 2)
	flag_sb.content_margin_left = 12.0
	flag_sb.content_margin_right = 12.0
	flag_sb.content_margin_top = 4.0
	flag_sb.content_margin_bottom = 4.0
	flag.add_theme_stylebox_override("panel", flag_sb)
	var flag_label := Label.new()
	_nation_flag = flag_label
	flag_label.text = nation_name
	flag_label.add_theme_font_size_override("font_size", 26)
	flag_label.add_theme_color_override("font_color", C_GOLD)
	flag.add_child(flag_label)
	top_h.add_child(flag)

	# 资源章：金 / 粮 / 政点 / 民心 / 稳定 / 信誉
	_top_chips = {
		"gold": _make_chip(top_h, "金", "金", C_GOLD),
		"food": _make_chip(top_h, "粮", "粮", Color("#b8d67e")),
		"pp": _make_chip(top_h, "政", "政点", Color("#95c6e4")),
		"stability": _make_chip(top_h, "民", "民心", Color("#d8b4ea")),
		"corruption": _make_chip(top_h, "腐", "腐败", Color("#d89494")),
		"rep": _make_chip(top_h, "信", "信誉", Color("#a5dcc6")),
	}

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(spacer)

	_turn_label = Label.new()
	_turn_label.text = "第 1 回合"
	_turn_label.add_theme_font_size_override("font_size", 19)
	_turn_label.add_theme_color_override("font_color", Color("#e3e8ee"))
	top_h.add_child(_turn_label)

	var help_btn := Button.new()
	help_btn.text = "?"
	help_btn.tooltip_text = "新手引导"
	help_btn.custom_minimum_size = Vector2(34, 34)
	var help_sb := _stylebox(Color("#2b2f36"), C_LINE, 2, 1)
	help_btn.add_theme_stylebox_override("normal", help_sb)
	var help_sb_h := _stylebox(Color("#43341f"), C_GOLD, 2, 1)
	help_btn.add_theme_stylebox_override("hover", help_sb_h)
	help_btn.add_theme_color_override("font_color", C_GOLD)
	help_btn.add_theme_font_size_override("font_size", 20)
	help_btn.pressed.connect(func() -> void: _tut_show(0))
	top_h.add_child(help_btn)

	# 静音开关
	var mute_btn := Button.new()
	mute_btn.text = "静" if Sounds.is_mute() else "音"
	mute_btn.tooltip_text = "乐器音效开关（编钟/战鼓/鐃/埙/瑟/柝）"
	mute_btn.custom_minimum_size = Vector2(34, 34)
	mute_btn.add_theme_stylebox_override("normal", help_sb.duplicate())
	mute_btn.add_theme_stylebox_override("hover", help_sb_h.duplicate())
	mute_btn.add_theme_color_override("font_color", C_GOLD)
	mute_btn.add_theme_font_size_override("font_size", 18)
	mute_btn.pressed.connect(func() -> void:
		Sounds.set_mute(not Sounds.is_mute())
		mute_btn.text = "静" if Sounds.is_mute() else "音"
		Sounds.play("click"))
	top_h.add_child(mute_btn)

	# 音乐开关（国风战曲：筝琶/笛/战鼓/编钟）
	var music_btn := Button.new()
	music_btn.text = "乐" if Sounds.music_on() else "静"
	music_btn.tooltip_text = "背景音乐开关"
	music_btn.custom_minimum_size = Vector2(34, 34)
	music_btn.add_theme_stylebox_override("normal", help_sb.duplicate())
	music_btn.add_theme_stylebox_override("hover", help_sb_h.duplicate())
	music_btn.add_theme_color_override("font_color", C_GOLD)
	music_btn.add_theme_font_size_override("font_size", 14)
	music_btn.pressed.connect(func() -> void:
		music_btn.text = "乐" if Sounds.toggle_music() else "静"
		Sounds.play("click"))
	top_h.add_child(music_btn)

	# 手动读档
	var load_btn := Button.new()
	load_btn.text = "档"
	load_btn.tooltip_text = "读档：回到最近一次自动存档的战局"
	load_btn.custom_minimum_size = Vector2(34, 34)
	load_btn.add_theme_stylebox_override("normal", help_sb.duplicate())
	load_btn.add_theme_stylebox_override("hover", help_sb_h.duplicate())
	load_btn.add_theme_color_override("font_color", C_GOLD)
	load_btn.add_theme_font_size_override("font_size", 15)
	load_btn.pressed.connect(_on_manual_load)
	top_h.add_child(load_btn)

	# 手动存档
	var save_btn := Button.new()
	save_btn.text = "存"
	save_btn.tooltip_text = "存档：立即保存当前战局"
	save_btn.custom_minimum_size = Vector2(34, 34)
	save_btn.add_theme_stylebox_override("normal", help_sb.duplicate())
	save_btn.add_theme_stylebox_override("hover", help_sb_h.duplicate())
	save_btn.add_theme_color_override("font_color", C_GOLD)
	save_btn.add_theme_font_size_override("font_size", 15)
	save_btn.pressed.connect(func() -> void:
		var saved := SaveGame.write(self)
		Sounds.play("click")
		if saved:
			_log_line("[color=#81c784]战局已存档（第 %d 回合）[/color]" % _turn)
		else:
			_log_line("[color=#ef9a9a]存档失败：无法写入存档文件[/color]"))
	top_h.add_child(save_btn)

	# 文明式智能待办按钮（如：未选国策、有待批外交使节）
	var smart_btn := Button.new()
	smart_btn.text = "策 择定国策"
	smart_btn.tooltip_text = "文明式待办提示：点击直达当前待办事项"
	smart_btn.custom_minimum_size = Vector2(116, 34)
	var smart_sb := _stylebox(Color("#1f3643"), Color("#95c6e4"), 2, 1)
	smart_sb.content_margin_top = 6.0
	smart_sb.content_margin_bottom = 6.0
	smart_btn.add_theme_stylebox_override("normal", smart_sb)
	var smart_sb_h := _stylebox(Color("#2b4b5c"), C_GOLD, 2, 1)
	smart_sb_h.content_margin_top = 6.0
	smart_sb_h.content_margin_bottom = 6.0
	smart_btn.add_theme_stylebox_override("hover", smart_sb_h)
	smart_btn.add_theme_color_override("font_color", Color("#95c6e4"))
	smart_btn.add_theme_font_size_override("font_size", 16)
	smart_btn.pressed.connect(_on_smart_action)
	top_h.add_child(smart_btn)
	_smart_btn = smart_btn

	var end_btn := Button.new()
	end_btn.text = "下一回合 ▶ [空格]"
	end_btn.tooltip_text = "快捷键：空格 / 回车结束回合 · Esc 取消选城/关浮层 · 有未行动军团时先确认（可本局跳过）"
	end_btn.custom_minimum_size = Vector2(168, 34)
	var end_sb := _stylebox(Color("#43341f"), C_GOLD, 2, 2)
	end_sb.content_margin_top = 8.0
	end_sb.content_margin_bottom = 8.0
	end_btn.add_theme_stylebox_override("normal", end_sb)
	var end_sb_h := _stylebox(Color("#5c4a2b"), C_GOLD, 2, 2)
	end_sb_h.content_margin_top = 8.0
	end_sb_h.content_margin_bottom = 8.0
	end_btn.add_theme_stylebox_override("hover", end_sb_h)
	end_btn.add_theme_color_override("font_color", C_GOLD)
	end_btn.add_theme_font_size_override("font_size", 19)
	end_btn.pressed.connect(_request_end_turn)
	top_h.add_child(end_btn)
	_end_btn = end_btn

	# ---------- 中部：地图 + 侧栏 ----------
	var mid := HBoxContainer.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_theme_constant_override("separation", 0)
	root.add_child(mid)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_child(map_panel)

	_map_view = MapView.new()
	_map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_child(_map_view)
	_map_view.province_clicked.connect(_on_map_province_clicked)
	_map_view.province_right_clicked.connect(_on_map_province_right_clicked)
	_map_view.province_hovered.connect(_on_map_province_hovered)
	_map_view.hover_info_provider = Callable(self, "_map_hover_lines")
	_map_view.overlay_provider = Callable(self, "_map_overlay_data")
	_map_view.setup(_provinces_data)

	# ---------- 左侧 HOI4 图标列（悬浮于地图边缘） ----------
	# 注意：PanelContainer 会把子控件拉伸至整个内容区——必须把容器本身设为
	# MOUSE_FILTER_IGNORE，否则整条图标列会盖住地图、吃掉全部点击/滚轮。
	var rail := HBoxContainer.new()
	rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	rail.offset_left = 8.0
	rail.offset_top = 10.0
	rail.offset_bottom = -10.0
	rail.add_theme_constant_override("separation", 6)
	map_panel.add_child(rail)
	var rail_v := VBoxContainer.new()
	rail_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rail_v.add_theme_constant_override("separation", 7)
	rail.add_child(rail_v)
	var rail_tabs := [
		{"icon": "策", "tip": "国策树（键 1）", "tab": 0},
		{"icon": "省", "tip": "省份（键 2）", "tab": 1},
		{"icon": "军", "tip": "军队（键 3 / E）", "tab": 2},
		{"icon": "治", "tip": "内政（键 4）", "tab": 3},
		{"icon": "交", "tip": "外交（键 5 / D）", "tab": 4},
	]
	for rt_def in rail_tabs:
		var b := Button.new()
		b.text = str(rt_def["icon"])
		b.tooltip_text = str(rt_def["tip"])
		b.custom_minimum_size = Vector2(42, 42)
		var rb := _stylebox(Color("#23262c"), C_LINE, 2, 1)
		rb.content_margin_top = 6.0
		rb.content_margin_bottom = 6.0
		b.add_theme_stylebox_override("normal", rb)
		var rb_h := _stylebox(Color("#3a3f47"), Color("#5c6470"), 2, 1)
		rb_h.content_margin_top = 6.0
		rb_h.content_margin_bottom = 6.0
		b.add_theme_stylebox_override("hover", rb_h)
		var rb_on := _stylebox(Color("#43341f"), C_GOLD, 2, 2)
		rb_on.content_margin_top = 6.0
		rb_on.content_margin_bottom = 6.0
		b.add_theme_stylebox_override("pressed", rb_on)
		b.add_theme_font_size_override("font_size", 23)
		b.toggle_mode = true
		b.button_pressed = int(rt_def["tab"]) == 0
		b.button_group = _rail_group
		var tab_idx := int(rt_def["tab"])
		b.pressed.connect(func() -> void:
			Sounds.play("click")
			_tab.current_tab = tab_idx
			_sync_rail())
		rail_v.add_child(b)
		_rail_buttons[tab_idx] = b

	var side := PanelContainer.new()
	side.custom_minimum_size = Vector2(438, 0)
	mid.add_child(side)
	_side_panel = side
	# 右缘收起/呼出按钮（隐藏后仍可点击呼出）
	var side_toggle := Button.new()
	side_toggle.text = "»"
	side_toggle.tooltip_text = "收起 / 呼出右侧栏位"
	side_toggle.custom_minimum_size = Vector2(26, 0)
	side_toggle.toggle_mode = false
	side_toggle.pressed.connect(_toggle_side)
	mid.add_child(side_toggle)
	_side_toggle = side_toggle
	var side_margin := MarginContainer.new()
	side_margin.add_theme_constant_override("margin_left", 10)
	side_margin.add_theme_constant_override("margin_right", 10)
	side_margin.add_theme_constant_override("margin_top", 10)
	side_margin.add_theme_constant_override("margin_bottom", 10)
	side.add_child(side_margin)
	var side_v := VBoxContainer.new()
	side_v.add_theme_constant_override("separation", 8)
	side_margin.add_child(side_v)

	_tab = TabContainer.new()
	_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_v.add_child(_tab)
	_build_focus_tab()
	_build_province_tab()
	_build_army_tab()
	_build_realm_tab()
	_build_diplomacy_tab()
	_build_battle_overlay()
	_build_tutorial()
	# TabContainer 切换时同步图标列高亮
	_tab.tab_changed.connect(func(_i: int) -> void: _sync_rail())

	# ---------- 底部日志 ----------
	var bottom := PanelContainer.new()
	bottom.custom_minimum_size = Vector2(0, 126)
	root.add_child(bottom)
	var bottom_margin := MarginContainer.new()
	bottom_margin.add_theme_constant_override("margin_left", 14)
	bottom_margin.add_theme_constant_override("margin_right", 14)
	bottom_margin.add_theme_constant_override("margin_top", 7)
	bottom_margin.add_theme_constant_override("margin_bottom", 7)
	bottom.add_child(bottom_margin)
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_margin.add_child(_log)


func _toggle_side() -> void:
	if _side_panel == null:
		return
	_side_panel.visible = not _side_panel.visible
	_side_toggle.text = "»" if _side_panel.visible else "«"


func _make_tab(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	scroll.add_child(v)
	_tab.add_child(scroll)
	return v


func _make_rich() -> RichTextLabel:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rt


## HOI4 顶栏资源章：图标 + 当前值 + 每回合增量
func _make_chip(parent: Control, icon: String, name_cn: String, color: Color) -> Dictionary:
	var chip := PanelContainer.new()
	var sb := _stylebox(Color("#2b2f36"), C_LINE, 2, 1)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 3.0
	chip.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	chip.add_child(h)
	var ic := Label.new()
	ic.text = icon
	ic.add_theme_font_size_override("font_size", 18)
	h.add_child(ic)
	var val := Label.new()
	val.text = "0"
	val.add_theme_font_size_override("font_size", 19)
	val.add_theme_color_override("font_color", color)
	h.add_child(val)
	var gain := Label.new()
	gain.text = ""
	gain.add_theme_font_size_override("font_size", 15)
	gain.add_theme_color_override("font_color", Color("#7da55f"))
	h.add_child(gain)
	chip.tooltip_text = name_cn
	parent.add_child(chip)
	return {"value": val, "gain": gain, "panel": chip, "name": name_cn}


func _build_focus_tab() -> void:
	var v := _make_tab("国策")
	_focus_summary = _make_rich()
	v.add_child(_focus_summary)
	var hint := Label.new()
	hint.text = "政点每回合累积；点选已解锁的国策开始推行，耗时若干回合后永久生效。"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", C_DIM)
	v.add_child(hint)

	# 国策树横向平移控制条（窄侧栏里 7 列树需左右平移查看）
	var pan_row := HBoxContainer.new()
	pan_row.add_theme_constant_override("separation", 6)
	v.add_child(pan_row)
	var pan_l := Button.new()
	pan_l.text = "◀"
	pan_l.tooltip_text = "国策树向左平移"
	pan_l.custom_minimum_size = Vector2(38, 0)
	pan_l.pressed.connect(func() -> void:
		if _focus_scroll != null:
			_focus_scroll.scroll_horizontal = maxi(0, _focus_scroll.scroll_horizontal - 220))
	pan_row.add_child(pan_l)
	var pan_hint := Label.new()
	pan_hint.text = "国策树：◀ ▶ 平移 / 拖动滚动条 / 滚轮查看全树"
	pan_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pan_hint.add_theme_font_size_override("font_size", 14)
	pan_hint.add_theme_color_override("font_color", C_DIM)
	pan_row.add_child(pan_hint)
	var pan_r := Button.new()
	pan_r.text = "▶"
	pan_r.tooltip_text = "国策树向右平移"
	pan_r.custom_minimum_size = Vector2(38, 0)
	pan_r.pressed.connect(func() -> void:
		if _focus_scroll != null:
			_focus_scroll.scroll_horizontal += 220)
	pan_row.add_child(pan_r)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, 430)
	v.add_child(scroll)
	_focus_scroll = scroll
	_focus_panel = FocusPanel.new()
	_focus_panel.focus_tree = _focus
	_focus_panel.request_start.connect(_on_focus_start)
	scroll.add_child(_focus_panel)
	_focus_panel.rebuild()
	_refresh_focus()


func _refresh_focus() -> void:
	if _focus_summary == null or _focus == null:
		return
	var done_n := _focus.completed.size()
	_focus_summary.text = "[color=#95c6e4]政 政点 [b]%d[/b][/color]   已定国策 [b]%d/%d[/b]" % [
		int(_statecraft.pp), done_n, _focus.nodes.size()]
	_focus_panel.refresh()


func _on_focus_start(id: String) -> void:
	var r := _focus.start(id)
	if bool(r["ok"]):
		Sounds.play("build", -8.0)
	_log_line("[color=%s]%s[/color]" % ["#f0c867" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_statecraft.focus_mods = _focus.mods()
	_refresh_focus()
	_refresh_resources()


func _sync_rail() -> void:
	if _tab == null:
		return
	var cur := _tab.current_tab
	for idx in _rail_buttons.keys():
		var b: Button = _rail_buttons[idx]
		b.set_pressed_no_signal(int(idx) == cur)


func _build_province_tab() -> void:
	var v := _make_tab("省份")
	var hint := Label.new()
	hint.text = "文明式快捷面板：左键选城即可在此一键征兵/兴修/派将/外交，右键地图邻省直接调兵或进攻。"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", C_DIM)
	v.add_child(hint)
	_prov_action_box = VBoxContainer.new()
	_prov_action_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prov_action_box.add_theme_constant_override("separation", 6)
	v.add_child(_prov_action_box)
	_province_detail = _make_rich()
	_province_detail.custom_minimum_size = Vector2(0, 260)
	v.add_child(_province_detail)


func _build_battle_overlay() -> void:
	_battle_overlay = Control.new()
	_battle_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_battle_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_battle_overlay.visible = false
	add_child(_battle_overlay)
	_battle_report = BattleReport.new()
	_battle_report.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_battle_report.closed.connect(_close_battle)
	_battle_overlay.add_child(_battle_report)

	_tactical_overlay = Control.new()
	_tactical_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tactical_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_tactical_overlay.visible = false
	add_child(_tactical_overlay)
	_tactical_battle = TacticalBattle.new()
	_tactical_battle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tactical_battle.battle_finished.connect(_on_tactical_finished)
	_tactical_overlay.add_child(_tactical_battle)
	var tac_flow := HFlowContainer.new()
	tac_flow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	tac_flow.position = Vector2(-360, -52)
	tac_flow.size = Vector2(340, 38)
	_tactical_overlay.add_child(tac_flow)
	var end_tac := Button.new()
	end_tac.text = "结束战术回合"
	end_tac.tooltip_text = "快捷键：空格结束战术回合 · Tab 切换部队 · Shift+点击 强制行进"
	end_tac.pressed.connect(_on_tactical_end_turn)
	tac_flow.add_child(end_tac)
	var auto_tac := Button.new()
	auto_tac.text = "自动结算"
	auto_tac.pressed.connect(_on_tactical_auto)
	tac_flow.add_child(auto_tac)
	var reform := MenuButton.new()
	reform.text = "变阵"
	var pm := reform.get_popup()
	pm.add_item("鱼丽", 0)
	pm.add_item("雁行", 1)
	pm.add_item("方圆", 2)
	pm.add_item("锋矢", 3)
	pm.index_pressed.connect(_on_tactical_reform)
	tac_flow.add_child(reform)
	var retreat := Button.new()
	retreat.text = "撤退"
	retreat.pressed.connect(_on_tactical_retreat)
	tac_flow.add_child(retreat)


func _show_battle_view(result: Dictionary, from_pid: String, to_pid: String) -> void:
	if _battle_report == null or not bool(result.get("ok", false)):
		return
	var f: Dictionary = _province_by_id.get(from_pid, {})
	var t: Dictionary = _province_by_id.get(to_pid, {})
	# 战报逐项表显示国名而非国家代码（QIN -> 秦）
	var shown: Dictionary = result.duplicate(true)
	for side in ["attacker", "defender"]:
		var nid := str(shown.get(side, ""))
		if _nations.has(nid):
			shown[side] = str(_nations[nid].get("name", nid))
	_battle_report.setup(shown, str(f.get("name", from_pid)), str(t.get("name", to_pid)))
	_battle_overlay.visible = true


func _close_battle() -> void:
	if _battle_overlay != null:
		_battle_overlay.visible = false


func _build_army_tab() -> void:
	var v := _make_tab("军队")
	var hint := Label.new()
	hint.text = "征兵、调兵、攻城、派将；盟军会随军出战，策反武将可在“派将”中选择。"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", C_DIM)
	v.add_child(hint)

	_army_province_select = OptionButton.new()
	_army_province_select.item_selected.connect(_on_army_province_selected)
	v.add_child(_army_province_select)

	_army_detail = _make_rich()
	_army_detail.custom_minimum_size = Vector2(0, 120)
	v.add_child(_army_detail)

	var unit_row := HBoxContainer.new()
	unit_row.add_theme_constant_override("separation", 6)
	var unit_lab := Label.new()
	unit_lab.text = "兵种"
	unit_lab.add_theme_color_override("font_color", C_DIM)
	unit_row.add_child(unit_lab)
	_army_unit_select = OptionButton.new()
	_army_unit_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_row.add_child(_army_unit_select)
	v.add_child(unit_row)

	var target_row := HBoxContainer.new()
	target_row.add_theme_constant_override("separation", 6)
	var target_lab := Label.new()
	target_lab.text = "目标"
	target_lab.add_theme_color_override("font_color", C_DIM)
	target_row.add_child(target_lab)
	_army_target_select = OptionButton.new()
	_army_target_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	target_row.add_child(_army_target_select)
	v.add_child(target_row)

	var troop_row := HBoxContainer.new()
	troop_row.add_theme_constant_override("separation", 6)
	var troop_lab := Label.new()
	troop_lab.text = "兵力"
	troop_lab.add_theme_color_override("font_color", C_DIM)
	troop_row.add_child(troop_lab)
	_army_troop_spin = SpinBox.new()
	_army_troop_spin.min_value = 100
	_army_troop_spin.max_value = 99999
	_army_troop_spin.step = 50
	_army_troop_spin.value = 300
	_army_troop_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	troop_row.add_child(_army_troop_spin)
	v.add_child(troop_row)

	var form_row := HBoxContainer.new()
	form_row.add_theme_constant_override("separation", 6)
	var form_lab := Label.new()
	form_lab.text = "阵型"
	form_lab.add_theme_color_override("font_color", C_DIM)
	form_row.add_child(form_lab)
	_army_formation_select = OptionButton.new()
	_army_formation_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for f in [["鱼丽·守", "line"], ["雁行·攻", "wedge"], ["方圆·御骑", "square"], ["锋矢·突", "arrow"]]:
		_army_formation_select.add_item(str(f[0]))
		_army_formation_select.set_item_metadata(_army_formation_select.item_count - 1, str(f[1]))
	form_row.add_child(_army_formation_select)
	v.add_child(form_row)

	var gen_row := HBoxContainer.new()
	gen_row.add_theme_constant_override("separation", 6)
	var gen_lab := Label.new()
	gen_lab.text = "主将"
	gen_lab.add_theme_color_override("font_color", C_DIM)
	gen_row.add_child(gen_lab)
	_army_general_select = OptionButton.new()
	_army_general_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_army_general_select.item_selected.connect(func(_i: int) -> void: _on_army_assign())
	gen_row.add_child(_army_general_select)
	v.add_child(gen_row)

	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 5)
	flow.add_theme_constant_override("v_separation", 5)
	v.add_child(flow)
	var recruit_btn := Button.new()
	recruit_btn.text = "征兵 300"
	recruit_btn.pressed.connect(_on_army_recruit)
	flow.add_child(recruit_btn)
	var move_btn := Button.new()
	move_btn.text = "调兵"
	move_btn.pressed.connect(_on_army_move)
	flow.add_child(move_btn)
	var atk_btn := Button.new()
	atk_btn.text = "急攻"
	atk_btn.pressed.connect(_on_army_attack)
	flow.add_child(atk_btn)
	var tac_btn := Button.new()
	tac_btn.text = "战术急攻"
	tac_btn.pressed.connect(_on_army_tactical)
	flow.add_child(tac_btn)
	var gen_btn := Button.new()
	gen_btn.text = "派将"
	gen_btn.pressed.connect(_on_army_assign)
	flow.add_child(gen_btn)

	var corps_title := Label.new()
	corps_title.text = "「团」独立军团 · 多回合围城 / 补给线"
	corps_title.add_theme_color_override("font_color", Color("#80cbc4"))
	v.add_child(corps_title)
	_corps_list = ItemList.new()
	_corps_list.custom_minimum_size = Vector2(0, 92)
	_corps_list.item_selected.connect(_on_corps_selected)
	v.add_child(_corps_list)
	_corps_detail = _make_rich()
	_corps_detail.custom_minimum_size = Vector2(0, 74)
	v.add_child(_corps_detail)
	_corps_target_select = OptionButton.new()
	_corps_target_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(_corps_target_select)
	_corps_general_select = OptionButton.new()
	_corps_general_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corps_general_select.item_selected.connect(func(_i: int) -> void: _on_corps_assign())
	v.add_child(_corps_general_select)

	var flow2 := HFlowContainer.new()
	flow2.add_theme_constant_override("h_separation", 5)
	flow2.add_theme_constant_override("v_separation", 5)
	v.add_child(flow2)
	var make_corps := Button.new()
	make_corps.text = "建军(用上方兵力)"
	make_corps.pressed.connect(_on_corps_create)
	flow2.add_child(make_corps)
	var corps_move := Button.new()
	corps_move.text = "军团移动"
	corps_move.pressed.connect(_on_corps_move)
	flow2.add_child(corps_move)
	var corps_siege := Button.new()
	corps_siege.text = "围城"
	corps_siege.pressed.connect(_on_corps_siege)
	flow2.add_child(corps_siege)
	var corps_assign := Button.new()
	corps_assign.text = "军团派将"
	corps_assign.pressed.connect(_on_corps_assign)
	flow2.add_child(corps_assign)
	var corps_disband := Button.new()
	corps_disband.text = "解散"
	corps_disband.pressed.connect(_on_corps_disband)
	flow2.add_child(corps_disband)
	var corps_merge := Button.new()
	corps_merge.text = "并入驻军"
	corps_merge.pressed.connect(_on_corps_merge)
	flow2.add_child(corps_merge)

	var siege_row := HBoxContainer.new()
	siege_row.add_theme_constant_override("separation", 5)
	var siege_lab := Label.new()
	siege_lab.text = "围城"
	siege_lab.add_theme_color_override("font_color", C_DIM)
	siege_row.add_child(siege_lab)
	_siege_select = OptionButton.new()
	_siege_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_siege_select.item_selected.connect(func(i: int) -> void:
		_siege_selected_pid = str(_siege_select.get_item_metadata(i)))
	siege_row.add_child(_siege_select)
	var assault := Button.new()
	assault.text = "强攻"
	assault.pressed.connect(_on_assault_siege)
	siege_row.add_child(assault)
	var abandon := Button.new()
	abandon.text = "撤围"
	abandon.pressed.connect(_on_abandon_siege)
	siege_row.add_child(abandon)
	v.add_child(siege_row)

	_siege_box = VBoxContainer.new()
	_siege_box.add_theme_constant_override("separation", 5)
	v.add_child(_siege_box)


func _refresh_army_provinces() -> void:
	if _army_province_select == null or _statecraft == null:
		return
	_army_province_select.set_block_signals(true)
	_army_province_select.clear()
	var idx := 0
	var found := -1
	for p in _statecraft.player_provinces():
		var pid := str(p.get("id", ""))
		var a = _warfare.army_at(pid) if _warfare != null else {"troops": 0}
		_army_province_select.add_item("%s · %d兵" % [str(p.get("name", pid)), int(a["troops"])])
		_army_province_select.set_item_metadata(idx, pid)
		if pid == _army_pid:
			found = idx
		idx += 1
	if found >= 0:
		_army_province_select.select(found)
	elif idx > 0:
		_army_province_select.select(0)
		_army_pid = str(_army_province_select.get_item_metadata(0))
	else:
		_army_pid = ""
	_army_province_select.set_block_signals(false)
	_refresh_army_detail()


func _on_army_province_selected(index: int) -> void:
	if index < 0 or _army_province_select == null:
		return
	_army_pid = str(_army_province_select.get_item_metadata(index))
	_refresh_army_detail()


func _refresh_army_detail() -> void:
	if _army_detail == null or _warfare == null:
		return
	if _army_pid == "":
		_army_detail.text = "[color=#a9bac6]暂无可指挥城邑。[/color]"
		return
	var p: Dictionary = _province_by_id.get(_army_pid, {})
	var a = _warfare.army_at(_army_pid)
	var al = _warfare.allied_at(_army_pid)
	var s := "[b][color=#f0c867]%s[/color][/b]  驻军 [b]%d[/b]  ·  %s  ·  主将 %s\n" % [
		str(p.get("name", _army_pid)), int(a.get("troops", 0)), str(a.get("unit", "")),
		("★" + str(a.get("general", ""))) if str(a.get("general", "")) != "" else "—"
	]
	if not al.is_empty():
		s += "[color=#66bb6a]盟军 %d（%s，剩 %d 回合）[/color]\n" % [
			int(al.get("troops", 0)), _statecraft.nation_name(str(al.get("from", ""))), int(al.get("turns", 0))
		]
	s += "[color=#a9bac6]城邑开发 Lv.%d；进攻需相邻敌城，调兵需相邻我城。[/color]" % int(_statecraft.dev.get(_army_pid, 0))
	_army_detail.text = s

	_army_unit_select.set_block_signals(true)
	_army_unit_select.clear()
	var cur_unit := str(a.get("unit", ""))
	var ui := 0
	for u in _units:
		var un := str(u.get("name", ""))
		# 特色兵种独占：他国不可征召（下拉直接过滤）
		if not _warfare.unit_available(un, _statecraft.player):
			if un == cur_unit:
				_army_unit_select.add_item("%s（异国特色，不可再征）" % un)
				_army_unit_select.set_item_disabled(_army_unit_select.item_count - 1, true)
				_army_unit_select.set_item_metadata(_army_unit_select.item_count - 1, un)
				_army_unit_select.select(_army_unit_select.item_count - 1)
				ui += 1
			continue
		_army_unit_select.add_item("%s  攻%s防%s" % [un, str(u.get("attack", "")), str(u.get("defense", ""))])
		_army_unit_select.set_item_metadata(ui, un)
		if un == cur_unit:
			_army_unit_select.select(ui)
		ui += 1
	_army_unit_select.set_block_signals(false)

	var adj: Dictionary = _provinces_data.get("adj", {})
	var targets: Array = adj.get(_army_pid, [])
	_army_target_select.set_block_signals(true)
	_army_target_select.clear()
	var ti := 0
	for q in targets:
		var qp: Dictionary = _province_by_id.get(str(q), {})
		if qp.is_empty():
			continue
		var owner := str(qp.get("owner", ""))
		var tag := "我" if owner == _statecraft.player else _statecraft.nation_name(owner)
		_army_target_select.add_item("%s · %s" % [str(qp.get("name", q)), tag])
		_army_target_select.set_item_metadata(ti, str(q))
		ti += 1
	_army_target_select.set_block_signals(false)

	_army_general_select.set_block_signals(true)
	_army_general_select.clear()
	_army_general_select.add_item("— 不派将 —")
	_army_general_select.set_item_metadata(0, "")
	var gi := 1
	for gname in _warfare.available_generals(_army_pid):
		var gd := _warfare.general_data(gname)
		var gloc := _warfare.general_location(str(gname))
		var gloc_name := str(_province_by_id.get(gloc, {}).get("name", gloc))
		var dist := _statecraft.province_distance(gloc, _army_pid) if _statecraft != null else 0
		var dtag := "本城" if dist == 0 else ("驻%s·距%d城" % [gloc_name, dist])
		_army_general_select.add_item("%s [%s · %s]" % [gname, str(gd.get("grade", "")), dtag])
		_army_general_select.set_item_metadata(gi, gname)
		if gname == str(a.get("general", "")):
			_army_general_select.select(gi)
		gi += 1
	_army_general_select.set_block_signals(false)

	_army_troop_spin.max_value = maxf(100.0, float(int(a.get("troops", 0))))
	_army_troop_spin.value = minf(_army_troop_spin.value, _army_troop_spin.max_value)


func _on_army_recruit() -> void:
	if _army_pid == "":
		return
	var unit := ""
	if _army_unit_select.selected >= 0:
		unit = str(_army_unit_select.get_item_metadata(_army_unit_select.selected))
	var r := _warfare.recruit(_army_pid, unit, 300)
	if bool(r["ok"]):
		Sounds.play("recruit")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_resources()
	_refresh_realm()
	_refresh_army_provinces()
	_refresh_selected_province_panel()


func _on_army_move() -> void:
	if _army_pid == "" or _army_target_select.selected < 0:
		return
	var to_pid := str(_army_target_select.get_item_metadata(_army_target_select.selected))
	var amount := int(_army_troop_spin.value)
	var r := _warfare.move(_army_pid, to_pid, amount)
	if bool(r["ok"]):
		Sounds.play("move")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_army_provinces()
	_refresh_selected_province_panel()
	_map_view.queue_redraw()


func _on_army_attack() -> void:
	if _army_pid == "" or _army_target_select.selected < 0:
		return
	var to_pid := str(_army_target_select.get_item_metadata(_army_target_select.selected))
	var amount := int(_army_troop_spin.value)
	var formation := "line"
	if _army_formation_select != null and _army_formation_select.selected >= 0:
		formation = str(_army_formation_select.get_item_metadata(_army_formation_select.selected))
	var from_pid := _army_pid
	var r := _warfare.attack(from_pid, to_pid, amount, formation, _statecraft.coordination_bonus(to_pid))
	if bool(r.get("ok", false)):
		Sounds.play("win" if bool(r.get("win", false)) else "lose")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) and bool(r.get("win", false)) else "#ef9a9a", str(r["msg"])])
	if bool(r.get("ok", false)):
		_show_battle_view(r, from_pid, to_pid)
	_refresh_resources()
	_refresh_army_provinces()
	_refresh_corps()
	_map_view.queue_redraw()
	if _selected_province != "":
		_select_province(_selected_province)
	if bool(r.get("ok", false)) and bool(r.get("win", false)):
		_check_annexation()  # 军队页急攻夺其最后一城时即时记入编年并判胜


func _on_army_tactical() -> void:
	if _army_pid == "" or _army_target_select.selected < 0:
		return
	var to_pid := str(_army_target_select.get_item_metadata(_army_target_select.selected))
	if to_pid == _army_pid:
		return
	Sounds.play("attack", -4.0)
	var f: Dictionary = _province_by_id.get(_army_pid, {})
	var t: Dictionary = _province_by_id.get(to_pid, {})
	if f.is_empty() or t.is_empty():
		return
	if str(t.get("owner", "")) == _statecraft.player:
		_log_line("[color=#ef9a9a]目标已是我方城邑[/color]")
		return
	if not _warfare._adjacent(_army_pid, to_pid):
		_log_line("[color=#ef9a9a]两城不相邻[/color]")
		return
	var amount := int(_army_troop_spin.value)
	var a = _warfare.army_at(_army_pid)
	if amount < 100 or amount > int(a.get("troops", 0)):
		_log_line("[color=#ef9a9a]出兵至少100，且不能超过驻军[/color]")
		return
	var atk_unit := str(a.get("unit", ""))
	var def_army = _warfare.army_at(to_pid)
	var def_unit := str(def_army.get("unit", ""))
	var atk_stats := _warfare.unit_data(atk_unit)
	var def_stats := _warfare.unit_data(def_unit)
	var formation := "line"
	if _army_formation_select != null and _army_formation_select.selected >= 0:
		formation = str(_army_formation_select.get_item_metadata(_army_formation_select.selected))
	_tac_from = _army_pid
	_tac_to = to_pid
	_tac_send = amount
	_tactical_battle.setup(
		{"unit": atk_unit, "troops": amount, "stats": atk_stats, "name": str(f.get("name", "")),
			"roster": _warfare.tactical_roster(atk_unit, amount)},
		{"unit": def_unit, "troops": int(def_army.get("troops", 0)), "stats": def_stats, "name": str(t.get("name", "")),
			"roster": _warfare.tactical_roster(def_unit, int(def_army.get("troops", 0)))},
		str(t.get("terrain", "平原")), formation)
	_tactical_overlay.visible = true


func _on_tactical_end_turn() -> void:
	if _tactical_battle != null:
		_tactical_battle._end_player_turn()


func _on_tactical_reform(index: int) -> void:
	if _tactical_battle != null:
		_tactical_battle.reform_formation(["line", "wedge", "square", "arrow"][index])

func _on_tactical_auto() -> void:
	if _tactical_battle != null:
		_tactical_battle.auto_resolve()


func _on_tactical_retreat() -> void:
	if _tactical_overlay == null:
		return
	var survivors := int(_tac_send * 0.9)
	var r := _warfare.apply_tactical_result(_tac_from, _tac_to, _tac_send,
		{"win": false, "atk_survivors": survivors, "def_survivors": int(_warfare.army_at(_tac_to).get("troops", 0)), "summary": "主动撤退"})
	_log_line("[color=#90caf9]%s[/color]" % str(r.get("msg", "")))
	_tactical_overlay.visible = false
	_refresh_army_provinces()
	_refresh_corps()
	_refresh_selected_province_panel()
	_map_view.queue_redraw()


func _on_tactical_finished(result: Dictionary) -> void:
	var r := _warfare.apply_tactical_result(_tac_from, _tac_to, _tac_send, result)
	Sounds.play("win" if bool(result.get("win", false)) else "lose")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(result.get("win", false)) else "#ef9a9a", str(r.get("msg", ""))])
	_tactical_overlay.visible = false
	_refresh_resources()
	_refresh_army_provinces()
	_refresh_corps()
	_map_view.queue_redraw()
	if _selected_province != "":
		_select_province(_selected_province)
	if bool(r.get("ok", false)) and bool(r.get("win", false)):
		_check_annexation()  # 战术破城同样即时入编年并判胜


func _on_army_assign() -> void:
	if _army_pid == "" or _army_general_select.selected < 0:
		return
	var gname := str(_army_general_select.get_item_metadata(_army_general_select.selected))
	var r := _warfare.assign_general(_army_pid, gname)
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_army_provinces()
	_refresh_selected_province_panel()


func _refresh_corps() -> void:
	if _corps_list == null or _warfare == null:
		return
	_corps_list.clear()
	var found := -1
	var idx := 0
	for c in _warfare.corps:
		var owner := str(c.get("owner", ""))
		var is_allied_ai := bool(c.get("ai", false)) and bool(c.get("expedition", false))
		var tag := "我" if owner == _statecraft.player and not bool(c.get("ai", false)) else ("盟" if is_allied_ai else "敌")
		var txt := "#%d [%s] %s · %d兵 · %s · 补给%d · %s" % [
			int(c.get("id", 0)), tag, _statecraft.nation_name(owner), int(c.get("troops", 0)),
			str(c.get("unit", "")), int(c.get("supply", 0)),
			str(_province_by_id.get(str(c.get("location", "")), {}).get("name", c.get("location", "")))
		]
		_corps_list.add_item(txt)
		_corps_list.set_item_metadata(idx, int(c.get("id", -1)))
		if int(c.get("id", -1)) == _corps_selected_id:
			found = idx
		idx += 1
	if found >= 0:
		_corps_list.select(found)
	elif idx > 0:
		_corps_list.select(0)
		_corps_selected_id = int(_corps_list.get_item_metadata(0))
	else:
		_corps_selected_id = -1
	_refresh_corps_detail()
	_refresh_sieges()


func _on_corps_selected(index: int) -> void:
	if index < 0 or _corps_list == null:
		return
	_corps_selected_id = int(_corps_list.get_item_metadata(index))
	_refresh_corps_detail()


func _refresh_corps_detail() -> void:
	if _corps_detail == null:
		return
	var c := _warfare.corps_by_id(_corps_selected_id) if _warfare != null else {}
	if c.is_empty():
		_corps_detail.text = "[color=#a9bac6]暂无军团。可在上方城邑选“建军”。[/color]"
		_corps_target_select.clear()
		_corps_general_select.clear()
		return
	var loc := str(c.get("location", ""))
	var own := str(c.get("owner", "")) == _statecraft.player and not bool(c.get("ai", false))
	var s := "[b]军团 #%d[/b]  %s · %d兵 · %s · 主将 %s\n" % [
		int(c.get("id", 0)), _statecraft.nation_name(str(c.get("owner", ""))), int(c.get("troops", 0)),
		str(c.get("unit", "")), ("★" + str(c.get("general", ""))) if str(c.get("general", "")) != "" else "—"
	]
	s += "位置 %s · 补给 %d/100 · 行动 %d/1" % [
		str(_province_by_id.get(loc, {}).get("name", loc)), int(c.get("supply", 0)), int(c.get("moves_left", 0))
	]
	if bool(c.get("ai", false)) and bool(c.get("expedition", false)):
		var plan_t := str(c.get("plan_target", ""))
		s += "\n[color=#66bb6a]盟军独立指挥：自动向玩家围城靠拢或自行围城，剩 %d 回合。[/color]" % int(c.get("turns_left", 0))
		if plan_t != "":
			s += "\n[color=#81c784]作战计划：%s（路线 %d 格）[/color]" % [
				str(_province_by_id.get(plan_t, {}).get("name", plan_t)), (c.get("plan_route", []) as Array).size()
			]
	elif bool(c.get("ai", false)) or str(c.get("owner", "")) != _statecraft.player:
		s += "\n[color=#ef9a9a]敌军围城军团：仅可查看，不可指挥（围城结算由回合推进）。[/color]"
	_corps_detail.text = s

	var adj: Dictionary = _provinces_data.get("adj", {})
	_corps_target_select.set_block_signals(true)
	_corps_target_select.clear()
	var ti := 0
	for q in (adj.get(loc, []) as Array):
		var qp: Dictionary = _province_by_id.get(str(q), {})
		if qp.is_empty():
			continue
		var tag := "我" if str(qp.get("owner", "")) == _statecraft.player else _statecraft.nation_name(str(qp.get("owner", "")))
		_corps_target_select.add_item("%s · %s" % [str(qp.get("name", q)), tag])
		_corps_target_select.set_item_metadata(ti, str(q))
		ti += 1
	_corps_target_select.set_block_signals(false)

	_corps_general_select.set_block_signals(true)
	_corps_general_select.clear()
	_corps_general_select.add_item("— 不派将 —")
	_corps_general_select.set_item_metadata(0, "")
	var gi := 1
	for gname in _warfare.available_generals(loc):
		var gd := _warfare.general_data(gname)
		_corps_general_select.add_item("%s [%s]" % [gname, str(gd.get("grade", ""))])
		_corps_general_select.set_item_metadata(gi, gname)
		if gname == str(c.get("general", "")):
			_corps_general_select.select(gi)
		gi += 1
	_corps_general_select.set_block_signals(false)
	_corps_general_select.disabled = not own


func _refresh_sieges() -> void:
	if _siege_select == null or _warfare == null:
		return
	_siege_select.set_block_signals(true)
	_siege_select.clear()
	var keep := -1
	var idx := 0
	for pid in _warfare.sieges.keys():
		var s: Dictionary = _warfare.sieges[pid]
		var p: Dictionary = _province_by_id.get(str(pid), {})
		_siege_select.add_item("%s · %s · %d回合 · 城防%.0f%%" % [
			str(p.get("name", pid)), _statecraft.nation_name(str(s.get("attacker", ""))),
			int(s.get("rounds", 0)), float(s.get("progress", 0.0))
		])
		_siege_select.set_item_metadata(idx, str(pid))
		if str(pid) == _siege_selected_pid:
			keep = idx
		idx += 1
	if keep >= 0:
		_siege_select.select(keep)
	elif idx > 0:
		_siege_select.select(0)
		_siege_selected_pid = str(_siege_select.get_item_metadata(0))
	else:
		_siege_selected_pid = ""
	_siege_select.set_block_signals(false)
	_siege_select.disabled = idx == 0
	_refresh_siege_box()


## 围城进度面板：每座被围城一张进度条卡
func _refresh_siege_box() -> void:
	if _siege_box == null:
		return
	_clear_children(_siege_box)
	if _warfare == null:
		return
	for pid in _warfare.sieges.keys():
		var s: Dictionary = _warfare.sieges[pid]
		var p: Dictionary = _province_by_id.get(str(pid), {})
		var progress := float(s.get("progress", 0.0))
		var wall := float(s.get("wall", 100.0))
		var frac := progress / maxf(1.0, wall)
		var card := PanelContainer.new()
		var sb := _stylebox(Color("#1e2126"), C_LINE, 2, 1)
		sb.content_margin_top = 5.0
		sb.content_margin_bottom = 5.0
		card.add_theme_stylebox_override("panel", sb)
		_siege_box.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)
		var head := Label.new()
		head.text = "县 %s  ·  %s围城  ·  第%d回合" % [
			str(p.get("name", pid)), _statecraft.nation_name(str(s.get("attacker", ""))), int(s.get("rounds", 0))]
		head.add_theme_font_size_override("font_size", 16)
		head.add_theme_color_override("font_color", C_GOLD)
		cv.add_child(head)
		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 1.0
		bar.value = clampf(frac, 0.0, 1.0)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 14)
		var bg_sb := StyleBoxFlat.new()
		bg_sb.bg_color = Color("#16181c")
		bg_sb.set_corner_radius_all(2)
		var fill_sb := StyleBoxFlat.new()
		fill_sb.bg_color = C_GOLD if frac < 0.99 else Color("#9fd487")
		fill_sb.set_corner_radius_all(2)
		bar.add_theme_stylebox_override("background", bg_sb)
		bar.add_theme_stylebox_override("fill", fill_sb)
		cv.add_child(bar)
		var info := Label.new()
		info.text = "城防 %.0f%% · 围军 %d · 补给 %d" % [progress, int(s.get("troops", 0)), int(s.get("supply", 0))]
		info.add_theme_font_size_override("font_size", 15)
		info.add_theme_color_override("font_color", C_DIM)
		cv.add_child(info)


func _on_assault_siege() -> void:
	if _warfare == null or _siege_select == null or _siege_select.selected < 0:
		return
	var pid := str(_siege_select.get_item_metadata(_siege_select.selected))
	var r := _warfare.assault_siege(pid)
	Sounds.play("attack", -4.0)
	if bool(r.get("win", false)):
		Sounds.play("win")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r.get("win", false)) else "#ef9a9a", str(r["msg"])])
	_refresh_resources()
	_refresh_army_provinces()
	_refresh_corps()
	_refresh_selected_province_panel()
	_map_view.queue_redraw()
	if bool(r.get("ok", false)) and bool(r.get("win", false)):
		_check_annexation()  # 强攻破城同样即时入编年并判胜


func _on_corps_create() -> void:
	if _army_pid == "":
		return
	var amount := int(_army_troop_spin.value)
	var r := _warfare.create_corps(_army_pid, amount)
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	if bool(r["ok"]):
		_corps_selected_id = int(r["corps"]["id"])
	_refresh_army_provinces()
	_refresh_corps()
	_refresh_selected_province_panel()
	_map_view.queue_redraw()


func _on_corps_move() -> void:
	if _corps_selected_id < 0 or _corps_target_select.selected < 0:
		return
	var to_pid := str(_corps_target_select.get_item_metadata(_corps_target_select.selected))
	var r := _warfare.move_corps(_corps_selected_id, to_pid)
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_army_provinces()
	_refresh_corps()
	_map_view.queue_redraw()


func _on_corps_siege() -> void:
	if _corps_selected_id < 0 or _corps_target_select.selected < 0:
		return
	var to_pid := str(_corps_target_select.get_item_metadata(_corps_target_select.selected))
	var r := _warfare.start_siege_from_corps(_corps_selected_id, to_pid, _statecraft.player, _statecraft.coordination_bonus(to_pid))
	if bool(r["ok"]):
		Sounds.play("siege")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_army_provinces()
	_refresh_corps()
	_map_view.queue_redraw()


func _on_corps_assign() -> void:
	if _corps_selected_id < 0 or _corps_general_select.selected < 0:
		return
	var gname := str(_corps_general_select.get_item_metadata(_corps_general_select.selected))
	var r := _warfare.assign_corps_general(_corps_selected_id, gname)
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_corps()


func _on_corps_merge() -> void:
	if _corps_selected_id < 0:
		return
	var r := _warfare.merge_corps(_corps_selected_id)
	_log_line("[color=#90caf9]%s[/color]" % str(r["msg"]))
	_corps_selected_id = -1
	_refresh_army_provinces()
	_refresh_corps()
	_map_view.queue_redraw()


func _on_corps_disband() -> void:
	if _corps_selected_id < 0:
		return
	var r := _warfare.disband_corps(_corps_selected_id)
	_log_line("[color=#90caf9]%s[/color]" % str(r["msg"]))
	_corps_selected_id = -1
	_refresh_army_provinces()
	_refresh_corps()
	_map_view.queue_redraw()


func _on_abandon_siege() -> void:
	if _siege_select.selected < 0:
		return
	var pid := str(_siege_select.get_item_metadata(_siege_select.selected))
	var r := _warfare.abandon_siege(pid)
	_log_line("[color=#90caf9]%s[/color]" % str(r["msg"]))
	_refresh_corps()
	_map_view.queue_redraw()


func _build_realm_tab() -> void:
	var v := _make_tab("内政")
	var hint := Label.new()
	hint.text = "法律定底盘，政策解近忧；民心与腐败逐回合改变产出。"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", C_DIM)
	v.add_child(hint)
	_realm_box = VBoxContainer.new()
	_realm_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_realm_box.add_theme_constant_override("separation", 7)
	v.add_child(_realm_box)
	_refresh_realm()

func _build_diplomacy_tab() -> void:
	if _dip_ui == null:
		_dip_ui = DiplomacyUI.new()
	_dip_ui.build(self)


func _refresh_ai_proposals() -> void:
	if _dip_ui != null:
		_dip_ui.refresh_proposals()


func _on_ai_proposal(index: int, accept: bool) -> void:
	if _dip_ui != null:
		_dip_ui.on_ai_proposal(index, accept)


func _on_ai_counter(index: int) -> void:
	if _dip_ui != null:
		_dip_ui.on_ai_counter(index)


func _refresh_diplomacy_nations() -> void:
	if _dip_ui != null:
		_dip_ui.refresh_nations()


func _on_diplo_nation_selected(index: int) -> void:
	if _dip_ui != null:
		_dip_ui.on_nation_selected(index)


func _refresh_diplomacy_detail() -> void:
	if _dip_ui != null:
		_dip_ui.refresh_detail()


func _on_diplo_action(kind: String) -> void:
	Sounds.play("diplomacy", -5.0)
	if _dip_ui != null:
		_dip_ui.on_action(kind)



func _make_card(parent: VBoxContainer, title: String, body: String, cite: String, btn_text: String, cb: Callable, disabled := false) -> void:
	var panel := PanelContainer.new()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	var t := Label.new()
	t.text = title
	t.add_theme_color_override("font_color", C_GOLD)
	t.add_theme_font_size_override("font_size", 18)
	head.add_child(t)
	vb.add_child(head)
	var b := RichTextLabel.new()
	b.bbcode_enabled = true
	b.fit_content = true
	b.scroll_active = false
	b.text = body
	vb.add_child(b)
	if cite != "":
		var c := Label.new()
		c.text = cite
		c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_theme_font_size_override("font_size", 14)
		c.add_theme_color_override("font_color", Color("#9caab5"))
		vb.add_child(c)
	var btn := Button.new()
	btn.text = btn_text
	btn.disabled = disabled
	btn.pressed.connect(cb)
	vb.add_child(btn)
	parent.add_child(panel)


func _refresh_realm() -> void:
	if _realm_box == null or _statecraft == null:
		return
	_clear_children(_realm_box)
	var inc := _statecraft.income()
	var stats := _make_rich()
	var law_name := "尚未立法"
	if _statecraft.law != "" and Statecraft.LAWS.has(_statecraft.law):
		law_name = str(Statecraft.LAWS[_statecraft.law]["name"])
	stats.text = "[color=#a9bac6]民心[/color] [b]%d[/b]    [color=#a9bac6]腐败[/color] [b]%d[/b]    [color=#a9bac6]金[/color] [b]%d[/b] (+%d)    [color=#a9bac6]粮[/color] [b]%d[/b] (+%d)\n" % [
		int(round(_statecraft.stability)), int(round(_statecraft.corruption)),
		int(_statecraft.gold), int(inc["gold"]), int(_statecraft.food), int(inc["food"])
	]
	stats.text += "[color=#a9bac6]现行法律[/color] [b]%s[/b]    政策 [b]%d/2[/b]\n" % [law_name, _statecraft.policies.size()]
	_realm_box.add_child(stats)

	var law_title := Label.new()
	law_title.text = "「法」法律 · 长期国策（只可选一）"
	law_title.add_theme_color_override("font_color", Color("#80cbc4"))
	_realm_box.add_child(law_title)
	for id in Statecraft.LAWS.keys():
		var L: Dictionary = Statecraft.LAWS[id]
		var cur: bool = _statecraft.law == id
		var cost: int = 0 if _statecraft.law == "" else 150
		var can: bool = (not cur) and _statecraft.can_change_law(_turn) and _statecraft.gold >= float(cost)
		var body := "%s\n[color=#81c784]%s[/color]" % [str(L["desc"]), _statecraft.effect_text(L["effects"])]
		var btn_text := "已行" if cur else ("立法" if cost == 0 else "立法(%d金)" % cost)
		if not cur and not _statecraft.can_change_law(_turn):
			btn_text = "冷却中"
		_make_card(_realm_box, "%s · %s" % [str(L["name"]), str(L["school"])], body, str(L["cite"]), btn_text, _on_enact_law.bind(id), not can)

	var pol_title := Label.new()
	pol_title.text = "「政」政策 · 限时诏令（最多两项）"
	pol_title.add_theme_color_override("font_color", Color("#80cbc4"))
	_realm_box.add_child(pol_title)
	for id in Statecraft.POLICIES.keys():
		var P: Dictionary = Statecraft.POLICIES[id]
		var active: bool = _statecraft.policies.has(id)
		var can: bool = (not active) and _statecraft.policies.size() < 2 and _statecraft.gold >= float(int(P["cost"]))
		var body := "%s\n[color=#81c784]%s[/color]" % [str(P["desc"]), _statecraft.effect_text(P["effects"])]
		var btn_text := "废止" if active else "颁布(%d金)" % int(P["cost"])
		if active:
			body += "\n[color=#f0c867]剩 %d 回合[/color]" % int(_statecraft.policies[id]["left"])
		_make_card(_realm_box, "%s · %d回合" % [str(P["name"]), int(P["turns"])], body, str(P["cite"]), btn_text, (_on_cancel_policy.bind(id) if active else _on_enact_policy.bind(id)), not active and not can)

	var dev_title := Label.new()
	dev_title.text = "「建」城邑开发与文官治城（开发每级+12%；文官不可带兵，驻城增金粮政点）"
	dev_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dev_title.add_theme_color_override("font_color", Color("#80cbc4"))
	_realm_box.add_child(dev_title)
	for p in _statecraft.player_provinces():
		var pid := str(p.get("id", ""))
		var d := int(_statecraft.dev.get(pid, 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var lab := Label.new()
		lab.text = "%s Lv.%d" % [str(p.get("name", pid)), d]
		lab.custom_minimum_size = Vector2(92, 0)
		row.add_child(lab)

		# 文官派驻下拉（即选即任）
		var cur_off := _statecraft.official_at(pid)
		var o_opt := OptionButton.new()
		o_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o_opt.add_item("— 未派文官 —")
		o_opt.set_item_metadata(0, "")
		var oi := 1
		for oname in _statecraft.available_officials(pid):
			var od := _statecraft.official_data(str(oname))
			var oloc := _statecraft.official_location(str(oname))
			var oloc_name := str(_province_by_id.get(oloc, {}).get("name", oloc))
			var odist := _statecraft.province_distance(oloc, pid)
			var odtag := "本城" if odist == 0 else ("驻%s·距%d" % [oloc_name, odist])
			o_opt.add_item("文·%s [%s +%d%%/%s]" % [
				str(oname), str(od.get("grade", "A")),
				int(od.get("gold_pct", 20)), odtag
			])
			o_opt.set_item_metadata(oi, str(oname))
			if str(oname) == cur_off:
				o_opt.select(oi)
			oi += 1
		o_opt.item_selected.connect(func(idx_o: int) -> void:
			var chosen_o := str(o_opt.get_item_metadata(idx_o))
			var ro := _statecraft.assign_official(pid, chosen_o)
			if bool(ro.get("ok", false)):
				Sounds.play("build", -6.0)
			_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(ro.get("ok", false)) else "#ef9a9a", str(ro.get("msg", ""))])
			_refresh_resources()
			_refresh_realm()
			_refresh_prov_actions()
			if _selected_province != "":
				_select_province(_selected_province))
		row.add_child(o_opt)

		var cost_g := 100 + d * 60
		var cost_f := 60 + d * 40
		var b := Button.new()
		if d >= 3:
			b.text = "上限"
			b.disabled = true
		else:
			b.text = "兴修(金%d/粮%d)" % [cost_g, cost_f]
			b.disabled = _statecraft.gold < cost_g or _statecraft.food < cost_f
			b.pressed.connect(_on_develop.bind(pid))
		row.add_child(b)
		_realm_box.add_child(row)

	if not _statecraft.recruited_generals.is_empty():
		var hall := Label.new()
		hall.text = "「贤」招贤馆 · 策反/客卿来投（文武分职：武将统兵，文官治城）"
		hall.add_theme_color_override("font_color", Color("#80cbc4"))
		_realm_box.add_child(hall)
		for gname in _statecraft.recruited_generals:
			var gl := Label.new()
			var is_off := _statecraft.is_official(str(gname))
			var grade := ""
			if is_off:
				grade = str(_statecraft.official_data(str(gname)).get("grade", "A"))
			else:
				for g in _generals:
					if str(g.get("name", "")) == str(gname):
						grade = str(g.get("grade", ""))
						break
			var role_tag := "文官·可治城" if is_off else "武将·可统兵"
			gl.text = "★ %s  [%s · %s]" % [str(gname), role_tag, grade]
			_realm_box.add_child(gl)

	# ---------- 学宫 · 诸子百家 ----------
	var ac_title := Label.new()
	ac_title.text = "「学」学宫 · 诸子百家（国策须相应学派立于学宫；百家游历四方，可招揽）"
	ac_title.add_theme_color_override("font_color", Color("#80cbc4"))
	ac_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_realm_box.add_child(ac_title)
	for school in _focus.ALL_SCHOOLS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var lab := Label.new()
		if _focus.native_schools().has(school):
			lab.text = "%s · 家学（历史本土）" % school
			lab.add_theme_color_override("font_color", C_GOLD)
			row.add_child(lab)
		elif _focus.has_school(school):
			lab.text = "%s · 已招揽（游士来投）" % school
			lab.add_theme_color_override("font_color", Color("#81c784"))
			row.add_child(lab)
		else:
			lab.text = "%s · 未立" % school
			lab.add_theme_color_override("font_color", C_DIM)
			lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lab)
			var btn := Button.new()
			btn.text = "招揽(金250/政10)"
			btn.disabled = _statecraft.gold < 250.0 or _statecraft.pp < 10.0
			btn.pressed.connect(_on_recruit_school.bind(school))
			row.add_child(btn)
		_realm_box.add_child(row)

	# 招揽客卿（游历谋士）
	var keqing_row := HBoxContainer.new()
	keqing_row.add_theme_constant_override("separation", 6)
	var klab := Label.new()
	klab.text = "客卿之制 · 重金聘他国游历谋士（商鞅/张仪/范雎皆以客卿入秦）"
	klab.add_theme_color_override("font_color", C_DIM)
	klab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	klab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	keqing_row.add_child(klab)
	var kbtn := Button.new()
	kbtn.text = "招客卿(金300/政15)"
	kbtn.disabled = _statecraft.gold < 300.0 or _statecraft.pp < 15.0
	kbtn.pressed.connect(_on_recruit_keqing)
	keqing_row.add_child(kbtn)
	_realm_box.add_child(keqing_row)


func _on_enact_law(id: String) -> void:
	var r := _statecraft.enact_law(id, _turn)
	if bool(r["ok"]):
		Sounds.play("build")
	_log_line("[color=#f0c867]%s[/color]" % str(r["msg"]))
	_refresh_resources()
	_refresh_realm()
	_refresh_diplomacy_detail()


func _on_enact_policy(id: String) -> void:
	var r := _statecraft.enact_policy(id)
	_log_line("[color=#f0c867]%s[/color]" % str(r["msg"]))
	_refresh_resources()
	_refresh_realm()


func _on_cancel_policy(id: String) -> void:
	var r := _statecraft.cancel_policy(id)
	_log_line("[color=#90caf9]%s[/color]" % str(r["msg"]))
	_refresh_resources()
	_refresh_realm()


func _on_develop(pid: String) -> void:
	var r := _statecraft.develop(pid)
	if bool(r["ok"]):
		Sounds.play("build")
	_log_line("[color=#81c784]%s[/color]" % str(r["msg"]))
	_refresh_resources()
	_refresh_realm()
	if _selected_province != "":
		_select_province(_selected_province)


func _on_recruit_school(school: String) -> void:
	var r := _focus.recruit_school(school)
	if bool(r["ok"]):
		Sounds.play("diplomacy", -5.0)
	_statecraft.focus_mods = _focus.mods()
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_resources()
	_refresh_realm()
	_refresh_focus()


func _on_recruit_keqing() -> void:
	var r := _statecraft.recruit_keqing()
	if bool(r["ok"]):
		Sounds.play("diplomacy", -5.0)
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r["ok"]) else "#ef9a9a", str(r["msg"])])
	_refresh_resources()
	_refresh_realm()
	_refresh_diplomacy_detail()









## 文明式全局快捷键：空格/回车推进回合（或关闭战报），Esc 文明式退栈，1~5 / E / D 切换页签
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if _nation_overlay != null or (_ending_overlay != null and _ending_overlay.visible):
		return
	# 结束回合确认浮层：空格/回车=确认，Esc=返回
	if _end_confirm != null and _end_confirm.visible:
		if event.is_action_pressed("end_turn"):
			_confirm_end_turn(true)
		elif event.is_action_pressed("close_overlay"):
			_confirm_end_turn(false)
		get_viewport().set_input_as_handled()
		return
	# Esc 退栈：教学 → 战报 → 取消选城 → 收侧栏
	if event.is_action_pressed("close_overlay"):
		if _tut_overlay != null and _tut_overlay.visible:
			_tut_close()
		elif _battle_overlay != null and _battle_overlay.visible:
			_close_battle()
		elif _selected_province != "":
			_clear_map_selection()
		elif _side_panel != null and _side_panel.visible:
			_toggle_side()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("end_turn"):
		if _tut_overlay != null and _tut_overlay.visible:
			if _tut_step >= TUT_STEPS.size() - 1:
				_tut_close()
			else:
				_tut_show(_tut_step + 1)
			get_viewport().set_input_as_handled()
			return
		if _battle_overlay != null and _battle_overlay.visible:
			_close_battle()
			get_viewport().set_input_as_handled()
			return
		if _tactical_overlay != null and _tactical_overlay.visible:
			_on_tactical_end_turn()
			get_viewport().set_input_as_handled()
			return
		_request_end_turn()
		get_viewport().set_input_as_handled()
		return
	# 页签切换：1~5 原有顺序，E=军队页、D=外交页
	if _tactical_overlay != null and _tactical_overlay.visible:
		return
	var tab := -1
	for i in range(5):
		if event.is_action_pressed("tab_%d" % (i + 1)):
			tab = i
			break
	if tab < 0:
		if event.is_action_pressed("tab_army"):
			tab = 2
		elif event.is_action_pressed("tab_diplo"):
			tab = 4
	if tab >= 0 and _tab != null:
		_tab.current_tab = tab
		_sync_rail()
		get_viewport().set_input_as_handled()


## 请求结束回合：防抖 0.6s + 未竟戎机确认（可本局跳过）
func _request_end_turn() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_end_ms < 600:
		return
	_last_end_ms = now
	if _end_confirm_skip or not _has_unfinished_orders():
		_on_end_turn()
	else:
		_open_end_confirm()


## 是否仍有可行动的独立军团（moves_left > 0）
func _has_unfinished_orders() -> bool:
	if _warfare == null:
		return false
	for c in _warfare.player_corps():
		if int(c.get("moves_left", 0)) > 0:
			return true
	return false


## 结束回合确认浮层（文明式：军团未动先请示）
func _open_end_confirm() -> void:
	if _end_confirm == null:
		_end_confirm = Control.new()
		_end_confirm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_end_confirm.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(_end_confirm)
		var bg := ColorRect.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(0.02, 0.04, 0.05, 0.55)
		_end_confirm.add_child(bg)
		var card := PanelContainer.new()
		card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		card.grow_horizontal = Control.GROW_DIRECTION_BOTH
		card.grow_vertical = Control.GROW_DIRECTION_BOTH
		card.custom_minimum_size = Vector2(380, 0)
		card.add_theme_stylebox_override("panel", _stylebox(Color("#242830"), C_GOLD, 3, 2))
		_end_confirm.add_child(card)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		card.add_child(v)
		var title := _make_rich()
		title.text = "[b][color=#f0c867]军团未动 · 尚有戎机[/color][/b]\n仍有可行动的独立军团。确定就此收兵、进入下一回合？"
		v.add_child(title)
		_end_never = CheckBox.new()
		_end_never.text = "本局不再询问（军团有余力时也直接结束）"
		_end_never.add_theme_font_size_override("font_size", 14)
		v.add_child(_end_never)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_END
		v.add_child(row)
		var back := Button.new()
		back.text = "返回"
		back.pressed.connect(func() -> void: _confirm_end_turn(false))
		row.add_child(back)
		var go := Button.new()
		go.text = "结束回合 ▶"
		go.pressed.connect(func() -> void: _confirm_end_turn(true))
		row.add_child(go)
	_end_confirm.visible = true


func _confirm_end_turn(yes: bool) -> void:
	if _end_confirm != null:
		if _end_never != null and _end_never.button_pressed:
			_end_confirm_skip = true
		_end_confirm.visible = false
	if yes:
		_on_end_turn()


## Esc 取消地图选城（退栈一层）
func _clear_map_selection() -> void:
	_selected_province = ""
	_map_view.set_selection("", [])
	_refresh_prov_actions()
	if _province_detail != null:
		_province_detail.text = "[color=#7a848d]（未选城邑：左键点选查看详情，Esc 取消选择）[/color]"


func _map_overlay_data() -> Dictionary:
	if _statecraft == null or _warfare == null:
		return {}
	return {
		"player": _statecraft.player,
		"armies": _warfare.armies,
		"corps": _warfare.corps,
		"sieges": _warfare.sieges,
	}


func _on_map_province_clicked(id: String) -> void:
	_select_province(id)
	if _side_panel != null and not _side_panel.visible:
		_toggle_side()
	if _tab != null:
		_tab.current_tab = 1  # 省份/城池一站式面板
		_sync_rail()


## 文明式右键指令：左键选中我方城邑/军团后，右键相邻友城直接调兵、右键相邻敌城直接进攻/围城
func _on_map_province_right_clicked(target_id: String) -> void:
	if _statecraft == null or _warfare == null or target_id == "":
		return
	var target_p: Dictionary = _province_by_id.get(target_id, {})
	if target_p.is_empty():
		return
	var target_owner := str(target_p.get("owner", ""))
	# 1) 若当前选中省驻有我方未行动的独立军团，且与目标相邻：优先指挥军团移动/围城
	for c in _warfare.player_corps():
		if str(c.get("location", "")) == _selected_province and int(c.get("moves_left", 0)) > 0:
			if _warfare._adjacent(_selected_province, target_id):
				var cid := int(c.get("id", -1))
				if target_owner == _statecraft.player:
					var rm := _warfare.move_corps(cid, target_id)
					if bool(rm.get("ok", false)):
						Sounds.play("move")
						_log_line("[color=#81c784]%s[/color]" % str(rm.get("msg", "")))
						_refresh_corps()
						_select_province(target_id)
						_map_view.queue_redraw()
						return
				else:
					var rs := _warfare.start_siege_from_corps(cid, target_id, _statecraft.player, _statecraft.coordination_bonus(target_id))
					if bool(rs.get("ok", false)):
						Sounds.play("siege")
						_log_line("[color=#81c784]%s[/color]" % str(rs.get("msg", "")))
						_refresh_corps()
						_refresh_prov_actions()
						_map_view.queue_redraw()
						return
	# 2) 若当前选中省为我方城邑，且与目标省相邻：右键友城调兵，右键敌城挥师进攻
	var from_pid := _selected_province
	var from_p: Dictionary = _province_by_id.get(from_pid, {})
	if not from_p.is_empty() and str(from_p.get("owner", "")) == _statecraft.player and _warfare._adjacent(from_pid, target_id):
		if target_owner == _statecraft.player:
			_quick_move(from_pid, target_id)
		else:
			_quick_attack(from_pid, target_id)
		return
	# 3) 若未选中相邻我城，但直接右键了与我方相邻的敌城：自动从相邻兵力最多的我城发起进攻
	if target_owner != _statecraft.player:
		var best_from := _best_adjacent_player_province(target_id)
		if best_from != "":
			_quick_attack(best_from, target_id)
			return
	# 否则将右键作为选中并查看该省
	_select_province(target_id)


func _best_adjacent_player_province(target_id: String) -> String:
	if _statecraft == null or _warfare == null:
		return ""
	var adj: Dictionary = _provinces_data.get("adj", {})
	var best_pid := ""
	var best_troops := 99
	for q in (adj.get(target_id, []) as Array):
		var qid := str(q)
		var qp: Dictionary = _province_by_id.get(qid, {})
		if str(qp.get("owner", "")) != _statecraft.player:
			continue
		var tr := int(_warfare.army_at(qid).get("troops", 0))
		if tr > best_troops:
			best_troops = tr
			best_pid = qid
	return best_pid


## 文明式默认出兵量：若城内兵力 >= 350 则留 100 守城、派出其余主力；否则全军出动
func _default_dispatch_troops(pid: String) -> int:
	if _warfare == null:
		return 300
	var total := int(_warfare.army_at(pid).get("troops", 0))
	if total <= 0:
		return 0
	if total >= 350:
		return total - 100
	return total


func _quick_move(from_pid: String, to_pid: String) -> void:
	if _warfare == null:
		return
	var amount := _default_dispatch_troops(from_pid)
	if amount < 50:
		_log_line("[color=#ef9a9a]%s 驻军不足，无法调动[/color]" % str(_province_by_id.get(from_pid, {}).get("name", from_pid)))
		return
	var r := _warfare.move(from_pid, to_pid, amount)
	if bool(r.get("ok", false)):
		Sounds.play("move")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r.get("ok", false)) else "#ef9a9a", str(r.get("msg", ""))])
	_refresh_army_provinces()
	if bool(r.get("ok", false)):
		_select_province(to_pid)
	else:
		_refresh_prov_actions()
	_map_view.queue_redraw()


func _quick_attack(from_pid: String, to_pid: String) -> void:
	if _warfare == null or _statecraft == null:
		return
	var amount := _default_dispatch_troops(from_pid)
	if amount < 100:
		_log_line("[color=#ef9a9a]%s 兵力不足 100，请先征兵或从邻城调兵[/color]" % str(_province_by_id.get(from_pid, {}).get("name", from_pid)))
		return
	var formation := "line"
	if _army_formation_select != null and _army_formation_select.selected >= 0:
		formation = str(_army_formation_select.get_item_metadata(_army_formation_select.selected))
	var r := _warfare.attack(from_pid, to_pid, amount, formation, _statecraft.coordination_bonus(to_pid))
	if bool(r.get("ok", false)):
		Sounds.play("win" if bool(r.get("win", false)) else "lose")
	_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(r.get("ok", false)) and bool(r.get("win", false)) else "#ef9a9a", str(r.get("msg", ""))])
	if bool(r.get("ok", false)):
		_show_battle_view(r, from_pid, to_pid)
	_refresh_resources()
	_refresh_army_provinces()
	_refresh_corps()
	if bool(r.get("win", false)):
		_select_province(to_pid)
	elif _selected_province != "":
		_select_province(_selected_province)
	_map_view.queue_redraw()
	_check_annexation()


func _quick_tactical(from_pid: String, to_pid: String) -> void:
	if _warfare == null or _statecraft == null:
		return
	var amount := _default_dispatch_troops(from_pid)
	if amount < 100:
		_log_line("[color=#ef9a9a]%s 兵力不足 100，无法发起战术进攻[/color]" % str(_province_by_id.get(from_pid, {}).get("name", from_pid)))
		return
	_army_pid = from_pid
	_refresh_army_detail()
	var found := false
	for i in range(_army_target_select.item_count):
		if str(_army_target_select.get_item_metadata(i)) == to_pid:
			_army_target_select.select(i)
			found = true
			break
	if not found:
		_log_line("[color=#ef9a9a]目标不在 %s 的邻接列表中[/color]" % str(_province_by_id.get(from_pid, {}).get("name", from_pid)))
		return
	_army_troop_spin.value = amount
	_on_army_tactical()


func _on_map_province_hovered(_id: String) -> void:
	pass


## 地图悬停 tooltip：名称/归属/地形/驻军 + 文明式右键行动提示
func _map_hover_lines(id: String) -> Array:
	var p: Dictionary = _province_by_id.get(id, {})
	if p.is_empty():
		return []
	var owner := str(p.get("owner", ""))
	var cap := " · 都城" if bool(p.get("cap", false)) else ""
	var lines := [str(p.get("name", "")) + cap]
	lines.append("归属：%s · %s" % [str(_nations.get(owner, {}).get("name", owner)), str(p.get("terrain", ""))])
	var prod: Dictionary = p.get("prod", {})
	var off_name := _statecraft.official_at(id) if _statecraft != null else ""
	if off_name != "":
		var ob := _statecraft.city_official_bonus(id)
		lines.append("产出：金 %s · 粮 %s（文·%s +%d%%）" % [
			str(prod.get("gold", 0)), str(prod.get("food", 0)), off_name, int(ob.get("gold_pct", 0))])
	else:
		lines.append("产出：金 %s · 粮 %s" % [str(prod.get("gold", 0)), str(prod.get("food", 0))])
	if _warfare != null:
		var a = _warfare.army_at(id)
		var t := int(a.get("troops", 0))
		var g_in := str(a.get("general", ""))
		var g_str := (" · 武·" + g_in) if g_in != "" else ""
		var gt := "驻军：%d · %s%s" % [t, str(a.get("unit", "")), g_str] if t > 0 else "驻军：无"
		lines.append(gt)
		if _statecraft != null and _selected_province != "" and _selected_province != id:
			var sel_p: Dictionary = _province_by_id.get(_selected_province, {})
			if str(sel_p.get("owner", "")) == _statecraft.player and _warfare._adjacent(_selected_province, id):
				var sel_name := str(sel_p.get("name", _selected_province))
				if owner == _statecraft.player:
					lines.append("▶ 右键：从 %s 调兵至此" % sel_name)
				else:
					lines.append("▶ 右键：从 %s 挥师进攻" % sel_name)
	return lines


## 刷新当前选城的「省份」页卡与详情（军队/内政页操作后保持两处数值一致）
func _refresh_selected_province_panel() -> void:
	if _selected_province == "" or not _province_by_id.has(_selected_province):
		return
	_refresh_prov_actions()
	var p: Dictionary = _province_by_id[_selected_province]
	_province_detail.text = _province_bbcode(p, _provinces_data.get("adj", {}).get(_selected_province, []))


func _select_province(id: String) -> void:
	if not _province_by_id.has(id):
		return
	Sounds.play("select", -10.0)
	_selected_province = id
	var p: Dictionary = _province_by_id[id]
	var owner := str(p.get("owner", ""))
	if _statecraft != null:
		if owner == _statecraft.player:
			_army_pid = id
			_refresh_army_provinces()
		elif _diplo_nation_select != null:
			_diplo_nation = owner
			for i in range(_diplo_nation_select.item_count):
				if str(_diplo_nation_select.get_item_metadata(i)) == owner:
					_diplo_nation_select.select(i)
					_refresh_diplomacy_detail()
					break
	var adj_map: Dictionary = _provinces_data.get("adj", {})
	var neighbors: Array = adj_map.get(id, [])
	_map_view.set_selection(id, neighbors)
	_refresh_prov_actions()
	_province_detail.text = _province_bbcode(p, neighbors)


## 文明式城池/部队/外交一站式快捷操作卡（挂在「省份」页顶部）
func _refresh_prov_actions() -> void:
	if _prov_action_box == null or _statecraft == null or _warfare == null:
		return
	_clear_children(_prov_action_box)
	if _selected_province == "" or not _province_by_id.has(_selected_province):
		return
	var pid := _selected_province
	var p: Dictionary = _province_by_id[pid]
	var owner := str(p.get("owner", ""))
	var adj: Dictionary = _provinces_data.get("adj", {})
	var neighbors: Array = adj.get(pid, [])

	var card := PanelContainer.new()
	var sb := _stylebox(Color("#242830"), C_GOLD if owner == _statecraft.player else C_LINE, 3, 2 if owner == _statecraft.player else 1)
	card.add_theme_stylebox_override("panel", sb)
	_prov_action_box.add_child(card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	card.add_child(cv)

	if owner == _statecraft.player:
		var a := _warfare.army_at(pid)
		var troops := int(a.get("troops", 0))
		var cur_unit := str(a.get("unit", _warfare.unit_for_nation(_statecraft.player)))
		var gen := str(a.get("general", ""))
		var dev_lv := int(_statecraft.dev.get(pid, 0))
		var head := _make_rich()
		head.text = "[b][color=#f0c867]「城」我方城邑 · %s[/color][/b]   驻军 [b]%d[/b]（%s） · 开发 Lv.%d" % [
			str(p.get("name", pid)), troops, cur_unit, dev_lv]
		cv.add_child(head)

		# 第一排：兵种选择 + 一键征兵 + 一键兴修
		var r1 := HFlowContainer.new()
		r1.add_theme_constant_override("h_separation", 6)
		r1.add_theme_constant_override("v_separation", 5)
		cv.add_child(r1)

		var u_opt := OptionButton.new()
		var ui := 0
		for u in _units:
			var un := str(u.get("name", ""))
			if not _warfare.unit_available(un, _statecraft.player):
				continue
			u_opt.add_item("%s (攻%s防%s)" % [un, str(u.get("attack", "")), str(u.get("defense", ""))])
			u_opt.set_item_metadata(ui, un)
			if un == cur_unit:
				u_opt.select(ui)
			ui += 1
		r1.add_child(u_opt)

		var rec_btn := Button.new()
		rec_btn.text = "+ 征兵 300"
		rec_btn.pressed.connect(func() -> void:
			var sel_u := cur_unit
			if u_opt.selected >= 0:
				sel_u = str(u_opt.get_item_metadata(u_opt.selected))
			var res := _warfare.recruit(pid, sel_u, 300)
			if bool(res.get("ok", false)):
				Sounds.play("recruit")
			_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(res.get("ok", false)) else "#ef9a9a", str(res.get("msg", ""))])
			_refresh_resources()
			_refresh_realm()
			_refresh_army_provinces()
			_refresh_prov_actions()
			_map_view.queue_redraw())
		r1.add_child(rec_btn)

		var dev_btn := Button.new()
		if dev_lv >= 3:
			dev_btn.text = "兴修已满 (Lv.3)"
			dev_btn.disabled = true
		else:
			var cg := 100 + dev_lv * 60
			var cf := 60 + dev_lv * 40
			dev_btn.text = "建·兴修 (金%d/粮%d)" % [cg, cf]
			dev_btn.disabled = _statecraft.gold < cg or _statecraft.food < cf
			dev_btn.pressed.connect(func() -> void: _on_develop(pid))
		r1.add_child(dev_btn)

		# 第二排：武将（带兵出战，不可治城；每回合移动 1 城） + 分出独立军团
		var r2 := HBoxContainer.new()
		r2.add_theme_constant_override("separation", 6)
		cv.add_child(r2)
		var glab := Label.new()
		glab.text = "武将(统兵)"
		glab.add_theme_color_override("font_color", C_DIM)
		r2.add_child(glab)
		var g_opt := OptionButton.new()
		g_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_opt.tooltip_text = "武将可统领本城驻军与军团提升攻防；每回合移动 1 座城，异地调将需按距离逐回合赴任"
		g_opt.add_item("— 未派武将 —")
		g_opt.set_item_metadata(0, "")
		var gi := 1
		for gname in _warfare.available_generals(pid):
			var gd := _warfare.general_data(gname)
			var g_pct := int(round(float(gd.get("overall", 6.0))))
			var gloc := _warfare.general_location(str(gname))
			var gloc_name := str(_province_by_id.get(gloc, {}).get("name", gloc))
			var gdist := _statecraft.province_distance(gloc, pid)
			var gdtag := "本城" if gdist == 0 else ("驻%s·距%d城" % [gloc_name, gdist])
			g_opt.add_item("武·%s [%s 战+%d%% · %s]" % [gname, str(gd.get("grade", "")), g_pct, gdtag])
			g_opt.set_item_metadata(gi, gname)
			if gname == gen:
				g_opt.select(gi)
			gi += 1
		g_opt.item_selected.connect(func(idx_g: int) -> void:
			var g_chosen := str(g_opt.get_item_metadata(idx_g))
			var rg := _warfare.assign_general(pid, g_chosen)
			_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(rg.get("ok", false)) else "#ef9a9a", str(rg.get("msg", ""))])
			_refresh_army_provinces()
			_refresh_prov_actions()
			_province_detail.text = _province_bbcode(p, neighbors)
			_map_view.queue_redraw())
		r2.add_child(g_opt)

		var corps_btn := Button.new()
		corps_btn.text = "团·分出军团"
		corps_btn.disabled = troops < 150
		corps_btn.pressed.connect(func() -> void:
			var send_t := _default_dispatch_troops(pid)
			var rc := _warfare.create_corps(pid, maxi(100, send_t))
			_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(rc.get("ok", false)) else "#ef9a9a", str(rc.get("msg", ""))])
			if bool(rc.get("ok", false)):
				_corps_selected_id = int(rc["corps"]["id"])
			_refresh_army_provinces()
			_refresh_corps()
			_refresh_prov_actions()
			_map_view.queue_redraw())
		r2.add_child(corps_btn)

		# 第二排之二：文官（治城创收，不可带兵；每回合移动 1 城）
		var r2_off := HBoxContainer.new()
		r2_off.add_theme_constant_override("separation", 6)
		cv.add_child(r2_off)
		var olab := Label.new()
		olab.text = "文官(治城)"
		olab.add_theme_color_override("font_color", C_DIM)
		r2_off.add_child(olab)
		var cur_off := _statecraft.official_at(pid)
		var o_opt := OptionButton.new()
		o_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o_opt.tooltip_text = "文官不可带兵；派驻城邑可大幅提升该城金/粮产出并增加国家政点；每回合移动 1 座城"
		o_opt.add_item("— 未派文官 —")
		o_opt.set_item_metadata(0, "")
		var oi := 1
		for oname in _statecraft.available_officials(pid):
			var od := _statecraft.official_data(str(oname))
			var oloc := _statecraft.official_location(str(oname))
			var oloc_name := str(_province_by_id.get(oloc, {}).get("name", oloc))
			var odist := _statecraft.province_distance(oloc, pid)
			var odtag := "本城" if odist == 0 else ("驻%s·距%d城" % [oloc_name, odist])
			o_opt.add_item("文·%s [%s 金+%d%%粮+%d%% · %s]" % [
				str(oname), str(od.get("grade", "A")),
				int(od.get("gold_pct", 20)), int(od.get("food_pct", 20)), odtag
			])
			o_opt.set_item_metadata(oi, str(oname))
			if str(oname) == cur_off:
				o_opt.select(oi)
			oi += 1
		o_opt.item_selected.connect(func(idx_o: int) -> void:
			var o_chosen := str(o_opt.get_item_metadata(idx_o))
			var ro := _statecraft.assign_official(pid, o_chosen)
			if bool(ro.get("ok", false)):
				Sounds.play("build", -6.0)
			_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(ro.get("ok", false)) else "#ef9a9a", str(ro.get("msg", ""))])
			_refresh_resources()
			_refresh_realm()
			_refresh_prov_actions()
			_province_detail.text = _province_bbcode(p, neighbors)
			_map_view.queue_redraw())
		r2_off.add_child(o_opt)

		# 若有武将或文官正在赴任本城途中，显示行进进度提示
		var g_tr := _warfare.general_transit_to(pid)
		var o_tr := _statecraft.official_transit_to(pid)
		if not g_tr.is_empty() or not o_tr.is_empty():
			var tr_lines: Array = []
			if not g_tr.is_empty():
				var gln := str(_province_by_id.get(str(g_tr["loc"]), {}).get("name", str(g_tr["loc"])))
				tr_lines.append("「途」武将 %s 赴任本城途中（现至 %s，尚需 %d 回合）" % [str(g_tr["name"]), gln, int(g_tr["eta"])])
			if not o_tr.is_empty():
				var oln := str(_province_by_id.get(str(o_tr["loc"]), {}).get("name", str(o_tr["loc"])))
				tr_lines.append("「途」文官 %s 赴任本城途中（现至 %s，尚需 %d 回合）" % [str(o_tr["name"]), oln, int(o_tr["eta"])])
			var tr_lab := Label.new()
			tr_lab.text = "\n".join(tr_lines)
			tr_lab.add_theme_font_size_override("font_size", 14)
			tr_lab.add_theme_color_override("font_color", Color("#95c6e4"))
			cv.add_child(tr_lab)

		# 第三排：文明式邻省一键出击 / 调兵（与地图右键完全对应）
		var n_hint := Label.new()
		n_hint.text = "邻省行动（直接右键地图邻省，或点下方快捷按钮）："
		n_hint.add_theme_font_size_override("font_size", 14)
		n_hint.add_theme_color_override("font_color", C_DIM)
		cv.add_child(n_hint)

		var r3 := HFlowContainer.new()
		r3.add_theme_constant_override("h_separation", 5)
		r3.add_theme_constant_override("v_separation", 5)
		cv.add_child(r3)
		for q in neighbors:
			var qid := str(q)
			var qp: Dictionary = _province_by_id.get(qid, {})
			if qp.is_empty():
				continue
			var q_owner := str(qp.get("owner", ""))
			var q_name := str(qp.get("name", qid))
			if q_owner != _statecraft.player:
				var q_troops := int(_warfare.army_at(qid).get("troops", 0))
				var abtn := Button.new()
				abtn.text = "攻·%s (%d)" % [q_name, q_troops]
				abtn.add_theme_color_override("font_color", Color("#ff8a80"))
				abtn.pressed.connect(func() -> void: _quick_attack(pid, qid))
				r3.add_child(abtn)
			else:
				var mbtn := Button.new()
				mbtn.text = "调·%s" % q_name
				mbtn.add_theme_color_override("font_color", Color("#a5d6a7"))
				mbtn.pressed.connect(func() -> void: _quick_move(pid, qid))
				r3.add_child(mbtn)

		# 若本地驻有我方独立军团，展示军团一键指令
		for c in _warfare.player_corps():
			if str(c.get("location", "")) != pid:
				continue
			var cid := int(c.get("id", -1))
			var crow := HFlowContainer.new()
			crow.add_theme_constant_override("h_separation", 5)
			crow.add_theme_constant_override("v_separation", 4)
			cv.add_child(crow)
			var clab := Label.new()
			clab.text = "「团」军团#%d (%d兵·行动%d)：" % [cid, int(c.get("troops", 0)), int(c.get("moves_left", 0))]
			clab.add_theme_color_override("font_color", Color("#80cbc4"))
			crow.add_child(clab)
			var merge_b := Button.new()
			merge_b.text = "并入驻军"
			merge_b.pressed.connect(func() -> void:
				_corps_selected_id = cid
				_on_corps_merge()
				_refresh_prov_actions())
			crow.add_child(merge_b)
			for q2 in neighbors:
				var qid2 := str(q2)
				var qp2: Dictionary = _province_by_id.get(qid2, {})
				if qp2.is_empty():
					continue
				var is_own2 := str(qp2.get("owner", "")) == _statecraft.player
				var cb := Button.new()
				cb.text = ("移·%s" if is_own2 else "围·%s") % str(qp2.get("name", qid2))
				cb.pressed.connect(func() -> void:
					if is_own2:
						var rm := _warfare.move_corps(cid, qid2)
						_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(rm.get("ok", false)) else "#ef9a9a", str(rm.get("msg", ""))])
						_refresh_corps()
						if bool(rm.get("ok", false)):
							_select_province(qid2)
					else:
						var rs := _warfare.start_siege_from_corps(cid, qid2, _statecraft.player, _statecraft.coordination_bonus(qid2))
						_log_line("[color=%s]%s[/color]" % ["#81c784" if bool(rs.get("ok", false)) else "#ef9a9a", str(rs.get("msg", ""))])
						_refresh_corps()
						_refresh_prov_actions()
					_map_view.queue_redraw())
				crow.add_child(cb)
	else:
		# 选中他国城邑：一键进攻 / 战术进攻 / 围城强攻 / 外交直达
		var a_def := _warfare.army_at(pid)
		var owner_name := _statecraft.nation_name(owner)
		var head_e := _make_rich()
		head_e.text = "[b][color=#ef9a9a]「敌」%s城邑 · %s[/color][/b]   守军 [b]%d[/b]（%s）" % [
			owner_name, str(p.get("name", pid)), int(a_def.get("troops", 0)), str(a_def.get("unit", ""))]
		cv.add_child(head_e)

		var ef := HFlowContainer.new()
		ef.add_theme_constant_override("h_separation", 6)
		ef.add_theme_constant_override("v_separation", 5)
		cv.add_child(ef)

		var best_from := _best_adjacent_player_province(pid)
		if best_from != "":
			var from_name := str(_province_by_id.get(best_from, {}).get("name", best_from))
			var atk_b := Button.new()
			atk_b.text = "攻·从 %s 挥师急攻" % from_name
			atk_b.add_theme_color_override("font_color", C_GOLD)
			atk_b.pressed.connect(func() -> void: _quick_attack(best_from, pid))
			ef.add_child(atk_b)

			var tac_b := Button.new()
			tac_b.text = "阵·战术指挥进攻"
			tac_b.pressed.connect(func() -> void: _quick_tactical(best_from, pid))
			ef.add_child(tac_b)

		if _warfare.sieges.has(pid):
			var s_info: Dictionary = _warfare.sieges[pid]
			var as_b := Button.new()
			as_b.text = "破·强攻破城 (围%.0f%%)" % float(s_info.get("progress", 0.0))
			as_b.add_theme_color_override("font_color", Color("#ff8a80"))
			as_b.pressed.connect(func() -> void:
				_siege_selected_pid = pid
				_refresh_sieges()
				_on_assault_siege()
				_refresh_prov_actions())
			ef.add_child(as_b)

		var dip_b := Button.new()
		dip_b.text = "交·与%s外交" % owner_name
		dip_b.pressed.connect(func() -> void:
			_diplo_nation = owner
			_refresh_diplomacy_nations()
			if _tab != null:
				_tab.current_tab = 4
				_sync_rail())
		ef.add_child(dip_b)

		var gift_b := Button.new()
		var gift_cost := int(Statecraft.ACTION_COST["gift"])
		gift_b.text = "礼·遣使亲善 (金%d)" % gift_cost
		gift_b.disabled = _statecraft.gold < float(gift_cost)
		gift_b.pressed.connect(func() -> void:
			_diplo_nation = owner
			_on_diplo_action("gift")
			_refresh_prov_actions())
		ef.add_child(gift_b)


func _on_end_turn() -> void:
	if _statecraft == null:
		return
	Sounds.play("end_turn")
	if _statecraft.province_count(_statecraft.player) <= 0:
		_log_line("[color=#ef9a9a]社稷倾覆：已无可守之城。[/color]")
		_show_defeat()
		return
	var res := _statecraft.advance_turn(_turn, _warfare)
	var war_reports: Array = []
	if _warfare != null:
		war_reports = _warfare.advance_turn(_turn)
	# 国策树推进
	var focus_done: Array = _focus.tick()
	_statecraft.focus_mods = _focus.mods()
	_turn += 1
	_turn_label.text = "第 %d 回合" % _turn
	_refresh_resources()
	for fname in focus_done:
		Sounds.play("focus")
		_log_line("[color=#f0c867]「成」国策已成：%s[/color]" % str(fname))
		if str(fname) in ["称王建制", "帝业之基"]:
			_chron_line("国策「%s」告成，霸业益固" % str(fname))
	_log_line("[color=#f0c867]—— 第 %d 回合开始 —— 金+%d 粮+%d[/color]" % [_turn, int(res["gold"]), int(res["food"])])
	var expired: Array = res.get("expired", [])
	for id in expired:
		_log_line("[color=#90caf9]政策到期：%s[/color]" % str(Statecraft.POLICIES.get(id, {}).get("name", id)))
	for rep in (res.get("counter_replies", []) as Array):
		Sounds.play("alert", -10.0)
		_log_line("[color=#90caf9]答复：%s[/color]" % str(rep))
	for rep in (res.get("official_reports", []) as Array):
		_log_line("[color=#81c784]%s[/color]" % str(rep))
	for rep in war_reports:
		_log_line("[color=#ef9a9a]战报：%s[/color]" % str(rep))
	var new_props: Array = _statecraft.generate_ai_proposals(_turn, _warfare) if _warfare != null else []
	for p in new_props:
		Sounds.play("alert", -8.0)
		_log_line("[color=#f0c867]「使」外交提案：%s[/color]" % str(p["text"]))
	_refresh_realm()
	_refresh_army_provinces()
	_refresh_corps()
	_refresh_diplomacy_nations()
	_refresh_ai_proposals()
	_refresh_focus()
	_refresh_prov_actions()
	_update_smart_btn()
	_map_view.queue_redraw()
	_check_annexation()
	# 自动存档（战局结束/败亡时不覆盖；--script 自检模式不落盘，避免测试产生存档垃圾/互相干扰）
	if (_ending_overlay == null or not _ending_overlay.visible) and not OS.get_cmdline_args().has("--script"):
		SaveGame.write(self)


## 史官纪事：记录重大史事（调停斡旋、称王建制等），随结局展示并写入存档
func _chron_line(text: String) -> void:
	_chronicle.append({"turn": _turn, "text": str(text)})
	if _chronicle.size() > 60:
		_chronicle.pop_front()


## 灭国编年与天下一统判定
func _check_annexation() -> void:
	if _ending_overlay != null and _ending_overlay.visible:
		return
	# 玩家诸城尽陷（含回合内被 AI 围城攻陷最后一城）→ 即时败亡结算
	if _statecraft.province_count(_statecraft.player) <= 0:
		_log_line("[color=#ef9a9a]社稷倾覆：诸城尽陷，社稷为墟。[/color]")
		_show_defeat()
		return
	for nid in _statecraft.nations.keys():
		if str(nid) == _statecraft.player:
			continue
		if _statecraft.province_count(str(nid)) <= 0:
			var already := false
			for a in _annals:
				if str(a.get("nation", "")) == str(nid):
					already = true
					break
			if not already:
				_annals.append({"turn": _turn, "nation": str(nid),
					"name": str(_statecraft.nation_name(str(nid)))})
				_statecraft.cleanup_annexed_nation(str(nid))  # 清理已亡国之条约/承诺/借道/协同
				if _warfare != null:
					_warfare.cancel_sieges_by(str(nid))  # 已亡国之残存围城一并解除
				_log_line("[color=#f0c867]史官记：第 %d 回合，%s 灭。[/color]" % [_turn, str(_statecraft.nation_name(str(nid)))])
	var all_gone := true
	for nid2 in _statecraft.nations.keys():
		if str(nid2) == _statecraft.player:
			continue
		if _statecraft.province_count(str(nid2)) > 0:
			all_gone = false
			break
	if all_gone and _statecraft.province_count(_statecraft.player) > 0:
		_show_ending()


## 天下一统结算（《史记·秦本纪》「初并天下为三十六郡」）
func _show_ending() -> void:
	if _ending_overlay != null and _ending_overlay.visible:
		return
	_ending_overlay = Control.new()
	_ending_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ending_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_ending_overlay)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.05, 0.94)
	_ending_overlay.add_child(bg)
	var rt := _make_rich()
	_ending_overlay.add_child(rt)
	var annals_txt := ""
	for a in _annals:
		annals_txt += "\u3000\u00b7 第 %d 回合，灭 %s\n" % [int(a.get("turn", 0)), str(a.get("name", ""))]
	if annals_txt == "":
		annals_txt = "\u3000\u00b7 （诸国已尽）\n"
	var chron_txt := ""
	for c in _chronicle:
		chron_txt += "\u3000\u00b7 第 %d 回合，%s\n" % [int(c.get("turn", 0)), str(c.get("text", ""))]
	var head := "[b][color=#f0c867][font_size=34]初并天下[/font_size][/color][/b]\n\n"
	head += "[color=#a9bac6]秦王政立二十六年，初并天下为三十六郡，号为始皇帝。[/color]\n"
	head += "[i][color=#9caab5]\u2014\u2014《史记·秦本纪》[/color][/i]\n\n"
	head += "[color=#e2eaf1]寡人以眇眇之身，兴兵诛暴乱，赖宗庙之灵，六王咸伏其辜，天下大定。[/color]\n"
	head += "[i][color=#9caab5]\u2014\u2014《史记·秦始皇本纪》[/color][/i]\n\n"
	head += "[b][color=#f0c867]灭国编年[/color][/b]\n" + annals_txt + "\n"
	if chron_txt != "":
		head += "[b][color=#f0c867]史官纪事[/color][/b]\n" + chron_txt + "\n"
	head += "[b][color=#f0c867]功业[/color][/b]\n"
	head += "\u3000\u00b7 用时 %d 回合\n" % _turn
	head += "\u3000\u00b7 得城 %d 座\n" % _statecraft.province_count(_statecraft.player)
	head += "\u3000\u00b7 灭国 %d\n\n" % _annals.size()
	head += "[color=#9caab5][i]海内为郡县，法令由一统，自上古以来未尝有。[/i][/color]"
	rt.text = head
	rt.custom_minimum_size = Vector2(640, 560)
	rt.position = Vector2(size.x * 0.5 - 320.0, 60.0)
	var again := Button.new()
	again.text = "再启一局"
	again.position = Vector2(size.x * 0.5 - 60.0, size.y - 90.0)
	again.pressed.connect(_on_restart)
	_ending_overlay.add_child(again)


## 社稷倾覆结算（《史记·秦始皇本纪》载《过秦论》）
func _show_defeat() -> void:
	if _ending_overlay != null and _ending_overlay.visible:
		return
	_ending_overlay = Control.new()
	_ending_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ending_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_ending_overlay)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.02, 0.02, 0.94)
	_ending_overlay.add_child(bg)
	var rt := _make_rich()
	_ending_overlay.add_child(rt)
	var annals_txt := ""
	for a in _annals:
		annals_txt += "\u3000\u00b7 第 %d 回合，灭 %s\n" % [int(a.get("turn", 0)), str(a.get("name", ""))]
	var chron_txt := ""
	for c in _chronicle:
		chron_txt += "\u3000\u00b7 第 %d 回合，%s\n" % [int(c.get("turn", 0)), str(c.get("text", ""))]
	var head := "[b][color=#ef9a9a][font_size=34]社稷倾覆[/font_size][/color][/b]\n\n"
	head += "[color=#e2eaf1]一夫作难而七庙堕，身死人手，为天下笑者，何也？\n仁义不施而攻守之势异也。[/color]\n"
	head += "[i][color=#9caab5]\u2014\u2014《史记·秦始皇本纪》载《过秦论》[/color][/i]\n\n"
	head += "[color=#a9bac6]功隳身戮，社稷为墟，不亦悲哉！[/color]\n"
	head += "[i][color=#9caab5]\u2014\u2014《资治通鉴·周纪》[/color][/i]\n\n"
	head += "[b][color=#f0c867]此前功业[/color][/b]\n"
	if annals_txt != "":
		head += annals_txt
	if chron_txt != "":
		head += chron_txt
	head += "\u3000\u00b7 历时 %d 回合\n" % _turn
	head += "\u3000\u00b7 亡于第 %d 回合\n\n" % _turn
	head += "[color=#9caab5][i]前事之不忘，后事之师也。[/i][/color]"
	rt.text = head
	rt.custom_minimum_size = Vector2(640, 560)
	rt.position = Vector2(size.x * 0.5 - 320.0, 60.0)
	var again := Button.new()
	again.text = "再启一局"
	again.position = Vector2(size.x * 0.5 - 60.0, size.y - 90.0)
	again.pressed.connect(_on_restart)
	_ending_overlay.add_child(again)


func _on_restart() -> void:
	SaveGame.clear()
	get_tree().reload_current_scene()


func _on_manual_load() -> void:
	if not SaveGame.exists():
		_log_line("[color=#ef9a9a]暂无存档（每回合结束自动存档）[/color]")
		return
	if SaveGame.apply(self):
		Sounds.play("build")
		_log_line("[color=#f0c867]读档完成：第 %d 回合战局已恢复[/color]" % _turn)
	else:
		_log_line("[color=#ef9a9a]读档失败：存档版本不兼容[/color]")


func _refresh_resources() -> void:
	if _statecraft == null:
		return
	var inc := _statecraft.income()
	var m := _statecraft.mods()
	var vals := {
		"gold": [int(_statecraft.gold), int(inc["gold"])],
		"food": [int(_statecraft.food), int(inc["food"])],
		"pp": [int(_statecraft.pp), int(round(2.0 + float(m.get("ppTurn", 0.0))))],
		"stability": [int(round(_statecraft.stability)), 0],
		"corruption": [int(round(_statecraft.corruption)), 0],
		"rep": [int(round(_statecraft.reputation)), 0],
	}
	for key in _top_chips.keys():
		if not vals.has(key):
			continue
		var chip: Dictionary = _top_chips[key]
		var v: Label = chip["value"]
		v.text = str(vals[key][0])
		var g: Label = chip["gain"]
		var gv := int(vals[key][1])
		g.text = ("+%d" % gv) if gv > 0 else ""
	var turn := _turn_label
	if turn != null:
		turn.text = "第 %d 回合" % _turn
	_update_smart_btn()


## 文明式右下/顶栏智能待办提示：自动检测「未择国策 / 待批使节 / 闲置军团」
func _update_smart_btn() -> void:
	if _smart_btn == null or _statecraft == null or _focus == null:
		return
	if not _statecraft.proposal_queue.is_empty():
		_smart_btn.visible = true
		_smart_btn.text = "使 待批使节 (%d)" % _statecraft.proposal_queue.size()
		_smart_btn.set_meta("act", "diplo")
		return
	if _focus.active.is_empty():
		for nid in _focus.nodes.keys():
			if bool(_focus.can_start(str(nid)).get("ok", false)):
				_smart_btn.visible = true
				_smart_btn.text = "策 择定国策"
				_smart_btn.set_meta("act", "focus")
				return
	if _warfare != null:
		for c in _warfare.player_corps():
			if int(c.get("moves_left", 0)) > 0:
				_smart_btn.visible = true
				_smart_btn.text = "团 军团待命"
				_smart_btn.set_meta("act", "corps:" + str(c.get("location", "")))
				return
	_smart_btn.visible = false


func _on_smart_action() -> void:
	if _smart_btn == null:
		return
	Sounds.play("click")
	if _side_panel != null and not _side_panel.visible:
		_toggle_side()
	var act := str(_smart_btn.get_meta("act", "focus"))
	if act == "diplo":
		if _tab != null:
			_tab.current_tab = 4
			_sync_rail()
	elif act.begins_with("corps:"):
		var loc := act.get_slice(":", 1)
		if loc != "":
			_select_province(loc)
			_map_view.center_on(loc, maxf(1.8, _map_view._zoom))
		if _tab != null:
			_tab.current_tab = 1
			_sync_rail()
	else:
		if _tab != null:
			_tab.current_tab = 0
			_sync_rail()


func _log_line(bbcode: String) -> void:
	if _log == null:
		return
	_log.append_text(bbcode + "\n")


func _province_bbcode(p: Dictionary, neighbors: Array) -> String:
	var owner := str(p.get("owner", ""))
	var nation: Dictionary = _nations.get(owner, {})
	var prod: Dictionary = p.get("prod", {})
	var s := "[b][color=#f0c867][font_size=24]%s[/font_size][/color][/b]\n" % str(p.get("name", ""))
	var cap := " · 都城" if bool(p.get("cap", false)) else ""
	s += "[color=#a9bac6]%s · %s%s[/color]\n\n" % [
		str(nation.get("name", owner)), str(p.get("terrain", "")), cap
	]
	s += "产出：金 [b]%s[/b] · 粮 [b]%s[/b]\n" % [
		str(prod.get("gold", 0)), str(prod.get("food", 0))
	]
	if _warfare != null:
		var a_p := _warfare.army_at(str(p.get("id", "")))
		var g_p := str(a_p.get("general", ""))
		if g_p != "":
			var gd_p := _warfare.general_data(g_p)
			s += "[color=#f0c867]主将（武将）：[b]%s[/b]（%s · 战力+%d%%）[/color]\n" % [
				g_p, str(gd_p.get("role", "武将")), int(round(float(gd_p.get("overall", 6.0))))]
			var g_hcite := str(Warfare.GENERAL_HOME_CITE.get(g_p, ""))
			if g_hcite != "":
				s += "[i][color=#9caab5]%s[/color][/i]\n" % g_hcite
	if _statecraft != null:
		var dev_lv := int(_statecraft.dev.get(str(p.get("id", "")), 0))
		s += "开发：Lv.%d（每级产出 +12%%）\n" % dev_lv
		var off_name := _statecraft.official_at(str(p.get("id", "")))
		if off_name != "":
			var od := _statecraft.official_data(off_name)
			s += "[color=#81c784]守臣（文官）：[b]%s[/b]（%s · %s）[/color]\n" % [
				off_name, str(od.get("role", "文官")), _statecraft.official_yield_text(off_name)]
			var o_hcite := str(od.get("home_cite", ""))
			if o_hcite != "":
				s += "[i][color=#9caab5]%s[/color][/i]\n" % o_hcite
			var ocite := str(od.get("cite", ""))
			if ocite != "":
				s += "[i][color=#9caab5]%s[/color][/i]\n" % ocite
	s += "经纬：%s, %s   格数：%s\n" % [
		str(p.get("lon", "")), str(p.get("lat", "")), str(p.get("cells", ""))
	]
	s += "\n[b]沿革[/b]\n%s\n\n" % str(p.get("vol", ""))
	var cite := str(p.get("cite", ""))
	if cite != "":
		s += "[i][color=#9caab5]%s[/color][/i]\n" % cite
	var cities: Array = p.get("cities", [])
	if not cities.is_empty():
		s += "\n[b]城邑（史料详注）[/b]\n"
		for c in cities:
			var ctag := str(c.get("type", ""))
			s += "[b]%s[/b]（%s）%s\n" % [str(c.get("name", "")), ctag, "·" + str(c.get("state", "")) if str(c.get("state", "")) != owner else ""]
			var ev = c.get("evidence", "")
			if ev is Array:
				ev = str(ev[0]) if not (ev as Array).is_empty() else ""
			if str(ev) != "":
				s += "  「%s」\n" % str(ev)
			var ccite := str(c.get("cite", ""))
			if ccite != "":
				s += "  [i][color=#9caab5]%s[/color][/i]\n" % ccite
		s += "\n"
	var names: Array = []
	for nid in neighbors:
		var np = _province_by_id.get(str(nid))
		if np != null:
			names.append(str(np.get("name", "")))
	s += "\n[b]邻接[/b]\n%s\n" % (" · ".join(names) if not names.is_empty() else "无")
	return s


func _tut_flag_path() -> String:
	return "user://settings.cfg"


func _tut_done() -> bool:
	var cf := ConfigFile.new()
	if cf.load(_tut_flag_path()) != OK:
		return false
	return bool(cf.get_value("ui", "tutorial_done", false))


func _tut_set_done(v: bool) -> void:
	var cf := ConfigFile.new()
	cf.load(_tut_flag_path())
	cf.set_value("ui", "tutorial_done", v)
	cf.save(_tut_flag_path())


func _build_tutorial() -> void:
	_tut_overlay = Control.new()
	_tut_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tut_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tut_overlay.visible = false
	add_child(_tut_overlay)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.custom_minimum_size = Vector2(480, 0)
	panel.offset_top = -260.0
	panel.offset_bottom = -18.0
	panel.offset_left = -250.0
	panel.offset_right = 250.0
	var psb := _stylebox(C_PANEL_2, C_GOLD, 2, 2)
	psb.content_margin_left = 14.0
	psb.content_margin_right = 14.0
	psb.content_margin_top = 10.0
	psb.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", psb)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_tut_overlay.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)

	var head := HBoxContainer.new()
	v.add_child(head)
	_tut_title = Label.new()
	_tut_title.add_theme_font_size_override("font_size", 21)
	_tut_title.add_theme_color_override("font_color", C_GOLD)
	_tut_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_tut_title)
	var close := Button.new()
	close.text = "× 关闭"
	close.pressed.connect(_tut_close)
	head.add_child(close)

	_tut_body = _make_rich()
	_tut_body.custom_minimum_size = Vector2(0, 108)
	v.add_child(_tut_body)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	v.add_child(nav)
	var prev := Button.new()
	prev.text = "◀ 上一步"
	prev.pressed.connect(func() -> void: _tut_show(maxi(0, _tut_step - 1)))
	nav.add_child(prev)
	_tut_page = Label.new()
	_tut_page.add_theme_color_override("font_color", C_DIM)
	_tut_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tut_page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(_tut_page)
	var next := Button.new()
	next.text = "下一步 ▶"
	next.pressed.connect(func() -> void:
		if _tut_step >= TUT_STEPS.size() - 1:
			_tut_close()
		else:
			_tut_show(_tut_step + 1))
	nav.add_child(next)

	_tut_never = CheckBox.new()
	_tut_never.text = "不再自动显示（可从顶栏「?」重开）"
	_tut_never.add_theme_font_size_override("font_size", 15)
	_tut_never.button_pressed = _tut_done()
	v.add_child(_tut_never)


func _tut_show(step: int) -> void:
	if _tut_overlay == null or TUT_STEPS.is_empty():
		return
	_tut_step = clampi(step, 0, TUT_STEPS.size() - 1)
	var st: Array = TUT_STEPS[_tut_step]
	var txt := str(st[1])
	# 跟随玩家所选国家：{国}=国名，{味}=该国史味开场句
	if _statecraft != null:
		var nn := str(_nations.get(_statecraft.player, {}).get("name", _statecraft.player))
		var flavor := str(NATION_TUT_FLAVOR.get(_statecraft.player, ""))
		txt = txt.replace("{国}", nn)
		txt = txt.replace("{味}", flavor)
	_tut_title.text = str(st[0])
	_tut_body.text = txt
	_tut_page.text = "%d / %d" % [_tut_step + 1, TUT_STEPS.size()]
	_tut_overlay.visible = true


func _tut_close() -> void:
	if _tut_overlay != null:
		_tut_overlay.visible = false
	if _tut_never != null and _tut_never.button_pressed:
		_tut_set_done(true)


func _clear_children(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


## HOI4 式国策树面板：节点按钮 + 连接线（_draw）
class FocusPanel:
	extends Control

	signal request_start(id: String)

	var focus_tree: FocusTree
	var node_buttons: Dictionary = {}

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS

	func rebuild() -> void:
		for c in get_children():
			remove_child(c)
			c.free()
		node_buttons.clear()
		var max_col := 0
		var max_row := 0
		for id in focus_tree.nodes.keys():
			var p: Array = focus_tree.node(id).get("pos", [0, 0]) as Array
			max_col = maxi(max_col, int(p[0]))
			max_row = maxi(max_row, int(p[1]))
		custom_minimum_size = Vector2(
			float(max_col) * (FocusTree.NODE_W + FocusTree.COL_GAP) + FocusTree.NODE_W + 24.0,
			float(max_row) * (FocusTree.NODE_H + FocusTree.ROW_GAP) + FocusTree.NODE_H + 24.0)
		for id in focus_tree.nodes.keys():
			var n := focus_tree.node(id)
			var b := Button.new()
			b.position = focus_tree.node_pos(n) + Vector2(8, 8)
			b.size = Vector2(FocusTree.NODE_W, FocusTree.NODE_H)
			b.tooltip_text = "%s\n%s\n[color=#adb9c4]%s[/color]" % [
				str(n.get("name", "")), str(n.get("desc", "")), str(n.get("cite", ""))]
			var nid := str(id)
			b.pressed.connect(func() -> void: request_start.emit(nid))
			add_child(b)
			node_buttons[nid] = b
		refresh()

	func refresh() -> void:
		if focus_tree == null:
			return
		for nid in node_buttons.keys():
			var b: Button = node_buttons[nid]
			var n := focus_tree.node(str(nid))
			var done := focus_tree.is_completed(str(nid))
			var act := focus_tree.is_active(str(nid))
			var chk := focus_tree.can_start(str(nid))
			var avail := bool(chk["ok"])
			var cost := int(n.get("cost", 0))
			var turns := int(n.get("turns", 1))
			var ic := str(n.get("icon", ""))
			if done:
				b.text = "%s %s\n✓ 已定" % [ic, str(n.get("name", ""))]
			elif act:
				var pr := focus_tree.progress(str(nid))
				b.text = "%s %s\n%d%% · 剩%d回合" % [ic, str(n.get("name", "")), int(pr * 100.0), int(focus_tree.active[str(nid)])]
			else:
				var chk2 := focus_tree.can_start(str(nid))
				var school := str(n.get("school", ""))
				if school != "" and str(chk2["msg"]).contains(school):
					b.text = "%s %s\n需%s · 政%d" % [ic, str(n.get("name", "")), school, cost]
				else:
					b.text = "%s %s\n政%d · %d回合" % [ic, str(n.get("name", "")), cost, turns]
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(2)
			sb.set_border_width_all(1 if not (done or avail) else 2)
			sb.content_margin_left = 6.0
			sb.content_margin_right = 6.0
			sb.content_margin_top = 4.0
			sb.content_margin_bottom = 4.0
			var font_col := Color("#adb9c4")
			if done:
				sb.bg_color = Color("#43341f")
				sb.border_color = Color("#f0c867")
				font_col = Color("#f0c867")
				b.disabled = false
			elif act:
				sb.bg_color = Color("#2b3542")
				sb.border_color = Color("#95c6e4")
				font_col = Color("#aecde4")
				b.disabled = true
			elif avail:
				sb.bg_color = Color("#33373e")
				sb.border_color = Color("#6d7683")
				font_col = Color("#e9eef4")
				b.disabled = false
			else:
				sb.bg_color = Color("#23262c")
				sb.border_color = Color("#3b4049")
				b.disabled = true
			b.add_theme_stylebox_override("normal", sb)
			b.add_theme_color_override("font_color", font_col)
			if avail:
				b.add_theme_color_override("font_hover_color", Color("#ffffff"))
		queue_redraw()

	func _draw() -> void:
		if focus_tree == null:
			return
		for id in focus_tree.nodes.keys():
			var n := focus_tree.node(str(id))
			var from: Vector2 = focus_tree.node_pos(n) + Vector2(8 + FocusTree.NODE_W, 8 + FocusTree.NODE_H * 0.5)
			for rq in (n.get("req", []) as Array):
				var pn := focus_tree.node(str(rq))
				if pn.is_empty():
					continue
				var to: Vector2 = focus_tree.node_pos(pn) + Vector2(8 + FocusTree.NODE_W, 8 + FocusTree.NODE_H * 0.5)
				var mid := Vector2((from.x + to.x) * 0.5, from.y)
				var col := Color("#3b4049")
				if focus_tree.is_completed(str(rq)) and focus_tree.is_completed(str(id)):
					col = Color("#f0c867")
				elif focus_tree.is_completed(str(rq)):
					col = Color("#6d7683")
				draw_line(from, Vector2(mid.x, from.y), col, 2.0)
				draw_line(Vector2(mid.x, from.y), Vector2(mid.x, to.y), col, 2.0)
				draw_line(Vector2(mid.x, to.y), to, col, 2.0)
