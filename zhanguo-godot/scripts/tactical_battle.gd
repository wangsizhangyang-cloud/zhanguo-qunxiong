extends Control
class_name TacticalBattle

## 逐格战术层：移动、朝向、地形、兵种克制、侧翼/背击。
## 玩家控制攻方（蓝），AI 控制守方（红）。

signal battle_finished(result)

const GRID_W := 9
const GRID_H := 7
const CELL := 76.0
const TERRAIN_DEF := {"plain": 1.0, "forest": 1.20, "hill": 1.30, "water": 0.80}
const FORMATION_SLOTS := {
	"line": [Vector2i(1, 1), Vector2i(1, 3), Vector2i(1, 5)],
	"wedge": [Vector2i(2, 3), Vector2i(1, 2), Vector2i(1, 4)],
	"square": [Vector2i(1, 2), Vector2i(1, 3), Vector2i(1, 4)],
	"arrow": [Vector2i(2, 3), Vector2i(2, 2), Vector2i(1, 3)]
}
const VISION := 3
const SUPPLY_ROWS := [1, 3, 5]

var _units: Array = []
var _terrain: Array = []
var _selected := -1
var _side_turn := "A"
var _finished := false
var _font: Font
var _log: Array = []
var _formation := "line"
var _atk_total := 0
var _def_total := 0
var _offset := Vector2.ZERO
var _cell := CELL
var _reform_used := false
var _fog := true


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
		_font.font_weight = 700  # 全局加粗（此前误写在 setup 的 if 分支内）


func setup(atk: Dictionary, def: Dictionary, terrain: String, formation: String) -> void:
	_terrain.clear()
	for y in range(GRID_H):
		for x in range(GRID_W):
			var t := "plain"
			var r := randf()
			if terrain == "山地":
				t = "hill" if r < 0.42 else ("forest" if r < 0.62 else ("wall" if r < 0.72 else "plain"))
			elif terrain == "水乡":
				t = "water" if r < 0.25 else ("river" if r < 0.38 else ("forest" if r < 0.55 else "plain"))
			else:
				t = "forest" if r < 0.16 else ("hill" if r < 0.24 else ("wall" if r < 0.30 else ("river" if r < 0.35 else "plain")))
			_terrain.append(t)
	_units.clear()
	_formation = formation
	_reform_used = false
	_fog = true
	var atk_stats: Dictionary = atk.get("stats", {})
	var def_stats: Dictionary = def.get("stats", {})
	var atk_troops := int(atk.get("troops", 600))
	var def_troops := int(def.get("troops", 600))
	_atk_total = atk_troops
	_def_total = def_troops
	var atk_roster: Array = atk.get("roster", [])
	var def_roster: Array = def.get("roster", [])
	if atk_roster.is_empty():
		atk_roster = [
			{"unit": str(atk.get("unit", "")), "stats": atk_stats, "troops": int(round(atk_troops * 0.55)), "role": "前军"},
			{"unit": str(atk.get("unit", "")), "stats": atk_stats, "troops": int(round(atk_troops * 0.30)), "role": "左军"},
			{"unit": "韩国强弩兵(弩兵)", "stats": {}, "troops": int(round(atk_troops * 0.15)), "role": "右军"}
		]
	if def_roster.is_empty():
		def_roster = [
			{"unit": str(def.get("unit", "")), "stats": def_stats, "troops": int(round(def_troops * 0.55)), "role": "前军"},
			{"unit": str(def.get("unit", "")), "stats": def_stats, "troops": int(round(def_troops * 0.30)), "role": "左军"},
			{"unit": "韩国强弩兵(弩兵)", "stats": {}, "troops": int(round(def_troops * 0.15)), "role": "右军"}
		]
	_spawn_side("A", str(atk.get("name", "攻")), atk_roster, formation)
	_spawn_side("D", str(def.get("name", "守")), def_roster, formation)
	_selected = -1
	_select_next_available_unit()
	_side_turn = "A"
	_finished = false
	_log = ["战斗开始：%s vs %s（左键选部队，右键/左键点绿格移动、红框攻击）" % [str(atk.get("unit", "")), str(def.get("unit", ""))]]
	queue_redraw()


func _default_stats(unit_name: String) -> Dictionary:
	if unit_name.contains("弩") or unit_name.contains("弓"):
		return {"attack": 7, "defense": 3, "mobility": 3, "ranged": 7, "category": "远程"}
	if unit_name.contains("骑"):
		return {"attack": 8, "defense": 4, "mobility": 9, "ranged": 3, "category": "骑战"}
	if unit_name.contains("车"):
		return {"attack": 8, "defense": 9, "mobility": 4, "ranged": 2, "category": "车战"}
	if unit_name.contains("水") or unit_name.contains("舟"):
		return {"attack": 6, "defense": 5, "mobility": 6, "ranged": 4, "category": "水战"}
	return {"attack": 6, "defense": 6, "mobility": 5, "ranged": 2, "category": "步战"}


func _spawn_side(side: String, name: String, roster: Array, formation: String) -> void:
	var slots: Array = FORMATION_SLOTS.get(formation, FORMATION_SLOTS["line"])
	for i in range(roster.size()):
		if i >= slots.size():
			break
		var entry: Dictionary = roster[i]
		var unit_name := str(entry.get("unit", ""))
		var stats: Dictionary = entry.get("stats", {})
		if stats.is_empty():
			stats = _default_stats(unit_name)
		var p: Vector2i = slots[i]
		if side == "D":
			p = Vector2i(GRID_W - 1 - p.x, p.y)
		var hp := maxi(100, int(entry.get("troops", 200)))
		var u := _make_unit(side, name, unit_name, stats, p.x, p.y, hp, 0 if side == "A" else 2)
		u["role"] = str(entry.get("role", ""))
		u["supply"] = 100
		_units.append(u)


func _make_unit(side: String, name: String, unit_name: String, stats: Dictionary, x: int, y: int, hp: int, facing: int) -> Dictionary:
	var cat := str(stats.get("category", ""))
	var mobility := int(stats.get("mobility", 4))
	var ranged := int(stats.get("ranged", 2))
	return {
		"side": side, "name": name, "unit": unit_name, "category": cat,
		"x": x, "y": y, "hp": hp, "max_hp": hp, "facing": facing,
		"atk": float(stats.get("attack", 6)), "def": float(stats.get("defense", 5)),
		"move": 2 if mobility >= 7 else 1, "range": 2 if ranged >= 5 else 1,
		"moved": false, "acted": false
	}


func _index(x: int, y: int) -> int:
	return y * GRID_W + x


func _terrain_at(x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= GRID_W or y >= GRID_H:
		return "plain"
	if _terrain.is_empty() or _index(x, y) >= _terrain.size():
		return "plain"
	return str(_terrain[_index(x, y)])


func _unit_at(x: int, y: int) -> Dictionary:
	for u in _units:
		if int(u["x"]) == x and int(u["y"]) == y and int(u["hp"]) > 0:
			return u
	return {}


func _alive(side: String) -> Array:
	var out: Array = []
	for u in _units:
		if str(u["side"]) == side and int(u["hp"]) > 0:
			out.append(u)
	return out


func _passable(x: int, y: int, u: Dictionary) -> bool:
	var t := _terrain_at(x, y)
	if t == "wall":
		return false
	if t == "water":
		return str(u.get("category", "")) == "水战"
	if t == "river":
		return str(u.get("category", "")) == "水战"
	return true


func _reachable(u: Dictionary) -> Array:
	var start := Vector2i(int(u["x"]), int(u["y"]))
	var frontier: Array = [start]
	var dist := {start: 0}
	var out: Array = []
	while not frontier.is_empty():
		var cur: Vector2i = frontier.pop_front()
		var d := int(dist[cur])
		if d >= int(u["move"]):
			continue
		for step in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var nxt: Vector2i = cur + step
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= GRID_W or nxt.y >= GRID_H:
				continue
			if dist.has(nxt):
				continue
			if not _passable(nxt.x, nxt.y, u):
				continue
			if not _unit_at(nxt.x, nxt.y).is_empty():
				continue
			dist[nxt] = d + 1
			out.append(nxt)
			frontier.append(nxt)
	return out


func _facing_bonus(att: Dictionary, def: Dictionary) -> float:
	var dx := int(def["x"]) - int(att["x"])
	var dy := int(def["y"]) - int(att["y"])
	var dir := 0
	if abs(dx) >= abs(dy):
		dir = 0 if dx > 0 else 2
	else:
		dir = 1 if dy > 0 else 3
	var df := int(def["facing"])
	if dir == df:
		return 1.0
	if (dir + 2) % 4 == df:
		return 1.25
	return 1.15


func _counter(att: Dictionary, def: Dictionary) -> float:
	var ac := str(att["category"])
	var dc := str(def["category"])
	if ac == "水战":
		return 1.30 if _terrain_at(int(att["x"]), int(att["y"])) == "water" else 0.55
	if ac == "骑战" and (dc == "远程" or dc == "辎重·杂役"):
		return 1.20
	if ac == "远程" and dc.begins_with("步战"):
		return 1.15
	if ac == "车战" and dc == "步战":
		return 1.15 if _terrain_at(int(att["x"]), int(att["y"])) == "plain" else 0.85
	if ac == "步战·精锐" and dc == "车战":
		return 1.10
	return 1.0


## 多线补给：本方边缘三处补给节点（上/中/下），任一连通即供上
func _supply_nodes(side: String) -> Array:
	var sx := 0 if side == "A" else GRID_W - 1
	var out: Array = []
	for y in SUPPLY_ROWS:
		out.append(Vector2i(sx, y))
	return out


func _supply_ok(u: Dictionary) -> bool:
	var side := str(u["side"])
	var goals := _supply_nodes(side)
	var start := Vector2i(int(u["x"]), int(u["y"]))
	var q: Array = [start]
	var seen := {start: true}
	while not q.is_empty():
		var cur: Vector2i = q.pop_front()
		if goals.has(cur):
			return true
		for step in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var nxt: Vector2i = cur + step
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= GRID_W or nxt.y >= GRID_H:
				continue
			if seen.has(nxt):
				continue
			if not _passable(nxt.x, nxt.y, u):
				continue
			var occ := _unit_at(nxt.x, nxt.y)
			if not occ.is_empty() and str(occ["side"]) != side and nxt != start:
				continue
			seen[nxt] = true
			q.append(nxt)
	return false


## 全军变阵：把本方（攻方）存活部队重排到新阵型位；每场限一次，耗尽本轮行动
func reform_formation(fmt: String) -> Dictionary:
	if _finished:
		return {"ok": false, "msg": "战斗已结束"}
	if _reform_used:
		return {"ok": false, "msg": "本场已变阵一次"}
	if not FORMATION_SLOTS.has(fmt):
		return {"ok": false, "msg": "未知阵型"}
	var alive := _alive("A")
	if alive.is_empty():
		return {"ok": false, "msg": "无可用部队"}
	var slots: Array = []
	for s in FORMATION_SLOTS[fmt]:
		slots.append(Vector2i(int(s.x), int(s.y)))
	_reform_used = true
	var old := _formation
	_formation = fmt
	# 按就近原则逐队入位
	for u in alive:
		var cur := Vector2i(int(u["x"]), int(u["y"]))
		var best_i := 0
		var best_d := 9999
		for i in range(slots.size()):
			var s: Vector2i = slots[i]
			var d := absi(s.x - cur.x) + absi(s.y - cur.y)
			if d < best_d:
				best_d = d
				best_i = i
		var target: Vector2i = slots[best_i]
		slots.remove_at(best_i)
		if not _unit_at(target.x, target.y).is_empty():
			continue  # 位被占，原地不动
		u["x"] = target.x
		u["y"] = target.y
	for u in _alive("A"):
		u["moved"] = true
		u["acted"] = true
	_log.append("全军变阵：%s → %s（本轮不得行动）" % [_formation_name(old), _formation_name(fmt)])
	queue_redraw()
	return {"ok": true, "msg": "变阵为「%s」" % _formation_name(fmt)}


func _formation_name(id: String) -> String:
	match id:
		"line": return "鱼丽"
		"wedge": return "雁行"
		"square": return "方圆"
		"arrow": return "锋矢"
	return id


## 迷雾：守方单位只有进入攻方任一存活单位视野（曼哈顿距离）才可见
func _visible_to_a(u: Dictionary) -> bool:
	if not _fog or str(u["side"]) != "D":
		return true
	for a in _alive("A"):
		var d := absi(int(a["x"]) - int(u["x"])) + absi(int(a["y"]) - int(u["y"]))
		if d <= VISION:
			u["seen"] = true
			u["last_seen"] = Vector2i(int(u["x"]), int(u["y"]))
			return true
	return false


func _supply_tick(side: String) -> void:
	for u in _alive(side):
		if _supply_ok(u):
			u["supply"] = mini(100, int(u.get("supply", 100)) + 10)
		else:
			u["supply"] = maxi(0, int(u.get("supply", 100)) - 20)
			if int(u["supply"]) <= 0:
				u["hp"] = maxi(0, int(u["hp"]) - 5)


func _attack(att: Dictionary, def: Dictionary) -> void:
	var dist := absi(int(att["x"]) - int(def["x"])) + absi(int(att["y"]) - int(def["y"]))
	if dist > int(att["range"]):
		return
	var counter := _counter(att, def)
	var flank := _facing_bonus(att, def)
	var tdef := float(TERRAIN_DEF.get(_terrain_at(int(def["x"]), int(def["y"])), 1.0))
	var supply_mul := clampf(float(att.get("supply", 100)) / 100.0, 0.45, 1.0)
	var dmg := int(round(float(att["atk"]) * 9.0 * counter * flank / tdef * supply_mul * (0.85 + randf() * 0.3)))
	def["hp"] = maxi(0, int(def["hp"]) - dmg)
	att["acted"] = true
	att["facing"] = _face_toward(att, def)
	_log.append("%s 攻击 %s：%d（克制×%.2f 侧翼×%.2f 地形×%.2f）" % [str(att["unit"]), str(def["unit"]), dmg, counter, flank, tdef])
	if int(def["hp"]) > 0 and dist <= 1:
		var back := int(round(float(def["atk"]) * 4.0 / tdef * (0.8 + randf() * 0.3)))
		att["hp"] = maxi(0, int(att["hp"]) - back)
		_log.append("%s 反击：%d" % [str(def["unit"]), back])
	if int(def["hp"]) <= 0:
		_log.append("%s 被击溃" % str(def["unit"]))
	if int(att["hp"]) <= 0:
		_log.append("%s 被击溃" % str(att["unit"]))


func _face_toward(att: Dictionary, def: Dictionary) -> int:
	var dx := int(def["x"]) - int(att["x"])
	var dy := int(def["y"]) - int(att["y"])
	if abs(dx) >= abs(dy):
		return 0 if dx > 0 else 2
	return 1 if dy > 0 else 3


func _move_unit(u: Dictionary, x: int, y: int) -> void:
	u["facing"] = _face_toward(u, {"x": x, "y": y})
	u["x"] = x
	u["y"] = y
	u["moved"] = true
	_log.append("%s 移动至 (%d,%d)" % [str(u["unit"]), x, y])


## 文明式自动轮选：自动选中下一支尚未行动完毕的我方部队
func _select_next_available_unit() -> void:
	for i in range(_units.size()):
		var u: Dictionary = _units[i]
		if str(u["side"]) == "A" and int(u["hp"]) > 0 and not bool(u.get("acted", false)):
			if not bool(u.get("moved", false)) or _has_target_in_range(u):
				_selected = i
				return
	for i in range(_units.size()):
		var u2: Dictionary = _units[i]
		if str(u2["side"]) == "A" and int(u2["hp"]) > 0:
			_selected = i
			return
	_selected = -1


func _has_target_in_range(u: Dictionary) -> bool:
	for e in _alive("D"):
		if not _visible_to_a(e):
			continue
		var d := absi(int(u["x"]) - int(e["x"])) + absi(int(u["y"]) - int(e["y"]))
		if d <= int(u["range"]):
			return true
	return false


func _gui_input(event: InputEvent) -> void:
	if _finished or _side_turn != "A":
		return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		var is_right: bool = event.button_index == MOUSE_BUTTON_RIGHT
		# Shift+点击：强制行进——不触发行进攻击、不自动收兵，保持选中以便玩家再决定
		var force_move: bool = event.shift_pressed
		var cell := _cell_at(event.position)
		if cell.x < 0:
			return
		var clicked := _unit_at(cell.x, cell.y)
		if not is_right and not force_move and not clicked.is_empty() and str(clicked["side"]) == "A":
			_selected = _units.find(clicked)
			queue_redraw()
			return
		if _selected < 0:
			_select_next_available_unit()
			if _selected < 0:
				return
		var u: Dictionary = _units[_selected]
		if int(u["hp"]) <= 0:
			return
		if not force_move and not clicked.is_empty() and str(clicked["side"]) == "D":
			if not _visible_to_a(clicked):
				_log.append("雾中敌影，未确认目标")
				queue_redraw()
				return
			if bool(u.get("acted", false)):
				return
			var dist := absi(int(u["x"]) - int(clicked["x"])) + absi(int(u["y"]) - int(clicked["y"]))
			# 文明式「行进攻击」：若尚未移动且敌人在移动后射程内，自动先走到相邻格再攻击
			if dist > int(u["range"]) and not bool(u.get("moved", false)):
				var reach_for_atk := _reachable(u)
				var best_step := Vector2i(-1, -1)
				var best_d := 999
				for st in reach_for_atk:
					var d_after := absi(st.x - int(clicked["x"])) + absi(st.y - int(clicked["y"]))
					if d_after <= int(u["range"]) and d_after < best_d:
						best_d = d_after
						best_step = st
				if best_step.x >= 0:
					_move_unit(u, best_step.x, best_step.y)
					dist = best_d
			if dist <= int(u["range"]):
				_attack(u, clicked)
				_check_end()
				if not _finished:
					_select_next_available_unit()
				queue_redraw()
			return
		if not bool(u.get("moved", false)):
			var reach := _reachable(u)
			var target := Vector2i(cell.x, cell.y)
			if reach.has(target):
				_move_unit(u, cell.x, cell.y)
				# Shift 强制行进：不自动结束该部队行动，保持选中
				if not force_move and not _has_target_in_range(u):
					u["acted"] = true
					_select_next_available_unit()
				queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	# 战术棋盘内 Tab 键：手动切换下一支可行动部队
	if _finished or _side_turn != "A":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		_select_next_available_unit()
		queue_redraw()
		get_viewport().set_input_as_handled()


func _cell_at(pos: Vector2) -> Vector2i:
	var local := (pos - _offset) / _cell
	var x := int(floor(local.x))
	var y := int(floor(local.y))
	if x < 0 or y < 0 or x >= GRID_W or y >= GRID_H:
		return Vector2i(-1, -1)
	return Vector2i(x, y)


func _end_player_turn() -> void:
	if _finished:
		return
	_supply_tick("A")
	_ai_side("D")
	_supply_tick("D")
	for u in _units:
		if str(u["side"]) == "A":
			u["moved"] = false
			u["acted"] = false
	_side_turn = "A"
	_check_end()
	if not _finished:
		_select_next_available_unit()
	queue_redraw()


func _ai_side(side: String) -> void:
	for u in _alive(side):
		var enemy := _nearest_enemy(u)
		if enemy.is_empty():
			continue
		var dist := absi(int(u["x"]) - int(enemy["x"])) + absi(int(u["y"]) - int(enemy["y"]))
		# 残血且贴脸：优先脱离
		if float(u["hp"]) / maxf(1.0, float(u["max_hp"])) < 0.25 and dist <= 1:
			var away := _best_step(u, enemy, true)
			if away != Vector2i(int(u["x"]), int(u["y"])):
				_move_unit(u, away.x, away.y)
				continue
		if dist <= int(u["range"]):
			_attack(u, enemy)
			continue
		var step := _best_step(u, enemy, false)
		if step != Vector2i(int(u["x"]), int(u["y"])):
			_move_unit(u, step.x, step.y)


func _best_step(u: Dictionary, enemy: Dictionary, retreat: bool) -> Vector2i:
	var cur := Vector2i(int(u["x"]), int(u["y"]))
	var best := cur
	var best_score := -99999.0
	for step in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
		var nxt: Vector2i = cur + step
		if nxt.x < 0 or nxt.y < 0 or nxt.x >= GRID_W or nxt.y >= GRID_H:
			continue
		if not _unit_at(nxt.x, nxt.y).is_empty():
			continue
		if not _passable(nxt.x, nxt.y, u):
			continue
		var d := absi(nxt.x - int(enemy["x"])) + absi(nxt.y - int(enemy["y"]))
		var tdef := float(TERRAIN_DEF.get(_terrain_at(nxt.x, nxt.y), 1.0))
		var score := 0.0
		if retreat:
			score = d * 10.0 + tdef * 4.0
		else:
			score = -d * 10.0 + tdef * 3.0
			# 远程保持距离，近战贴脸
			if int(u["range"]) >= 2:
				score += 5.0 if d == 2 else (-4.0 if d < 2 else 0.0)
		if score > best_score:
			best_score = score
			best = nxt
	return best


func _nearest_enemy(u: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_score := 99999.0
	for e in _units:
		if str(e["side"]) == str(u["side"]) or int(e["hp"]) <= 0:
			continue
		var d := absi(int(e["x"]) - int(u["x"])) + absi(int(e["y"]) - int(u["y"]))
		var score := float(d) * 10.0 + float(e["hp"]) * 0.04
		if str(e.get("category", "")) == "远程":
			score -= 8.0
		if str(e.get("role", "")) == "前军":
			score -= 3.0
		if score < best_score:
			best_score = score
			best = e
	return best


func auto_resolve(max_rounds := 24) -> void:
	_fog = false  # 自动推演揭雾
	var r := 0
	while r < max_rounds and not _alive("A").is_empty() and not _alive("D").is_empty():
		_supply_tick("A")
		_ai_side("A")
		_supply_tick("D")
		_ai_side("D")
		r += 1
	_check_end()
	if not _finished:
		_finished = true
		var a_hp := 0
		var d_hp := 0
		for u in _alive("A"):
			a_hp += int(u["hp"])
		for u in _alive("D"):
			d_hp += int(u["hp"])
		battle_finished.emit({
			"win": a_hp >= d_hp,
			"atk_loss": maxi(0, _atk_total - a_hp),
			"def_loss": maxi(0, _def_total - d_hp),
			"atk_survivors": a_hp,
			"def_survivors": d_hp,
			"summary": "战术僵持，按剩余兵力判定：攻 %d / 守 %d" % [a_hp, d_hp]
		})
	queue_redraw()


func _check_end() -> void:
	if _finished:
		return
	if _alive("A").is_empty() or _alive("D").is_empty():
		_finished = true
		var a_alive := 0
		var d_alive := 0
		for u in _alive("A"):
			a_alive += int(u["hp"])
		for u in _alive("D"):
			d_alive += int(u["hp"])
		var result := {
			"win": _alive("D").is_empty(),
			"atk_loss": maxi(0, _atk_total - a_alive),
			"def_loss": maxi(0, _def_total - d_alive),
			"atk_survivors": a_alive,
			"def_survivors": d_alive,
			"summary": "\n".join(_log.slice(-6))
		}
		battle_finished.emit(result)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.055, 0.07, 0.97))
	if _terrain.is_empty():
		return
	var w := GRID_W * CELL
	var h := GRID_H * CELL
	_offset = Vector2((size.x - w) * 0.5, (size.y - h) * 0.5 - 10)
	# 地形格
	for y in range(GRID_H):
		for x in range(GRID_W):
			var t := _terrain_at(x, y)
			var col := Color("#2b3d34")
			if t == "forest":
				col = Color("#25412c")
			elif t == "hill":
				col = Color("#4a3f2f")
			elif t == "water":
				col = Color("#23465a")
			elif t == "river":
				col = Color("#1d3b4c")
			elif t == "wall":
				col = Color("#383d40")
			var r := Rect2(_offset + Vector2(x, y) * CELL, Vector2(CELL, CELL))
			draw_rect(r, col)
			draw_rect(r, Color(0.20, 0.28, 0.32, 0.8), false, 1.0)
			if t == "forest":
				draw_string(_font, r.position + Vector2(6, 18), "木", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#a5d6a7"))
			elif t == "hill":
				draw_string(_font, r.position + Vector2(6, 18), "▲", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#d7ccc8"))
			elif t == "water":
				draw_string(_font, r.position + Vector2(6, 18), "≈", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#81d4fa"))
			elif t == "river":
				draw_string(_font, r.position + Vector2(6, 18), "～", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#4fc3f7"))
			elif t == "wall":
				draw_string(_font, r.position + Vector2(6, 18), "▦", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e3eaf0"))
	# 补给节点（本方边缘上/中/下三处）
	for n in _supply_nodes("A"):
		var nr := Rect2(_offset + Vector2(n.x, n.y) * CELL, Vector2(CELL, CELL))
		draw_rect(nr, Color(0.35, 0.62, 0.45, 0.18), true)
		draw_rect(nr, Color("#7ec893"), false, 2.0)
	for n in _supply_nodes("D"):
		var nr2 := Rect2(_offset + Vector2(n.x, n.y) * CELL, Vector2(CELL, CELL))
		draw_rect(nr2, Color(0.62, 0.35, 0.35, 0.18), true)
		draw_rect(nr2, Color("#c8807e"), false, 2.0)
	# 可移动格与可攻击目标（文明式绿格移动、红框攻击）
	if _selected >= 0 and _selected < _units.size():
		var sel: Dictionary = _units[_selected]
		if int(sel["hp"]) > 0:
			var reach_pts := _reachable(sel)
			if not bool(sel.get("moved", false)):
				for v in reach_pts:
					var rr := Rect2(_offset + Vector2(v.x, v.y) * CELL, Vector2(CELL, CELL))
					draw_rect(rr, Color(0.51, 0.78, 0.52, 0.22))
					draw_rect(rr, Color(0.51, 0.78, 0.52, 0.55), false, 1.2)
			if not bool(sel.get("acted", false)):
				for e in _alive("D"):
					if not _visible_to_a(e):
						continue
					var d_now := absi(int(sel["x"]) - int(e["x"])) + absi(int(sel["y"]) - int(e["y"]))
					var can_atk := d_now <= int(sel["range"])
					if not can_atk and not bool(sel.get("moved", false)):
						for st in reach_pts:
							if absi(st.x - int(e["x"])) + absi(st.y - int(e["y"])) <= int(sel["range"]):
								can_atk = true
								break
					if can_atk:
						var er := Rect2(_offset + Vector2(int(e["x"]), int(e["y"])) * CELL, Vector2(CELL, CELL))
						draw_rect(er, Color(0.92, 0.35, 0.32, 0.25))
						draw_rect(er, Color("#ff6b6b"), false, 2.2)
	# 单位
	for u in _units:
		if int(u["hp"]) <= 0:
			continue
		var fog_ghost := _fog and str(u["side"]) == "D" and not _visible_to_a(u)
		var pos := _offset + Vector2(int(u["x"]), int(u["y"])) * CELL
		if fog_ghost:
			# 曾被目击：在最后目击处画残影
			if bool(u.get("seen", false)):
				var gp := _offset + Vector2(u["last_seen"]) * CELL
				var gbody := Rect2(gp + Vector2(8, 14), Vector2(CELL - 16, CELL - 30))
				draw_rect(gbody, Color(0.64, 0.29, 0.29, 0.35))
				draw_string(_font, gp + Vector2(12, 30), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.5))
			continue
		var col := Color("#416f9e") if str(u["side"]) == "A" else Color("#a34a4a")
		if _selected >= 0 and _units[_selected] == u:
			col = col.lightened(0.2)
		var body := Rect2(pos + Vector2(6, 12), Vector2(CELL - 12, CELL - 28))
		draw_rect(body, col)
		draw_rect(body, Color("#e8f0f4"), false, 1.5)
		var hpw := float(u["hp"]) / maxf(1.0, float(u["max_hp"]))
		draw_rect(Rect2(pos + Vector2(8, CELL - 15), Vector2((CELL - 16) * hpw, 5)), Color("#81c784") if str(u["side"]) == "A" else Color("#ef9a9a"))
		draw_string(_font, pos + Vector2(9, 26), "攻" if str(u["side"]) == "A" else "守", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#ffffff"))
		var sup := int(u.get("supply", 100))
		draw_string(_font, pos + Vector2(24, 26), "%d%%" % sup if sup > 0 else "断",
			HORIZONTAL_ALIGNMENT_LEFT, 32, 10, Color("#81c784") if sup > 50 else Color("#ef9a9a"))
		var dir: String = str(["→", "↓", "←", "↑"][int(u["facing"]) % 4])
		draw_string(_font, pos + Vector2(CELL - 20, 26), dir, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffd54f"))
		draw_string(_font, pos + Vector2(9, 44), str(u["unit"]).left(4), HORIZONTAL_ALIGNMENT_LEFT, CELL - 18, 12, Color("#ffffff"))
	# 标题与日志
	var title := "战术战场 · %s · %s" % [_formation_name(_formation), "有雾" if _fog else "通明"]
	if _fog:
		title += " · 变阵(%s)" % ("已用" if _reform_used else "可用")
	draw_string(_font, Vector2(_offset.x, _offset.y - 26), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0c867"))
	var y := _offset.y + h + 22
	for line in _log.slice(-3):
		draw_string(_font, Vector2(_offset.x, y), str(line), HORIZONTAL_ALIGNMENT_LEFT, w, 14, Color("#e3eaf0"))
		y += 16
