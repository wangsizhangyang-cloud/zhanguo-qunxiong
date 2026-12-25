extends Control
class_name MapView

## 战国省份地图：用导出的省份六边形 + 省界折线绘制，不依赖 SVG/底图。
signal province_clicked(id: String)
signal province_right_clicked(id: String)
signal province_hovered(id: String)

const PANEL_SIZE := Vector2(912.0, 560.0)

var _map: Dictionary = {}
var _provinces: Array = []
var _province_by_id: Dictionary = {}
var _index_by_id: Dictionary = {}   # id -> 在 _provinces 中的下标（O(1) 查找，热路径用）
var _nations: Dictionary = {}
var _bounds: Array[Rect2] = []
var _hex_cache: Array = []
var _selected_id := ""
var _hover_id := ""
var _neighbors: Array = []
var _scale := 1.0
var _offset := Vector2.ZERO
var _zoom := 1.0                 # 用户缩放倍率（滚轮），1 = 适应视口
var _pan := Vector2.ZERO         # 用户平移偏移（中键/右键拖动）
var _dragging := false
var _drag_last := Vector2.ZERO
var _drag_button := -1          # 0=左键 2=中键 3=右键
var _drag_moved := false        # 左键拖动是否超过阈值（区分点选与平移）
var _hover_t := 0.0             # 悬停计时：tooltip 延迟显示，扫图不闪烁
var _paper_noise: Texture2D     # 纸面底纹（钢四式纸图）
const HOVER_DELAY := 0.25
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	# 纸面底纹（钢四式纸图用，低透明度）
	var pn := FastNoiseLite.new()
	pn.frequency = 0.30
	var ptex := NoiseTexture2D.new()
	ptex.noise = pn
	ptex.width = 256
	ptex.height = 256
	ptex.seamless = true
	_paper_noise = ptex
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
	resized.connect(queue_redraw)
	mouse_exited.connect(clear_hover)


func setup(map_data: Dictionary) -> void:
	_map = map_data
	_provinces = map_data.get("provinces", [])
	_nations = map_data.get("nations", {})
	_province_by_id.clear()
	_index_by_id.clear()
	_bounds.clear()
	_hex_cache.clear()

	for i in range(_provinces.size()):
		var p: Dictionary = _provinces[i]
		var id := str(p.get("id", ""))
		_province_by_id[id] = p
		_index_by_id[id] = i

		var polys: Array = []
		var minv := Vector2(INF, INF)
		var maxv := Vector2(-INF, -INF)
		for hex in p.get("hexes", []):
			var poly := PackedVector2Array()
			for pt in hex:
				var v := Vector2(float(pt[0]), float(pt[1]))
				poly.append(v)
				minv = minv.min(v)
				maxv = maxv.max(v)
			if poly.size() >= 3:
				polys.append(poly)
		if not is_finite(minv.x):
			var c: Array = p.get("centroid", [PANEL_SIZE.x * 0.5, PANEL_SIZE.y * 0.5])
			minv = Vector2(c[0] - 2.0, c[1] - 2.0)
			maxv = Vector2(c[0] + 2.0, c[1] + 2.0)
		_hex_cache.append(polys)
		_bounds.append(Rect2(minv, maxv - minv))

	queue_redraw()


func set_selection(id: String, neighbors: Array = []) -> void:
	_selected_id = id
	_neighbors = neighbors.duplicate()
	queue_redraw()


func clear_hover() -> void:
	# 离开地图（移到侧栏/按钮等）时清掉悬停态，避免 tooltip 与高亮残留在原地
	_hover_id = ""
	_hover_btn = ""
	_hover_t = 0.0
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


## 根据当前控件尺寸刷新「适应视口」基准缩放与居中偏移
func _update_layout() -> bool:
	var s := minf(size.x / PANEL_SIZE.x, size.y / PANEL_SIZE.y)
	if s <= 0.0:
		return false
	_scale = s
	_offset = (size - PANEL_SIZE * s) * 0.5
	return true


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0b1216"))
	if _provinces.is_empty():
		return

	if not _update_layout():
		return
	var s := _scale

	# 海与陆底：钢四式纸面地图
	draw_rect(Rect2(_offset, PANEL_SIZE * s), Color("#c8b892"))
	# 纸面水纹（画在陆地纸层之下，只见于海域）
	var wave_col := Color(0.48, 0.55, 0.62, 0.30)
	var wy := 14.0
	while wy < PANEL_SIZE.y:
		var wpts := PackedVector2Array()
		var wx := 0.0
		while wx <= PANEL_SIZE.x + 18.0:
			wpts.append(_to_screen(Vector2(wx, wy + sin(wx * 0.11 + wy * 1.7) * 2.2)))
			wx += 18.0
		draw_polyline(wpts, wave_col, maxf(1.0, 1.1 * s), true)
		wy += 26.0 * s
	# 海岸投影（offset 墨影）+ 陆地纸层 + 墨线海岸
	var coast: Array = _map.get("coast", [])
	if coast.size() >= 3:
		var coast_pts := PackedVector2Array()
		var shadow_pts := PackedVector2Array()
		for p in coast:
			var sp := _to_screen(Vector2(float(p[0]), float(p[1])))
			coast_pts.append(sp)
			shadow_pts.append(sp + Vector2(3.0 * s, 3.0 * s))
		draw_polyline(shadow_pts, Color(0.17, 0.15, 0.13, 0.22), maxf(3.0, 4.0 * s), true)
		draw_colored_polygon(coast_pts, Color("#e4d6b2"))
		draw_polyline(coast_pts, Color("#2b2622"), maxf(2.0, 2.6 * s), true)

	# 河流（墨青细线，像纸上水系）
	for r in _map.get("rivers", []):
		var pts := PackedVector2Array()
		for p in r.get("pts", []):
			pts.append(_to_screen(Vector2(float(p[0]), float(p[1]))))
		if pts.size() < 2:
			continue
		var w := maxf(1.0, float(r.get("width", 2.0)) * s * 0.85)
		draw_polyline(pts, Color(0.24, 0.35, 0.40, 0.85), w, true)

	# 省份色块（国土色向纸面淡化，如纸上水墨）
	var paper := Color("#e4d6b2")
	for i in range(_provinces.size()):
		var p: Dictionary = _provinces[i]
		var col := _owner_color(str(p.get("owner", "")))
		col = col.lerp(paper, 0.42)
		col.a = 0.82
		if str(p.get("id", "")) == _selected_id:
			col = col.lightened(0.18)
			col.a = 0.96
		elif str(p.get("id", "")) == _hover_id:
			col = col.lightened(0.08)
			col.a = 0.90
		for poly in _hex_cache[i]:
			var pts := PackedVector2Array()
			for v in poly:
				pts.append(_to_screen(v))
			draw_colored_polygon(pts, col)

	# 省界 / 国界 / 海岸线（pieces 是原版的自绘曲线，统一墨线）
	for pc in _map.get("pieces", []):
		var a := str(pc.get("a", ""))
		var b := str(pc.get("b", ""))
		var pa = _province_by_id.get(a)
		var pb = _province_by_id.get(b)
		if pa == null and pb == null:
			continue
		var pts := PackedVector2Array()
		for p in pc.get("pts", []):
			pts.append(_to_screen(Vector2(float(p[0]), float(p[1]))))
		if pts.size() < 2:
			continue
		if bool(pc.get("coast", false)):
			draw_polyline(pts, Color("#2b2622"), maxf(2.2, 3.0 * s), true)
		else:
			var oa := str(pa.get("owner", "")) if pa != null else ""
			var ob := str(pb.get("owner", "")) if pb != null else ""
			if oa != ob:
				draw_polyline(pts, Color("#2b2622"), maxf(1.8, 2.4 * s), true)
			else:
				draw_polyline(pts, Color(0.17, 0.15, 0.13, 0.45), maxf(1.0, 1.1 * s), true)

	# 纸张底纹（盖在色块与界线上，徽章文字之下保持清楚）
	if _paper_noise != null:
		draw_texture_rect(_paper_noise, Rect2(_offset, PANEL_SIZE * s), true,
			Color(1.0, 1.0, 1.0, 0.10))

	# 选中省的邻接高亮（文明式：我方选中时，友城绿框可调兵，敌城红框可进攻）
	var ov: Dictionary = overlay_provider.call() if overlay_provider.is_valid() else {}
	var player_id := str(ov.get("player", ""))
	var sel_p: Dictionary = _province_by_id.get(_selected_id, {})
	var sel_is_player := player_id != "" and str(sel_p.get("owner", "")) == player_id
	if _selected_id != "":
		for nid in _neighbors:
			var idx := _province_index(str(nid))
			if idx < 0:
				continue
			var np: Dictionary = _provinces[idx]
			var ncol := Color(0.91, 0.77, 0.42, 0.60)
			var nw := maxf(1.0, 1.3 * s)
			if sel_is_player:
				if str(np.get("owner", "")) == player_id:
					ncol = Color(0.51, 0.78, 0.52, 0.82)
					nw = maxf(1.4, 1.8 * s)
				else:
					ncol = Color(0.92, 0.42, 0.38, 0.85)
					nw = maxf(1.5, 2.0 * s)
			for poly in _hex_cache[idx]:
				var pts := PackedVector2Array()
				for v in poly:
					pts.append(_to_screen(v))
				draw_polyline(pts, ncol, nw, true)

	# 城邑层：小圆点（常态）+ 选中/悬停省展开城名与类型
	for i in range(_provinces.size()):
		var p: Dictionary = _provinces[i]
		var pid := str(p.get("id", ""))
		var focus := pid == _selected_id or pid == _hover_id
		for c in p.get("cities", []):
			var pos := _to_screen(Vector2(float(c["pos"][0]), float(c["pos"][1])))
			var is_cap_city := str(c.get("type", "")) == "都城"
			var col := Color("#b8860b") if is_cap_city else Color("#2b2622")
			if not focus:
				col.a = 0.65
			var r := maxf(2.0, 2.6 * s) if is_cap_city else maxf(1.4, 1.9 * s)
			if focus:
				r *= 1.5
				draw_circle(pos, r + maxf(1.6, 2.0 * s), Color(0.91, 0.77, 0.42, 0.5))
			draw_circle(pos, r, col)
			draw_circle(pos, r * 0.45, Color("#e4d6b2"))
			if focus:
				pass  # 城名集中画在信息牌（见下方），不在点上直接标注
	# 城邑信息牌：选中/悬停省的城邑集中列表（避免窄省标签互压）
	if _selected_id != "" or _hover_id != "":
		var focus_id := _selected_id if _selected_id != "" else _hover_id
		var fidx := _province_index(focus_id)
		if fidx >= 0:
			var fp: Dictionary = _provinces[fidx]
			var fcs: Array = fp.get("cities", [])
			if not fcs.is_empty():
				var b: Rect2 = _bounds[fidx]
				var fs := int(maxf(11.0, 13.5 * s))
				var lw := 116.0 * s
				var chip := Vector2(
					clampf(b.position.x, 6.0 * s, PANEL_SIZE.x - lw - 10.0 * s),
					clampf(b.position.y - float(fcs.size()) * (fs + 4) - 10.0 * s, 6.0 * s, PANEL_SIZE.y - 30.0 * s))
				draw_rect(Rect2(chip - Vector2(4.0 * s, 4.0 * s),
					Vector2(lw + 8.0 * s, float(fcs.size()) * (fs + 4) + 8.0 * s)),
					Color(0.95, 0.92, 0.82, 0.94))
				draw_rect(Rect2(chip - Vector2(4.0 * s, 4.0 * s),
					Vector2(lw + 8.0 * s, float(fcs.size()) * (fs + 4) + 8.0 * s)),
					Color("#2b2622"), false, 1.0)
				var k := 0
				for c in fcs:
					var is_cap_city := str(c.get("type", "")) == "都城"
					var ccol := Color("#8a5a1e") if is_cap_city else Color("#3a3020")
					var ly := chip.y + float(k) * (fs + 4) + fs
					draw_circle(Vector2(chip.x + 5.0 * s, ly - fs * 0.32), maxf(2.0, 2.4 * s), ccol)
					var label := "%s·%s" % [str(c.get("type", "")).left(1), str(c.get("name", ""))]
					draw_string(_font, chip + Vector2(12.0 * s, float(k) * (fs + 4) + fs),
						label, HORIZONTAL_ALIGNMENT_LEFT, lw - 14.0 * s, fs, ccol)
					k += 1

	# 都城 / 选中省 / 悬停省的名字
	for i in range(_provinces.size()):
		var p: Dictionary = _provinces[i]
		var pid := str(p.get("id", ""))
		var is_cap := bool(p.get("cap", false))
		if not is_cap and pid != _selected_id and pid != _hover_id:
			continue
		var c: Array = p.get("centroid", [0.0, 0.0])
		var pos := _to_screen(Vector2(float(c[0]), float(c[1])))
		if is_cap:
			var r := maxf(2.6, 3.4 * s)
			var diamond := PackedVector2Array([
				pos + Vector2(0, -r), pos + Vector2(r, 0),
				pos + Vector2(0, r), pos + Vector2(-r, 0)
			])
			draw_colored_polygon(diamond, Color("#b8860b"))
		var fs := int(maxf(12.0, 15.0 * s))
		var color := Color("#8a2626") if pid == _selected_id else Color(0.17, 0.15, 0.13, 0.94)
		draw_string(_font, pos + Vector2(-70.0 * s, 0),
			str(p.get("name", "")), HORIZONTAL_ALIGNMENT_CENTER,
			140.0 * s, fs, color)

	# 文明式地图直显：驻军铭牌 / 独立军团徽章 / 围城进度条 / 右键行动指向箭头
	if not ov.is_empty():
		var armies_ov: Dictionary = ov.get("armies", {})
		var corps_ov: Array = ov.get("corps", [])
		var sieges_ov: Dictionary = ov.get("sieges", {})
		# 1) 省份驻军铭牌（选中/悬停/邻接省 + 都城/名将驻地/非初始兵力省；选中省最后画以置顶）
		var badge_order: Array = []
		for i in range(_provinces.size()):
			var pid_i := str(_provinces[i].get("id", ""))
			if pid_i != _selected_id and pid_i != _hover_id:
				badge_order.append(i)
		for i in range(_provinces.size()):
			var pid_i := str(_provinces[i].get("id", ""))
			if pid_i == _selected_id or pid_i == _hover_id:
				badge_order.append(i)
		for i in badge_order:
			var p: Dictionary = _provinces[i]
			var pid := str(p.get("id", ""))
			var owner := str(p.get("owner", ""))
			var is_own := player_id != "" and owner == player_id
			var is_focus := pid == _selected_id or pid == _hover_id or _neighbors.has(pid)
			if not is_own and not is_focus:
				continue
			var a: Dictionary = armies_ov.get(pid, {})
			var troops := int(a.get("troops", 0))
			if troops <= 0:
				continue
			var gen := str(a.get("general", ""))
			var is_notable := bool(p.get("cap", false)) or gen != "" or troops != 450
			if not is_focus and not is_notable and _zoom < 1.35:
				continue
			var c: Array = p.get("centroid", [0.0, 0.0])
			var pos := _to_screen(Vector2(float(c[0]), float(c[1]))) + Vector2(0.0, 7.0 * s)
			var badge_txt := "%d" % troops
			if gen != "":
				badge_txt = ("★%s %d" % [gen, troops]) if _zoom >= 1.35 else ("★%d" % troops)
			var bfs := int(clampf(11.0 * s * sqrt(_zoom), 10.0, 14.0))
			var tw_exact := _font.get_string_size(badge_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs).x
			var bw := maxf(32.0, tw_exact + 10.0)
			var bh := float(bfs) + 5.0
			var br := Rect2(pos - Vector2(bw * 0.5, 0.0), Vector2(bw, bh))
			var bg_col := Color(0.06, 0.13, 0.09, 0.90) if is_own else Color(0.18, 0.07, 0.07, 0.90)
			var bd_col := Color("#8cbb6c") if is_own else Color("#e57373")
			if pid == _selected_id:
				bd_col = Color("#f0c867")
			draw_rect(br, bg_col)
			draw_rect(br, bd_col, false, 1.2 if pid != _selected_id else 2.0)
			draw_string(_font, br.position + Vector2(0.0, bh - 4.0), badge_txt,
				HORIZONTAL_ALIGNMENT_CENTER, bw, bfs, Color("#f2f6fa"))
		# 2) 独立军团圆章
		for c_item in corps_ov:
			var loc := str(c_item.get("location", ""))
			var cidx := _province_index(loc)
			if cidx < 0:
				continue
			var cp: Dictionary = _provinces[cidx]
			var cc: Array = cp.get("centroid", [0.0, 0.0])
			var cpos := _to_screen(Vector2(float(cc[0]), float(cc[1]))) + Vector2(0.0, -16.0 * s)
			var c_own := str(c_item.get("owner", "")) == player_id
			var c_txt := "团%d" % int(c_item.get("troops", 0))
			var cfs := int(clampf(11.0 * s * sqrt(_zoom), 10.0, 14.0))
			var ctw := _font.get_string_size(c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, cfs).x
			var cw := maxf(40.0, ctw + 12.0)
			var ch := float(cfs) + 6.0
			var cr := Rect2(cpos - Vector2(cw * 0.5, ch), Vector2(cw, ch))
			draw_rect(cr, Color(0.08, 0.18, 0.20, 0.92) if c_own else Color(0.22, 0.12, 0.08, 0.92))
			draw_rect(cr, Color("#80cbc4") if int(c_item.get("moves_left", 0)) > 0 else Color("#f0c867"), false, 1.5)
			draw_string(_font, cr.position + Vector2(0.0, ch - 4.0), c_txt,
				HORIZONTAL_ALIGNMENT_CENTER, cw, cfs, Color("#fff3cf"))
		# 3) 围城进度条
		for spid in sieges_ov.keys():
			var sidx := _province_index(str(spid))
			if sidx < 0:
				continue
			var sp: Dictionary = _provinces[sidx]
			var sc: Array = sp.get("centroid", [0.0, 0.0])
			var spos := _to_screen(Vector2(float(sc[0]), float(sc[1]))) + Vector2(0.0, 26.0 * s)
			var sdata: Dictionary = sieges_ov[spid]
			var prog := clampf(float(sdata.get("progress", 0.0)) / maxf(1.0, float(sdata.get("wall", 100.0))), 0.0, 1.0)
			var sw := 54.0 * s
			var sh := 8.0 * s
			var sr := Rect2(spos - Vector2(sw * 0.5, 0.0), Vector2(sw, sh))
			draw_rect(sr, Color(0.08, 0.08, 0.10, 0.9))
			draw_rect(Rect2(sr.position, Vector2(sw * prog, sh)), Color("#f0c867"))
			draw_rect(sr, Color("#ef9a9a"), false, 1.0)
		# 4) 文明式右键行动指向线（当选中我方省/军团且悬停在相邻省时）
		if sel_is_player and _hover_id != "" and _neighbors.has(_hover_id):
			var s_idx := _province_index(_selected_id)
			var h_idx := _province_index(_hover_id)
			if s_idx >= 0 and h_idx >= 0:
				var sc_arr: Array = _provinces[s_idx].get("centroid", [0.0, 0.0])
				var hc_arr: Array = _provinces[h_idx].get("centroid", [0.0, 0.0])
				var p_from := _to_screen(Vector2(float(sc_arr[0]), float(sc_arr[1])))
				var p_to := _to_screen(Vector2(float(hc_arr[0]), float(hc_arr[1])))
				var is_friendly := str(_provinces[h_idx].get("owner", "")) == player_id
				var acol := Color(0.55, 0.86, 0.56, 0.92) if is_friendly else Color(0.95, 0.44, 0.40, 0.92)
				draw_line(p_from, p_to, acol, maxf(2.4, 3.0 * s), true)
				var dir := (p_to - p_from).normalized()
				var perp := Vector2(-dir.y, dir.x)
				var tip := p_to - dir * 6.0
				var arrow := PackedVector2Array([
					tip,
					tip - dir * 12.0 + perp * 6.0,
					tip - dir * 12.0 - perp * 6.0
				])
				draw_colored_polygon(arrow, acol)
				var mid_pt := (p_from + p_to) * 0.5
				var act_txt := "右键调兵" if is_friendly else "右键进攻"
				var ar := Rect2(mid_pt - Vector2(34.0, 11.0), Vector2(68.0, 20.0))
				draw_rect(ar, Color(0.05, 0.07, 0.09, 0.90))
				draw_rect(ar, acol, false, 1.2)
				draw_string(_font, ar.position + Vector2(0.0, 15.0), act_txt,
					HORIZONTAL_ALIGNMENT_CENTER, 68.0, 12, acol.lightened(0.25))

	# 左上角信息（避开左侧图标列，固定 64px 起）
	var info := "左键选城 · 右键邻省移动/进攻 · 滚轮缩放 · 拖动平移 · 空格下一回合 · Esc取消/E军/D交"
	var info_pos := Vector2(64.0, _offset.y + 8.0 * s)
	draw_rect(Rect2(info_pos, Vector2(396.0, 22.0)), Color(0.0, 0.0, 0.0, 0.42))
	draw_string(_font, info_pos + Vector2(6.0, 15.0), info,
		HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(maxf(11.0, 12.5 * s)),
		Color(0.78, 0.84, 0.86, 0.95))

	# 悬停 tooltip（HOI4 式跟随光标；悬停满 0.25s 才显示，避免扫图闪烁）
	if _hover_id != "" and _hover_screen != Vector2.ZERO and _hover_t >= HOVER_DELAY and hover_info_provider.is_valid():
		var lines: Array = hover_info_provider.call(_hover_id)
		if not lines.is_empty():
			var tw := 200.0
			var th := float(lines.size()) * 20.0 + 12.0
			var tp := _hover_screen + Vector2(16.0, -th - 10.0)
			tp.x = clampf(tp.x, 4.0, size.x - tw - 4.0)
			tp.y = clampf(tp.y, 4.0, size.y - th - 4.0)
			draw_rect(Rect2(tp, Vector2(tw, th)), Color(0.05, 0.07, 0.09, 0.88))
			draw_rect(Rect2(tp, Vector2(tw, th)), Color("#f0c867"), false, 1.0)
			var k := 0
			for ln in lines:
				var lcol := Color("#e8d9a8") if k == 0 else Color("#d5dee6")
				draw_string(_font, tp + Vector2(8, 20.0 * float(k) + 16.0), str(ln),
					HORIZONTAL_ALIGNMENT_LEFT, tw - 14.0, 12, lcol)
				k += 1

	# 右上角缩放按钮（＋ / − / 复 复位）
	var btn_size := 30.0 * _ui_scale()
	var bx := size.x - (btn_size + 10.0)
	var by := 10.0
	_zoom_btns = [
		{"rect": Rect2(Vector2(bx, by), Vector2(btn_size, btn_size)), "label": "+", "act": "in"},
		{"rect": Rect2(Vector2(bx, by + btn_size + 6.0), Vector2(btn_size, btn_size)), "label": "-", "act": "out"},
		{"rect": Rect2(Vector2(bx, by + (btn_size + 6.0) * 2.0), Vector2(btn_size, btn_size)), "label": "复", "act": "fit"},
	]
	for zb in _zoom_btns:
		var r: Rect2 = zb["rect"]
		draw_rect(r, Color(0.92, 0.87, 0.74, 0.94))
		draw_rect(r, Color("#2b2622"), false, 1.0)
		draw_string(_font, r.position + Vector2(0, btn_size * 0.72), str(zb["label"]),
			HORIZONTAL_ALIGNMENT_CENTER, btn_size, int(btn_size * 0.6), Color("#6a4a1e"))


## UI 元素不随地图 _zoom 缩放（固定像素）
func _ui_scale() -> float:
	return 1.0


var _zoom_btns: Array = []


func _to_screen(p: Vector2) -> Vector2:
	return _offset + _pan + p * _scale * _zoom


func _province_index(id: String) -> int:
	return int(_index_by_id.get(id, -1))


func _owner_color(owner: String) -> Color:
	var n = _nations.get(owner)
	if n != null:
		return Color(str(n.get("color", "#9a8f78")))
	return Color("#9a8f78")


func _province_at(pos: Vector2) -> String:
	if _scale <= 0.0:
		return ""
	var local := (pos - _offset - _pan) / (_scale * _zoom)
	if local.x < 0.0 or local.y < 0.0 or local.x > PANEL_SIZE.x or local.y > PANEL_SIZE.y:
		return ""
	for i in range(_provinces.size() - 1, -1, -1):
		if not _bounds[i].has_point(local):
			continue
		for poly in _hex_cache[i]:
			if Geometry2D.is_point_in_polygon(local, poly):
				return str(_provinces[i].get("id", ""))
	return ""


var _dbg_frames := 0


func _process(d: float) -> void:
	# 悬停延迟：到点后重绘一次以亮出 tooltip
	if _hover_id != "" and _hover_t < HOVER_DELAY:
		_hover_t += d
		if _hover_t >= HOVER_DELAY:
			queue_redraw()


func _input(event: InputEvent) -> void:
	pass


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _dragging:
			var delta: Vector2 = event.position - _drag_last
			_pan += delta
			_drag_last = event.position
			if delta.length() > 4.0:
				_drag_moved = true
			_clamp_pan()
			queue_redraw()
			return
		# 缩放按钮悬停
		for zb in _zoom_btns:
			if (zb["rect"] as Rect2).has_point(event.position):
				_hover_btn = str(zb["act"])
				queue_redraw()
				return
		if _hover_btn != "":
			_hover_btn = ""
			queue_redraw()
		var id := _province_at(event.position)
		_hover_screen = event.position
		if id != _hover_id:
			_hover_id = id
			_hover_t = 0.0
			province_hovered.emit(id)
			queue_redraw()
		else:
			queue_redraw()
	elif event is InputEventMouseButton:
		# 缩放按钮
		if event.pressed:
			for zb in _zoom_btns:
				if (zb["rect"] as Rect2).has_point(event.position):
					match str(zb["act"]):
						"in":
							_zoom_at((zb["rect"] as Rect2).get_center(), 1.35)
						"out":
							_zoom_at((zb["rect"] as Rect2).get_center(), 1.0 / 1.35)
						"fit":
							_zoom = 1.0
							_pan = Vector2.ZERO
							queue_redraw()
					accept_event()
					return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at(event.position, 1.2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at(event.position, 1.0 / 1.2)
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = event.pressed
			_drag_last = event.position
			_drag_button = event.button_index
			if event.pressed:
				accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				_dragging = true
				_drag_button = MOUSE_BUTTON_RIGHT
				_drag_last = event.position
				_drag_moved = false
				accept_event()
			else:
				_dragging = false
				if not _drag_moved:
					var id_r := _province_at(event.position)
					if id_r != "":
						province_right_clicked.emit(id_r)
						queue_redraw()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_dragging = true
				_drag_button = MOUSE_BUTTON_LEFT
				_drag_last = event.position
				_drag_moved = false
			else:
				_dragging = false
				if not _drag_moved:
					var id := _province_at(event.position)
					if id != "":
						_selected_id = id
						province_clicked.emit(id)
						queue_redraw()


var _hover_btn := ""
var _hover_screen := Vector2.ZERO
## 悬停信息提供者：main 注入，返回 [行1, 行2, ...]（名称/归属/地形/驻军等）
var hover_info_provider: Callable = Callable()
## 地图态势图层提供者：main 注入，返回 {player, armies, corps, sieges}
var overlay_provider: Callable = Callable()


func _zoom_at(screen_pos: Vector2, factor: float) -> void:
	var old := _zoom
	_zoom = clampf(_zoom * factor, 0.75, 8.0)
	if is_equal_approx(_zoom, old):
		return
	# 保持光标下的地图点不动：m = off + pan + p * k -> pan' = m - off - p * k'
	var p := (screen_pos - _offset - _pan) / (_scale * old)
	_pan = screen_pos - _offset - p * _scale * _zoom
	_clamp_pan()
	queue_redraw()


func _clamp_pan() -> void:
	if _scale <= 0.0:
		return
	var map_w := PANEL_SIZE.x * _scale * _zoom
	var map_h := PANEL_SIZE.y * _scale * _zoom
	var margin := 60.0
	# 地图小于视口时居中，不产生平移
	if map_w <= size.x - 2.0 * margin:
		_pan.x = (size.x - map_w) * 0.5 - _offset.x
	else:
		_pan.x = clampf(_pan.x, margin - _offset.x - map_w, size.x - margin - _offset.x)
	if map_h <= size.y - 2.0 * margin:
		_pan.y = (size.y - map_h) * 0.5 - _offset.y
	else:
		_pan.y = clampf(_pan.y, margin - _offset.y - map_h, size.y - margin - _offset.y)


## 视角聚焦到某省份（开局选择国家后调用）
func center_on(id: String, zoom := 2.0) -> void:
	var i := _province_index(id)
	if i < 0:
		return
	# 首帧绘制前 _offset/_scale 可能尚未计算，先按当前尺寸刷新基准
	if not _update_layout():
		return
	_zoom = clampf(zoom, 0.75, 8.0)
	var c: Vector2 = _bounds[i].get_center()
	_pan = size * 0.5 - _offset - c * _scale * _zoom
	_clamp_pan()
	queue_redraw()
