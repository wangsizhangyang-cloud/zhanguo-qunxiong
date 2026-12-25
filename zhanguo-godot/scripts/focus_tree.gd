class_name FocusTree
extends RefCounted

## 国策树 · HOI4 式国策系统（战国主题重写）
## 玩家用「政点」逐回合解锁国策；每个国策耗时若干回合完成，永久提供加成或一次性赏赐。
## 树形结构：承先君之志为根，分 变法 / 耕战 / 甲兵 / 纵横 四枝，汇于「王者之业」。

const NODE_W := 150.0
const NODE_H := 52.0
const COL_GAP := 76.0
const ROW_GAP := 14.0

## 树数据。pos 以 [列, 行] 计，绘制时换算像素。
const TREE: Array = [
	# ---------- 根 ----------
	{
		"id": "root", "school": "", "name": "承先君之志", "icon": "承",
		"desc": "先君基业，不可隳于一旦。整肃朝纲，志在一统。",
		"pos": [0, 1], "req": [], "cost": 0, "turns": 1,
		"effects": {"ppTurn": 1.0}, "grant": {},
		"cite": "《史记·秦本纪》：献公即位，镇抚边境，徙治栎阳。"
	},
	# ---------- 变法之枝 ----------
	{
		"id": "reform_1", "school": "法家", "name": "布宪于国", "icon": "法",
		"desc": "颁法度于四境，使吏民知所守。",
		"pos": [1, 0], "req": ["root"], "cost": 25, "turns": 2,
		"effects": {"corruptionTurn": -0.1}, "grant": {"stability": 5.0},
		"cite": "《商君书·更法》：圣人苟可以强国，不法其故。"
	},
	{
		"id": "reform_2", "school": "法家", "name": "开阡陌", "icon": "田",
		"desc": "废井田，开阡陌，民得买卖，地尽其利。",
		"pos": [2, 0], "req": ["reform_1"], "cost": 40, "turns": 3,
		"effects": {"gold": 1.10, "food": 1.05}, "grant": {},
		"cite": "《史记·商君列传》：为田开阡陌封疆，而赋税平。"
	},
	{
		"id": "reform_3", "school": "法家", "name": "县万家之邑", "icon": "县",
		"desc": "并诸小乡聚为县，县置令丞，政令归于一。",
		"pos": [3, 0], "req": ["reform_2"], "cost": 55, "turns": 3,
		"effects": {"gold": 1.10, "corruptionTurn": -0.15}, "grant": {"gold": 150.0},
		"cite": "《史记·商君列传》：集小都乡邑聚为县，置令、丞，凡三十一县。"
	},
	# ---------- 耕战之枝 ----------
	{
		"id": "farm_1", "school": "农家", "name": "劝课农桑", "icon": "粮",
		"desc": "尽职农商，耕织致粟帛多者复其身。",
		"pos": [1, 1], "req": ["root"], "cost": 25, "turns": 2,
		"effects": {"food": 1.10}, "grant": {},
		"cite": "《史记·商君列传》：僇力本业，耕织致粟帛多者复其身。"
	},
	{
		"id": "farm_2", "school": "农家", "name": "修渠垦荒", "icon": "渠",
		"desc": "引水灌田，垦草为畴，仓廪实。",
		"pos": [2, 1], "req": ["farm_1"], "cost": 40, "turns": 3,
		"effects": {"food": 1.12}, "grant": {"food": 200.0},
		"cite": "《河渠书》：蜀守冰凿离碓，辟沫水之害，穿二江成都之中。"
	},
	{
		"id": "farm_3", "school": "农家", "name": "广积粟", "icon": "仓",
		"desc": "粟支三年，而后可以决胜于疆场。",
		"pos": [3, 1], "req": ["farm_2"], "cost": 55, "turns": 3,
		"effects": {"food": 1.15, "upkeep": 0.92}, "grant": {},
		"cite": "《汉书·食货志》：粟者，王者大用，政之本务。"
	},
	# ---------- 甲兵之枝 ----------
	{
		"id": "army_1", "school": "兵家", "name": "缮甲兵", "icon": "甲",
		"desc": "缮甲兵，具卒乘，武备于是大修。",
		"pos": [1, 2], "req": ["root"], "cost": 25, "turns": 2,
		"effects": {"attack": 1.05}, "grant": {},
		"cite": "《左传·隐公元年》：缮甲兵，具卒乘，将袭郑。"
	},
	{
		"id": "army_2", "school": "法家", "name": "军功爵制", "icon": "斗",
		"desc": "斩一首者爵一级，士兵乐战，锐不可当。",
		"pos": [2, 2], "req": ["army_1"], "cost": 45, "turns": 3,
		"effects": {"attack": 1.10, "recruit": 0.92}, "grant": {},
		"cite": "《商君书·境内》：能得甲首一者，赏爵一级，益田一顷。"
	},
	{
		"id": "army_3", "school": "兵家", "name": "披坚执锐", "icon": "锐",
		"desc": "良将坚甲，天下莫当。",
		"pos": [3, 2], "req": ["army_2"], "cost": 60, "turns": 3,
		"effects": {"attack": 1.12, "defense": 1.05}, "grant": {},
		"cite": "《史记·孙子吴起列传》：起之为将，与士卒最下者同衣食。"
	},
	{
		"id": "army_4", "school": "墨家", "name": "攻城之械", "icon": "械",
		"desc": "云梯冲车俱备，围城攻势大增。",
		"pos": [4, 2], "req": ["army_3"], "cost": 70, "turns": 4,
		"effects": {"siege": 1.25}, "grant": {},
		"cite": "《墨子·公输》：公输般为楚造云梯之械成，将以攻宋。"
	},
	# ---------- 纵横之枝 ----------
	{
		"id": "diplo_1", "school": "儒家", "name": "通聘列国", "icon": "聘",
		"desc": "遣使通好，礼闻来学，不闻往教。",
		"pos": [1, 3], "req": ["root"], "cost": 25, "turns": 2,
		"effects": {"diplomacy": 6.0}, "grant": {},
		"cite": "《礼记·曲礼》：礼尚往来。往而不来，非礼也。"
	},
	{
		"id": "diplo_2", "school": "纵横家", "name": "远交近攻", "icon": "略",
		"desc": "得一寸则王之一寸，毋以远易近。",
		"pos": [2, 3], "req": ["diplo_1"], "cost": 45, "turns": 3,
		"effects": {"diplomacy": 5.0, "siege": 1.10}, "grant": {},
		"cite": "《史记·范雎蔡泽列传》：远交以离其交，近攻以得其地。"
	},
	{
		"id": "diplo_3", "school": "纵横家", "name": "间谍之策", "icon": "谍",
		"desc": "金玉间敌，离其君臣，反间既行，城可虚取。",
		"pos": [3, 3], "req": ["diplo_2"], "cost": 60, "turns": 3,
		"effects": {"espionage": 1.0, "corruptionTurn": 0.1}, "grant": {"gold": 100.0},
		"cite": "《史记·赵世家》：秦之间因厚赂赵王嬖臣，使言赵王曰：廉颇易与。"
	},
	# ---------- 终枝 ----------
	{
		"id": "king_1", "school": "法家", "name": "称王建制", "icon": "王",
		"desc": "恃甲兵之利，偃然称王，号令自出。",
		"pos": [5, 1], "req": ["reform_3", "farm_3", "army_4", "diplo_3"], "cost": 100, "turns": 4,
		"effects": {"ppTurn": 2.0, "diplomacy": 8.0, "stabilityTurn": 0.4}, "grant": {"stability": 8.0},
		"cite": "《史记·秦本纪》：惠文君元年……十四年，更为元年。张仪相，率诸侯朝。"
	},
	{
		"id": "king_2", "school": "", "name": "帝业之基", "icon": "帝",
		"desc": "海内为郡县，法令由一统。志之所向，天下莫能当。",
		"pos": [6, 1], "req": ["king_1"], "cost": 150, "turns": 5,
		"effects": {"attack": 1.15, "defense": 1.10, "gold": 1.15, "food": 1.10}, "grant": {"pp": 50.0},
		"cite": "《史记·秦始皇本纪》：皇帝之功，勤劳本事。上农除末，黔首是富。"
	},
]

## 诸子百家本土学派数据见 Statecraft.NATION_SCHOOLS（与 AI 学派被动加成共用一份）

## 可招揽的游士学派（诸子百家游历四方：商鞅由魏入秦、邹衍由齐入燕）
const ALL_SCHOOLS := ["法家", "儒家", "道家", "墨家", "兵家", "农家", "纵横家", "阴阳家", "名家"]

## 行数：0=变法 1=耕战/根 2=甲兵 3=纵横（用于排版）
var nodes: Dictionary = {}       # id -> TREE 字典
var completed: Dictionary = {}   # id -> true
var active: Dictionary = {}      # id -> 剩余回合
var schools: Dictionary = {}     # 学宫已立学派：法家/儒家/… -> true（本土 + 招揽游士）
var statecraft: Statecraft


func setup(sc: Statecraft) -> void:
	statecraft = sc
	for n in TREE:
		nodes[str(n["id"])] = n
	completed.clear()
	active.clear()
	schools.clear()
	# 本土学派（历史依据见 Statecraft.NATION_SCHOOLS 注）
	var nid := "QIN"
	if sc != null:
		nid = str(sc.player)
	for s in (Statecraft.NATION_SCHOOLS.get(nid, []) as Array):
		schools[str(s)] = true


func native_schools() -> Array:
	var nid := "QIN"
	if statecraft != null:
		nid = str(statecraft.player)
	return Statecraft.NATION_SCHOOLS.get(nid, []) as Array


func has_school(name_cn: String) -> bool:
	if name_cn == "":
		return true
	return schools.has(name_cn)


## 招揽游士（诸子百家游历四方）：金 250 + 政点 10，成功率随民心/信誉/外交
func recruit_school(name_cn: String, rng_roll: float = -1.0) -> Dictionary:
	if not ALL_SCHOOLS.has(name_cn):
		return {"ok": false, "msg": "无此学派"}
	if schools.has(name_cn):
		return {"ok": false, "msg": "此学派已在学宫"}
	if native_schools().has(name_cn):
		return {"ok": false, "msg": "此为本国学派，无需招揽"}
	if statecraft == null:
		return {"ok": false, "msg": "未初始化"}
	if statecraft.gold < 250.0:
		return {"ok": false, "msg": "招揽游士需金 250"}
	if statecraft.pp < 10.0:
		return {"ok": false, "msg": "遣使寻访需政点 10"}
	statecraft.gold -= 250.0
	statecraft.pp -= 10.0
	var chance := clampf(0.35 + statecraft.stability / 200.0 + statecraft.reputation / 300.0
		+ float(statecraft.mods().get("diplomacy", 0.0)) * 0.01, 0.25, 0.95)
	var roll := rng_roll if rng_roll >= 0.0 else randf()
	if roll < chance:
		schools[name_cn] = true
		return {"ok": true, "msg": "游士来投：「%s」之学立于学宫（可推行相关国策）" % name_cn}
	return {"ok": false, "msg": "游士观望而去（成功率 %.0f%%，可再来）" % (chance * 100.0)}


## 与 statecraft.mods() 同语义的累计加成（供 set_focus_mods 合并）
func mods() -> Dictionary:
	var m := {"gold": 1.0, "food": 1.0, "upkeep": 1.0, "recruit": 1.0,
		"diplomacy": 0.0, "stabilityTurn": 0.0, "corruptionTurn": 0.0,
		"espionage": 0.0, "attack": 1.0, "defense": 1.0, "siege": 1.0, "ppTurn": 0.0}
	for id in completed.keys():
		if nodes.has(id):
			_merge(m, nodes[id].get("effects", {}))
	return m


func _merge(m: Dictionary, e: Dictionary) -> void:
	for k in ["gold", "food", "upkeep", "recruit", "attack", "defense", "siege"]:
		if e.has(k):
			m[k] = float(m[k]) * float(e[k])
	for k in ["diplomacy", "stabilityTurn", "corruptionTurn", "espionage", "ppTurn"]:
		if e.has(k):
			m[k] = float(m[k]) + float(e[k])


func node(id: String) -> Dictionary:
	return nodes.get(id, {})


func is_completed(id: String) -> bool:
	return completed.has(id)


func is_active(id: String) -> bool:
	return active.has(id)


func can_start(id: String) -> Dictionary:
	var n := node(id)
	if n.is_empty():
		return {"ok": false, "msg": "未知国策"}
	if completed.has(id):
		return {"ok": false, "msg": "此国策已完成"}
	if active.has(id):
		return {"ok": false, "msg": "此国策正在进行"}
	# 学派门槛：需相应诸子百家立于学宫（本土或招揽游士）
	var school := str(n.get("school", ""))
	if school != "" and not has_school(school):
		return {"ok": false, "msg": "需「%s」立于学宫（游历四方之学士可招揽）" % school}
	for rq in (n.get("req", []) as Array):
		if not completed.has(str(rq)):
			return {"ok": false, "msg": "需先完成「%s」" % str(nodes.get(str(rq), {}).get("name", rq))}
	if statecraft != null and statecraft.pp < float(n.get("cost", 0)):
		return {"ok": false, "msg": "政点不足（需 %d，现有 %d）" % [int(n.get("cost", 0)), int(statecraft.pp)]}
	return {"ok": true, "msg": ""}


func start(id: String) -> Dictionary:
	var chk := can_start(id)
	if not bool(chk["ok"]):
		return chk
	var n := node(id)
	if statecraft != null:
		statecraft.pp -= float(n.get("cost", 0))
	active[id] = int(n.get("turns", 1))
	return {"ok": true, "msg": "推行国策「%s」（%d 回合）" % [str(n.get("name", id)), int(n.get("turns", 1))]}


## 每回合推进；返回本回合完成的名录
func tick() -> Array:
	var done: Array = []
	for id in active.keys().duplicate():
		active[id] = int(active[id]) - 1
		if int(active[id]) <= 0:
			var n := node(id)
			completed[id] = true
			active.erase(id)
			done.append(str(n.get("name", id)))
			_apply_grant(n.get("grant", {}))
	return done


func _apply_grant(g: Dictionary) -> void:
	if statecraft == null or g.is_empty():
		return
	if g.has("gold"):
		statecraft.gold += float(g["gold"])
	if g.has("food"):
		statecraft.food += float(g["food"])
	if g.has("pp"):
		statecraft.pp += float(g["pp"])
	if g.has("stability"):
		statecraft.stability = clampf(statecraft.stability + float(g["stability"]), 0.0, 100.0)


func progress(id: String) -> float:
	if completed.has(id):
		return 1.0
	if not active.has(id):
		return 0.0
	var n := node(id)
	var total := int(n.get("turns", 1))
	var left := int(active[id])
	return 1.0 - float(left) / float(maxi(1, total))


## 绘制坐标（像素）：列向右、行向下
func node_pos(n: Dictionary) -> Vector2:
	var p := n.get("pos", [0, 0]) as Array
	var col := int(p[0])
	var row := int(p[1])
	return Vector2(float(col) * (NODE_W + COL_GAP), float(row) * (NODE_H + ROW_GAP))
