class_name Warfare
extends RefCounted

## 战国群雄 · 军队 / 战斗 / 盟军 / 将领派遣（Godot 版）
## 以省份为军队驻地：troops + unit + general；玩家可征兵、调兵、进攻、派将。

const FORMATIONS := {
	"line": {"name": "鱼丽", "atk": 1.0, "def": 1.10},
	"wedge": {"name": "雁行", "atk": 1.15, "def": 0.90},
	"square": {"name": "方圆", "atk": 0.90, "def": 1.20},
	"arrow": {"name": "锋矢", "atk": 1.25, "def": 0.80}
}

const NATION_UNIT := {
	"QIN": "秦锐士", "ZHAO": "胡服骑兵(赵骑射)", "QI": "齐技击",
	"CHU": "乘广王卒(楚王车)", "WEI": "魏武卒", "HAN": "韩国强弩兵(弩兵)",
	"YAN": "塞上戍卒(燕戍边卒)", "ZHOU": "车下属徒(春秋徒兵)", "YUE": "越君子军(亲军/死士)",
	"SONG": "车下属徒(春秋徒兵)", "LU": "车下属徒(春秋徒兵)",
	"W": "舟师水军(吴越楚巴蜀)", "ZS": "车下属徒(春秋徒兵)"
}

## 武将历史初始驻地（按《史记》《左传》《战国策》籍贯/封邑/镇守防区考据）
const GENERAL_HOME := {
	# 秦（[证] 白起郿人属雍；王翦频阳人；蒙氏镇北地；司马错定蜀驻成都；李信陇西人；樗里子/甘茂出函谷）
	"白起": "yong", "孟明视": "yong", "西乞术": "yong", "白乙丙": "yong",
	"王翦": "pinyang", "王贲": "pinyang", "王离": "pinyang",
	"蒙恬": "beidi", "蒙骜": "beidi", "蒙武": "beidi",
	"司马错": "chengdu", "李信": "longxi", "辛胜": "longxi",
	"樗里子": "hangu", "甘茂": "hangu", "向寿": "hangu", "犀首": "hangu", "郑安平": "hangu", "魏章": "shangyu",
	"章邯": "lantian", "杨端和": "lantian", "羌瘣": "chencang",
	"内史腾": "xianyang", "王龁": "xianyang", "桓齮": "xianyang", "麃公": "xianyang",
	# 赵（[证] 李牧常居代雁门；赵奢备北边云中；赵武灵王胡服略代；赵襄子保晋阳；廉颇居邯郸）
	"李牧": "yanmen", "赵武灵王": "dai", "乐乘": "dai",
	"赵奢": "yunzhong", "赵简子": "jinyang", "赵襄子": "jinyang",
	"廉颇": "handan", "庞暖": "handan", "赵括": "handan", "司马尚": "handan",
	# 齐（[证] 田单守即墨；司马穰苴捍高唐；孙膑/田忌战于平陆马陵道；田横守莒；孙武齐临淄人）
	"田单": "jimo", "司马穰苴": "gaotang", "孙膑": "pinglu", "田忌": "pinglu",
	"田横": "ju", "田荣": "ju", "孙武": "linzi", "田儋": "linzi",
	# 楚（[证] 项氏世为楚将封于淮北下蔡；庄蹻略巴黔中；陈胜起于陈；子玉/屈丐镇宛；吴起入郢）
	"项燕": "xiacai", "项梁": "xiacai", "项籍": "xiacai", "龙且": "zhongli",
	"庄蹻": "qianzhong", "陈胜": "huaibei", "吴广": "huaibei",
	"子玉": "wanling", "子反": "wanling", "屈丐": "wanling",
	"吴起": "ying", "景阳": "ying", "唐眛": "ying",
	# 魏（[证] 晋鄙军壁于邺；庞涓/公孙痤守西河少梁；龙贾筑上郡长城；乐羊自安邑伐中山；信陵君居大梁）
	"晋鄙": "ye", "庞涓": "shaoliang", "公孙痤": "shaoliang",
	"龙贾": "shangjun", "乐羊": "anyi", "信陵君": "daliang", "芒卯": "daliang", "公孙喜": "daliang",
	# 韩（[证] 韩重镇宜阳；都新郑）
	"公仲": "yiyang", "申差": "yiyang",
	# 燕（[证] 燕昭王于燕下都武阳拜乐毅；剧辛居武阳；臧荼镇辽西）
	"乐毅": "wuyang", "剧辛": "wuyang", "臧荼": "liaoxi", "骑劫": "ji", "栗腹": "ji",
	# 越 / 吴 / 宋 / 鲁
	"越王句践": "kuaiji", "范蠡": "wusuh", "伍子胥": "diqiu",
	"华元": "suiyang", "南宫万": "tao", "皇父": "tao",
	"曹沫": "qufu", "富父终甥": "qufu",
}

const GENERAL_HOME_CITE := {
	"白起": "[证] 《史记·白起王翦列传》：「白起者，郿人也」（郿属秦故都雍境）",
	"王翦": "[证] 《史记·白起王翦列传》：「王翦者，频阳东乡人也」",
	"王贲": "[证] 《史记·白起王翦列传》频阳王翦之子",
	"蒙恬": "[证] 《史记·蒙恬列传》将三十万众北逐戎狄，驻北地、上郡筑长城",
	"司马错": "[证] 《史记·张仪列传》司马错伐蜀灭之，因镇成都",
	"李信": "[证] 《史记·李将军列传》陇西成纪人，秦将李信",
	"樗里子": "[证] 《史记·樗里子甘茂列传》出函谷道攻韩魏",
	"甘茂": "[证] 《史记·樗里子甘茂列传》出函谷拔韩宜阳",
	"李牧": "[证] 《史记·廉颇蔺相如列传》：「李牧者，赵之北边良将也，常居代雁门，备匈奴」",
	"赵武灵王": "[证] 《史记·赵世家》胡服骑射，北略中山与代、云中",
	"田单": "[证] 《史记·田单列传》即墨推田单为将，坚守即墨破燕军",
	"司马穰苴": "[证] 《史记·司马穰苴列传》景公拜为将军，捍齐西高唐、阿之境",
	"项燕": "[证] 《史记·项羽本纪》项氏世为楚将，封于项（淮北下蔡境）",
	"庄蹻": "[证] 《史记·西南夷列传》庄蹻将兵循江上，略巴、黔中以西",
	"晋鄙": "[证] 《史记·魏公子列传》魏王使将军晋鄙将十万众救赵，留军壁邺",
	"乐毅": "[证] 《史记·乐毅列传》燕昭王于武阳筑台拜乐毅为上将军",
	"越王句践": "[证] 《史记·越王句践世家》句践栖于会稽",
}

var player := "QIN"
var provinces: Array = []
var units: Array = []
var generals: Array = []
var statecraft: Statecraft
var armies: Dictionary = {}
var allied: Dictionary = {}
var corps: Array = []
var sieges: Dictionary = {}
var shared_vision: Dictionary = {}
var allied_plans: Array = []
var next_corps_id := 1
var extra_generals: Array = []
var lost_generals: Array = []
var general_loc: Dictionary = {}          # 武将名 -> 当前所在城邑 pid
var general_moves: Dictionary = {}        # 武将名 -> 本回合剩余移动城数（每回合 1 城）
var general_transit: Dictionary = {}      # 武将名 -> {target: pid, path: [pid...]}
var rng := RandomNumberGenerator.new()
# 热路径 O(1) 查找缓存（setup 时建；省/兵种/武将对象为引用，原地改 owner/troops 不影响缓存）
var _prov_by_id: Dictionary = {}
var _unit_by_name: Dictionary = {}
var _general_by_name: Dictionary = {}


func setup(map_data: Dictionary, units_data: Array, generals_data: Array, sc: Statecraft, player_nation: String = "QIN") -> void:
	player = player_nation
	provinces = map_data.get("provinces", [])
	if map_data.has("adj"):
		_adj_map = map_data.get("adj", {})
	units = units_data
	generals = generals_data
	statecraft = sc
	armies.clear()
	allied.clear()
	corps.clear()
	sieges.clear()
	shared_vision.clear()
	allied_plans.clear()
	next_corps_id = 1
	extra_generals.clear()
	lost_generals.clear()
	general_loc.clear()
	general_moves.clear()
	general_transit.clear()
	rng.randomize()
	_prov_by_id.clear()
	for p in provinces:
		_prov_by_id[str(p.get("id", ""))] = p
	_unit_by_name.clear()
	for u in units:
		_unit_by_name[str(u.get("name", ""))] = u
	_general_by_name.clear()
	for g in generals:
		_general_by_name[str(g.get("name", ""))] = g
	_extract_pass_provs()
	for p in provinces:
		var pid := str(p.get("id", ""))
		var owner := str(p.get("owner", ""))
		var cap := bool(p.get("cap", false))
		var t := 450
		if cap:
			t = 1100
		if owner in ["ZHOU", "YUE", "SONG", "LU", "W", "ZS"]:
			t = 300 if not cap else 450
		armies[pid] = {"troops": t, "unit": unit_for_nation(owner), "general": ""}
	# AI 各国首都先派一名本国名将
	for nid in ["QIN", "ZHAO", "QI", "CHU", "WEI", "HAN", "YAN"]:
		if nid == player:
			continue
		var cap_pid := _capital_of(nid)
		if cap_pid == "":
			continue
		var g := _best_general_of(nid, [])
		if g != "":
			armies[cap_pid]["general"] = g
	# 玩家武将按历史初始驻地落位，并在所在城邑自动统兵（每城取评分最高者）
	_init_general_locations()


func unit_for_nation(nid: String) -> String:
	return str(NATION_UNIT.get(nid, "车下属徒(春秋徒兵)"))


func unit_data(name: String) -> Dictionary:
	return _unit_by_name.get(name, {})


## 兵种可否由某国征召（available_to 含 "all" 或国家 id）
func unit_available(unit_name: String, nid: String) -> bool:
	var u := unit_data(unit_name)
	if u.is_empty():
		return false
	var av := u.get("available_to", []) as Array
	if av.is_empty() or av.has("all"):
		return true
	return av.has(nid)


## 八大类克制（与旧 category 克制相乘，仅覆盖旧表未处理的组合）
func class_counter(atk_class: String, def_class: String, terrain: String) -> float:
	match atk_class:
		"骑兵":
			if def_class in ["弓兵", "工兵", "杂兵"]:
				return 1.25
			if def_class == "长矛兵":
				return 0.85
		"长矛兵":
			if def_class in ["骑兵", "骑射兵"]:
				return 1.20
		"骑射兵":
			if def_class in ["长矛兵", "杂兵", "弓兵", "工兵"]:
				return 1.20
			if def_class == "盾兵":
				return 0.85
		"盾兵":
			if def_class == "骑射兵":
				return 1.15
		"弓兵":
			if def_class == "盾兵":
				return 1.15
			if def_class == "骑兵":
				return 1.10
		"战车兵":
			if def_class in ["杂兵", "长矛兵"]:
				return 1.20 if terrain == "平原" else 0.85
			if def_class == "骑兵":
				return 0.85
		"工兵":
			if def_class in ["骑兵", "杂兵"]:
				return 0.85
		"杂兵":
			if def_class == "盾兵":
				return 0.85
	return 1.0


func army_at(pid: String) -> Dictionary:
	if not armies.has(pid):
		armies[pid] = {"troops": 0, "unit": unit_for_nation(str(_province(pid).get("owner", ""))), "general": ""}
	return armies[pid]


func _province(pid: String) -> Dictionary:
	return _prov_by_id.get(pid, {})


func _capital_of(nid: String) -> String:
	# 都城陷落后仍有他城：退守行在（取该国首个城邑），避免 AI 无都即停摆
	var fallback := ""
	for p in provinces:
		if str(p.get("owner", "")) != nid:
			continue
		if fallback == "":
			fallback = str(p.get("id", ""))
		if bool(p.get("cap", false)):
			return str(p.get("id", ""))
	return fallback


func is_civil_official(gname: String) -> bool:
	return statecraft != null and statecraft.is_official(gname)


func _best_general_of(nid: String, exclude: Array) -> String:
	var nn := str(statecraft.nations.get(nid, {}).get("name", nid))
	var best := ""
	var best_score := -999.0
	for g in generals:
		var gname := str(g.get("name", ""))
		if exclude.has(gname) or is_civil_official(gname):
			continue
		if not str(g.get("state", "")).contains(nn):
			continue
		var score := float(g.get("overall", 0.0))
		if score > best_score:
			best_score = score
			best = gname
	return best


func general_data(gname: String) -> Dictionary:
	return _general_by_name.get(gname, {})


func general_bonus(gname: String) -> float:
	if gname == "":
		return 1.0
	var g := general_data(gname)
	if g.is_empty():
		return 1.0
	return 1.0 + float(g.get("overall", 6.0)) / 100.0


func player_generals() -> Array:
	var out: Array = []
	var nn := str(statecraft.nations.get(player, {}).get("name", player))
	for g in generals:
		var gname := str(g.get("name", ""))
		if lost_generals.has(gname) or is_civil_official(gname):
			continue
		if str(g.get("state", "")).contains(nn):
			out.append(gname)
	for gname in statecraft.recruited_generals:
		if not out.has(gname) and not lost_generals.has(gname) and not is_civil_official(str(gname)):
			out.append(gname)
	return out


func _init_general_locations() -> void:
	general_loc.clear()
	general_moves.clear()
	general_transit.clear()
	var cap_pid := _capital_of(player)
	if cap_pid == "" and statecraft != null:
		cap_pid = statecraft._capital_of(player)
	for gname in player_generals():
		var hp := str(GENERAL_HOME.get(str(gname), ""))
		var p_home := _province(hp)
		if hp != "" and not p_home.is_empty() and str(p_home.get("owner", "")) == player:
			general_loc[str(gname)] = hp
		else:
			general_loc[str(gname)] = cap_pid
		general_moves[str(gname)] = 1
	# 各城由当地综合评分最高的武将默认统兵
	for p in provinces:
		if str(p.get("owner", "")) != player:
			continue
		var pid := str(p.get("id", ""))
		var best_g := ""
		var best_ov := -1.0
		for gname in player_generals():
			if str(general_loc.get(str(gname), "")) != pid:
				continue
			var ov := float(general_data(str(gname)).get("overall", 0.0))
			if ov > best_ov:
				best_ov = ov
				best_g = str(gname)
		if best_g != "":
			army_at(pid)["general"] = best_g


func general_location(gname: String) -> String:
	if general_loc.has(gname):
		return str(general_loc[gname])
	var assigned := assigned_map()
	if assigned.has(gname):
		general_loc[gname] = str(assigned[gname])
		return str(assigned[gname])
	var hp := str(GENERAL_HOME.get(gname, ""))
	var p_home := _province(hp)
	var cap := _capital_of(player)
	var loc := hp if (hp != "" and not p_home.is_empty() and str(p_home.get("owner", "")) == player) else cap
	general_loc[gname] = loc
	if not general_moves.has(gname):
		general_moves[gname] = 1
	return loc


func general_transit_to(pid: String) -> Dictionary:
	for gname in general_transit.keys():
		var tr: Dictionary = general_transit[gname]
		if str(tr.get("target", "")) == pid:
			return {"name": str(gname), "loc": general_location(str(gname)), "eta": (tr.get("path", []) as Array).size()}
	return {}


func assigned_map() -> Dictionary:
	var m: Dictionary = {}
	for pid in armies.keys():
		var p := _province(str(pid))
		if p.is_empty() or str(p.get("owner", "")) != player:
			continue
		var g := str(armies[pid].get("general", ""))
		if g != "":
			m[g] = pid
	return m


func available_generals(pid: String) -> Array:
	var out: Array = []
	for gname in player_generals():
		out.append(gname)
	if statecraft != null and pid != "":
		out.sort_custom(func(a, b):
			var da := statecraft.province_distance(general_location(str(a)), pid)
			var db := statecraft.province_distance(general_location(str(b)), pid)
			if da != db:
				return da < db
			return float(general_data(str(a)).get("overall", 0.0)) > float(general_data(str(b)).get("overall", 0.0)))
	return out


## 派遣武将：每回合只能移动 1 座城！若在异城则按最短路逐回合赴任
func assign_general(pid: String, gname: String) -> Dictionary:
	var p := _province(pid)
	if p.is_empty() or str(p.get("owner", "")) != player:
		return {"ok": false, "msg": "只能给我方城邑派将"}
	if gname == "":
		army_at(pid)["general"] = ""
		for k in general_transit.keys():
			if str(general_transit[k].get("target", "")) == pid:
				general_transit.erase(k)
		return {"ok": true, "msg": "已撤回 %s 主将" % str(p.get("name", pid))}
	if is_civil_official(gname):
		return {"ok": false, "msg": "%s 为文官，不可统兵，请派往城邑治民" % gname}
	if not player_generals().has(gname):
		return {"ok": false, "msg": "此将不在我方"}
	# 卸去原驻军或军团主将职务及旧行程
	for other_pid in armies.keys():
		if str(armies[other_pid].get("general", "")) == gname and str(other_pid) != pid:
			armies[other_pid]["general"] = ""
	for c in corps:
		if str(c.get("general", "")) == gname:
			c["general"] = ""
	general_transit.erase(gname)
	var cur_loc := general_location(gname)
	if not general_moves.has(gname):
		general_moves[gname] = 1
	if cur_loc == pid:
		army_at(pid)["general"] = gname
		return {"ok": true, "in_transit": false, "loc": pid, "eta": 0,
			"msg": "武将 %s 就地于 %s 统兵" % [gname, str(p.get("name", pid))]}
	var path: Array = statecraft.shortest_path(cur_loc, pid) if statecraft != null else [pid]
	var start_name := str(_province(cur_loc).get("name", cur_loc))
	if int(general_moves.get(gname, 1)) > 0 and not path.is_empty():
		cur_loc = str(path.pop_front())
		general_loc[gname] = cur_loc
		general_moves[gname] = 0
	if cur_loc == pid:
		army_at(pid)["general"] = gname
		return {"ok": true, "in_transit": false, "loc": pid, "eta": 0,
			"msg": "武将 %s 自 %s 行1城抵 %s 统兵" % [gname, start_name, str(p.get("name", pid))]}
	army_at(pid)["general"] = ""
	general_transit[gname] = {"target": pid, "path": path}
	var cur_name := str(_province(cur_loc).get("name", cur_loc))
	return {"ok": true, "in_transit": true, "loc": cur_loc, "eta": path.size(),
		"msg": "武将 %s 自 %s 启程赴 %s（每回合行1城，现至 %s，尚需 %d 回合抵达统兵）" % [
			gname, start_name, str(p.get("name", pid)), cur_name, path.size()]}


## 清除某武将在各国驻军/独立军团中的主将任职与行程（不记入 lost_generals；去职/策反共用）
func clear_general_assignment(gname: String) -> void:
	for pid in armies.keys():
		if str(armies[pid].get("general", "")) == gname:
			armies[pid]["general"] = ""
	for c in corps:
		if str(c.get("general", "")) == gname:
			c["general"] = ""
	general_transit.erase(gname)


func remove_general(gname: String) -> void:
	if gname == "":
		return
	clear_general_assignment(gname)
	general_moves.erase(gname)
	if not lost_generals.has(gname):
		lost_generals.append(gname)


## 外交吞并/策反转入城邑后清理其中残留的他国主将任职（防敌将名号继续给我方驻军加成）
func sanitize_player_assignments() -> void:
	var mine := player_generals()
	for pid in armies.keys():
		var p := _province(str(pid))
		if p.is_empty() or str(p.get("owner", "")) != player:
			continue
		var g := str(armies[pid].get("general", ""))
		if g != "" and not mine.has(g):
			clear_general_assignment(g)
	for c in corps:
		if str(c.get("owner", "")) == player and not bool(c.get("ai", false)):
			var cg := str(c.get("general", ""))
			if cg != "" and not mine.has(cg):
				c["general"] = ""


func recruit(pid: String, unit_name: String, amount: int = 300) -> Dictionary:
	var p := _province(pid)
	if p.is_empty() or str(p.get("owner", "")) != player:
		return {"ok": false, "msg": "只能在我方城邑征兵"}
	var u := unit_data(unit_name)
	if u.is_empty():
		return {"ok": false, "msg": "未知兵种"}
	if not unit_available(unit_name, player):
		var owner_names: Array = []
		for nid2 in (u.get("available_to", []) as Array):
			owner_names.append(statecraft.nation_name(str(nid2)) if statecraft != null else str(nid2))
		return {"ok": false, "msg": "%s 为 %s 特色兵种，他国不可征召" % [unit_name, "、".join(owner_names)]}
	var cg := int(u.get("cost_money", 5)) * 18
	var cf := int(u.get("cost_grain", 5)) * 10
	if statecraft.gold < cg or statecraft.food < cf:
		return {"ok": false, "msg": "征兵需金%d、粮%d" % [cg, cf]}
	statecraft.gold -= cg
	statecraft.food -= cf
	var a := army_at(pid)
	# 换装：保留兵力，按新兵种计
	a["unit"] = unit_name
	a["troops"] = int(a["troops"]) + amount
	return {"ok": true, "msg": "%s 征兵 %d（%s），耗金%d粮%d" % [str(p.get("name", pid)), amount, unit_name, cg, cf]}


func move(from_pid: String, to_pid: String, amount: int) -> Dictionary:
	var f := _province(from_pid)
	var t := _province(to_pid)
	if f.is_empty() or t.is_empty():
		return {"ok": false, "msg": "城邑不存在"}
	if str(f.get("owner", "")) != player or str(t.get("owner", "")) != player:
		return {"ok": false, "msg": "只能在我方城邑之间调兵"}
	if not _adjacent(from_pid, to_pid):
		return {"ok": false, "msg": "只能向相邻城邑调兵"}
	var a := army_at(from_pid)
	if amount < 1 or amount > int(a["troops"]):
		return {"ok": false, "msg": "兵力不足"}
	a["troops"] = int(a["troops"]) - amount
	var b := army_at(to_pid)
	b["troops"] = int(b["troops"]) + amount
	if str(b["unit"]) == "":
		b["unit"] = str(a["unit"])
	return {"ok": true, "msg": "%s → %s 调兵 %d" % [str(f.get("name", from_pid)), str(t.get("name", to_pid)), amount]}


func add_allied(nid: String, pid: String, troops: int, turns: int = 5) -> void:
	var c := spawn_corps(nid, pid, troops, unit_for_nation(nid), "", true, turns)
	c["expedition"] = true
	corps.append(c)


func allied_at(pid: String) -> Dictionary:
	return allied.get(pid, {})


func set_shared_vision(nid: String, turns: int = 3) -> void:
	shared_vision[nid] = turns


func has_shared_vision(nid: String) -> bool:
	return shared_vision.has(nid) and int(shared_vision[nid]) > 0


func player_visible_targets() -> Array:
	var out: Array = []
	for p in provinces:
		if str(p.get("owner", "")) != player:
			continue
		var pid := str(p.get("id", ""))
		for q in (_adj_map.get(pid, []) as Array):
			var qp := _province(str(q))
			if qp.is_empty():
				continue
			if str(qp.get("owner", "")) != player and not out.has(str(q)):
				out.append(str(q))
	return out


func spawn_corps(owner: String, pid: String, troops: int, unit_name: String, general: String, ai := false, turns := 0) -> Dictionary:
	var c := {
		"id": next_corps_id, "owner": owner, "location": pid, "troops": troops,
		"unit": unit_name, "general": general, "supply": 100, "max_supply": 100,
		"moves_left": 1, "ai": ai, "expedition": false, "turns_left": turns,
		"siege_target": ""
	}
	next_corps_id += 1
	return c


func create_corps(pid: String, troops: int) -> Dictionary:
	var p := _province(pid)
	if p.is_empty() or str(p.get("owner", "")) != player:
		return {"ok": false, "msg": "只能从我方城邑建军"}
	var a := army_at(pid)
	if troops < 100 or troops > int(a["troops"]):
		return {"ok": false, "msg": "建军至少100，且不能超过驻军"}
	a["troops"] = int(a["troops"]) - troops
	var gen_taken := str(a.get("general", ""))
	var c := spawn_corps(player, pid, troops, str(a.get("unit", unit_for_nation(player))), gen_taken, false, 0)
	# 主将随军：建军后原城驻军不再保留同一主将（防一人两处加成/双份统兵）
	if gen_taken != "":
		a["general"] = ""
	c["moves_left"] = 0
	corps.append(c)
	return {"ok": true, "msg": "在 %s 建军团 #%d（%d兵）" % [str(p.get("name", pid)), int(c["id"]), troops], "corps": c}


func corps_by_id(cid: int) -> Dictionary:
	for c in corps:
		if int(c.get("id", -1)) == cid:
			return c
	return {}


func player_corps() -> Array:
	var out: Array = []
	for c in corps:
		if str(c.get("owner", "")) == player and not bool(c.get("ai", false)):
			out.append(c)
	return out


## 玩家指令边界：只能指挥自己的非盟军军团（AI/盟军军团由 allied_ai_turn 自行行动）
func _is_player_corps(c: Dictionary) -> bool:
	return not c.is_empty() and not bool(c.get("ai", false)) and str(c.get("owner", "")) == player


func move_corps(cid: int, to_pid: String) -> Dictionary:
	var c := corps_by_id(cid)
	if c.is_empty():
		return {"ok": false, "msg": "军团不存在"}
	if not _is_player_corps(c):
		return {"ok": false, "msg": "只能指挥我方军团"}
	if int(c.get("moves_left", 0)) <= 0:
		return {"ok": false, "msg": "本回合已行动"}
	if not _adjacent(str(c.get("location", "")), to_pid):
		return {"ok": false, "msg": "只能移动到相邻城邑"}
	var t := _province(to_pid)
	if t.is_empty():
		return {"ok": false, "msg": "目标不存在"}
	var allowed := [str(c.get("owner", "")), player]
	if not allowed.has(str(t.get("owner", ""))):
		return {"ok": false, "msg": "目标不是友方城邑"}
	c["location"] = to_pid
	c["moves_left"] = 0
	var cg := str(c.get("general", ""))
	if cg != "":
		general_loc[cg] = to_pid
		general_moves[cg] = 0
	return {"ok": true, "msg": "军团 #%d 移至 %s" % [cid, str(t.get("name", to_pid))]}


func disband_corps(cid: int) -> Dictionary:
	var c := corps_by_id(cid)
	if c.is_empty():
		return {"ok": false, "msg": "军团不存在"}
	if not _is_player_corps(c):
		return {"ok": false, "msg": "只能指挥我方军团"}
	var loc := str(c.get("location", ""))
	var p := _province(loc)
	if not p.is_empty() and [str(c.get("owner", "")), player].has(str(p.get("owner", ""))):
		army_at(loc)["troops"] = int(army_at(loc).get("troops", 0)) + int(c.get("troops", 0))
	corps.erase(c)
	return {"ok": true, "msg": "军团 #%d 解散，兵力归本地" % cid}


## 军团并入驻军：把军团兵力并入所在城邑驻军（与解散不同：不强制撤编、可保留建制再战）
func merge_corps(cid: int) -> Dictionary:
	var c := corps_by_id(cid)
	if c.is_empty():
		return {"ok": false, "msg": "军团不存在"}
	if not _is_player_corps(c):
		return {"ok": false, "msg": "只能指挥我方军团"}
	var loc := str(c.get("location", ""))
	var p := _province(loc)
	if p.is_empty() or not [str(c.get("owner", "")), player].has(str(p.get("owner", ""))):
		return {"ok": false, "msg": "军团不在友方城邑，无法并入"}
	var a := army_at(loc)
	a["troops"] = int(a.get("troops", 0)) + int(c.get("troops", 0))
	if str(c.get("general", "")) != "" and str(a.get("general", "")) == "":
		a["general"] = str(c["general"])
	var msg := "军团 #%d 并入 %s 驻军（+%d兵）" % [cid, str(p.get("name", loc)), int(c.get("troops", 0))]
	corps.erase(c)
	return {"ok": true, "msg": msg}


func assign_corps_general(cid: int, gname: String) -> Dictionary:
	var c := corps_by_id(cid)
	if c.is_empty():
		return {"ok": false, "msg": "军团不存在"}
	if not _is_player_corps(c):
		return {"ok": false, "msg": "只能指挥我方军团"}
	if gname != "" and is_civil_official(gname):
		return {"ok": false, "msg": "%s 为文官，不可统兵，请派往城邑治民" % gname}
	if gname != "" and not player_generals().has(gname):
		return {"ok": false, "msg": "此将不在我方"}
	if gname != "":
		for other in corps:
			if int(other.get("id", -1)) != cid and str(other.get("general", "")) == gname:
				other["general"] = ""
		for pid in armies.keys():
			if str(armies[pid].get("general", "")) == gname:
				armies[pid]["general"] = ""
	c["general"] = gname
	return {"ok": true, "msg": "军团 #%d 主将：%s" % [cid, gname if gname != "" else "—"]}


func _supply_network(owner: String) -> Dictionary:
	var cap := _capital_of(owner)
	var seen: Dictionary = {}
	if cap == "":
		return seen
	seen[cap] = true
	var q: Array = [cap]
	while not q.is_empty():
		var pid := str(q.pop_front())
		for nxt in (_adj_map.get(pid, []) as Array):
			var npid := str(nxt)
			if seen.has(npid):
				continue
			var np := _province(npid)
			if not np.is_empty() and str(np.get("owner", "")) == owner:
				seen[npid] = true
				q.append(npid)
	return seen


func _has_supply_line(owner: String, pid: String) -> bool:
	if owner == "":
		return false
	var net := _supply_network(owner)
	if net.has(pid):
		return true
	for q in (_adj_map.get(pid, []) as Array):
		if net.has(str(q)):
			return true
	return false


func start_siege_from_corps(cid: int, target_pid: String, beneficiary := "", coord_bonus := 1.0, from_ai := false) -> Dictionary:
	var c := corps_by_id(cid)
	if c.is_empty():
		return {"ok": false, "msg": "军团不存在"}
	if not from_ai and not _is_player_corps(c):
		return {"ok": false, "msg": "只能指挥我方军团"}
	var t := _province(target_pid)
	if t.is_empty():
		return {"ok": false, "msg": "目标不存在"}
	if str(t.get("owner", "")) == str(c.get("owner", "")):
		return {"ok": false, "msg": "目标已是友方"}
	if not _adjacent(str(c.get("location", "")), target_pid):
		return {"ok": false, "msg": "需先移动到目标邻城"}
	var attacker_now := beneficiary if beneficiary != "" else str(c.get("owner", ""))
	if str(t.get("owner", "")) == attacker_now:
		return {"ok": false, "msg": "目标已是友方"}
	if sieges.has(target_pid):
		var s: Dictionary = sieges[target_pid]
		if str(s.get("attacker", "")) == str(c.get("owner", "")) or str(s.get("attacker", "")) == beneficiary:
			s["troops"] = int(s["troops"]) + int(c.get("troops", 0))
			corps.erase(c)
			return {"ok": true, "msg": "军团 #%d 加入 %s 围城" % [cid, str(t.get("name", target_pid))]}
		return {"ok": false, "msg": "该城已在围城中"}
	# 围城条件校验通过后才背弃条约（避免无效围城指令也扣信誉/破盟）
	if attacker_now == player and statecraft != null:
		if statecraft.is_allied(str(t.get("owner", ""))) or statecraft.has_truce(str(t.get("owner", ""))):
			statecraft.violate_treaty(str(t.get("owner", "")))
	var attacker := beneficiary if beneficiary != "" else str(c.get("owner", ""))
	sieges[target_pid] = {
		"attacker": attacker, "corps_id": cid, "troops": int(c.get("troops", 0)),
		"unit": str(c.get("unit", "")), "general": str(c.get("general", "")),
		"rounds": 0, "supply": 100, "source": str(c.get("location", "")),
		"formation": "line", "coord": coord_bonus,
		"allied_from": str(c.get("owner", "")) if str(c.get("owner", "")) != attacker else "",
		# HOI4 式围城进度：0~100，进度满则城破；wall 为城防基数（都城更难）
		"progress": 0.0, "wall": 130.0 if bool(t.get("cap", false)) else (115.0 if str(t.get("terrain", "")) == "山地" else 100.0)
	}
	c["siege_target"] = target_pid
	c["location"] = str(c.get("location", ""))
	return {"ok": true, "msg": "%s 开始围城 %s（%d兵）" % [statecraft.nation_name(attacker), str(t.get("name", target_pid)), int(c.get("troops", 0))]}


## 缔结和约（同盟/互不侵犯/联姻）时解除该国对我方的围城，避免「已签约仍在攻城」
func cancel_sieges_by(attacker_nid: String) -> int:
	var n := 0
	for pid in sieges.keys():
		var s: Dictionary = sieges[pid]
		if str(s.get("attacker", "")) != attacker_nid:
			continue
		var c := corps_by_id(int(s.get("corps_id", -1)))
		if not c.is_empty():
			if bool(c.get("ai", false)) and not bool(c.get("expedition", false)):
				corps.erase(c)  # 敌方 AI 围城军团随解约撤离
			else:
				c["location"] = str(s.get("source", c.get("location", "")))
				c["troops"] = int(s.get("troops", 0))
				c["supply"] = 60
				c["moves_left"] = 1
				c["siege_target"] = ""
		sieges.erase(pid)
		n += 1
	return n


## 同盟/互不侵犯期间 AI 不应主动进攻玩家（也不借道袭邻）
func _ai_can_attack_player(nid: String) -> bool:
	if statecraft == null:
		return true
	return not statecraft.is_allied(nid) and not statecraft.has_truce(nid)


func siege_targets() -> Array:
	var out: Array = []
	for pid in sieges.keys():
		out.append(pid)
	return out


func siege_info(pid: String) -> Dictionary:
	return sieges.get(pid, {})


func abandon_siege(pid: String) -> Dictionary:
	if not sieges.has(pid):
		return {"ok": false, "msg": "此城未在围城"}
	var s: Dictionary = sieges[pid]
	if str(s.get("attacker", "")) != player:
		return {"ok": false, "msg": "只能撤我方围城"}
	var c := corps_by_id(int(s.get("corps_id", -1)))
	if not c.is_empty():
		c["location"] = str(s.get("source", c.get("location", "")))
		c["troops"] = int(s.get("troops", 0))
		c["supply"] = 40
		c["moves_left"] = 1
		c["siege_target"] = ""
	sieges.erase(pid)
	return {"ok": true, "msg": "撤围 %s" % str(_province(pid).get("name", pid))}


func siege_tick() -> Array:
	var reports: Array = []
	for target in sieges.keys():
		var s: Dictionary = sieges[target]
		var t := _province(str(target))
		if t.is_empty():
			sieges.erase(target)
			continue
		if str(t.get("owner", "")) == str(s.get("attacker", "")):
			sieges.erase(target)
			continue
		# 攻方已亡国（诸城尽失）：残存围城自动解除，避免死国凭围城复国
		var atk_nid := str(s.get("attacker", ""))
		if statecraft != null and atk_nid != player and statecraft.province_count(atk_nid) <= 0:
			var dead_c := corps_by_id(int(s.get("corps_id", -1)))
			if not dead_c.is_empty():
				corps.erase(dead_c)
			sieges.erase(target)
			continue
		var d := army_at(str(target))
		var supplied := _has_supply_line(str(s.get("attacker", "")), str(target))
		s["supply"] = int(clampf(float(s.get("supply", 100)) + (18.0 if supplied else -18.0), 0.0, 100.0))
		if int(s["supply"]) <= 0:
			s["troops"] = int(round(float(s.get("troops", 0)) * 0.90))
			s["progress"] = maxf(0.0, float(s.get("progress", 0.0)) - 8.0)
		var au := unit_data(str(s.get("unit", "")))
		var du := unit_data(str(d.get("unit", unit_for_nation(str(t.get("owner", ""))))))
		var fm := formation_mult(str(s.get("formation", "line")))
		var counter := counter_mult(str(s.get("unit", "")), str(d.get("unit", "")), str(t.get("terrain", "平原")))
		var flank := bool(s.get("flank", false))
		var atk_power := float(s.get("troops", 0)) * (float(au.get("attack", 5)) / 10.0) * (0.9 + rng.randf() * 0.2) * general_bonus(str(s.get("general", ""))) * clampf(float(s.get("supply", 100)) / 100.0, 0.4, 1.0) * float(fm["atk"]) * counter * float(s.get("coord", 1.0)) * (1.15 if flank else 1.0)
		var def_power := float(d.get("troops", 0)) * (float(du.get("defense", 5)) / 10.0) * _terrain_mult(str(target)) * (1.3 if bool(t.get("cap", false)) else 1.0) * (0.9 + rng.randf() * 0.2) * general_bonus(str(d.get("general", ""))) * float(fm["def"]) * (0.90 if flank else 1.0)
		# 国策树加成（攻方/守方为玩家时）
		if statecraft != null:
			var wm := statecraft.mods()
			if str(s.get("attacker", "")) == player:
				atk_power *= float(wm.get("attack", 1.0)) * float(wm.get("siege", 1.0))
			else:
				# AI 兵家学派被动：缮甲厉兵，攻方战力 +5%（见 Statecraft.ai_school_mods）
				atk_power *= float(statecraft.ai_school_mods(str(s.get("attacker", ""))).get("attack", 1.0))
			if str(t.get("owner", "")) == player:
				def_power *= float(wm.get("defense", 1.0))
		var atk_loss := int(round(float(s.get("troops", 0)) * clampf(def_power / maxf(1.0, atk_power), 0.0, 1.0) * 0.14))
		var def_loss := int(round(float(d.get("troops", 0)) * clampf(atk_power / maxf(1.0, def_power), 0.0, 1.0) * 0.30))
		s["troops"] = maxi(0, int(s.get("troops", 0)) - atk_loss)
		d["troops"] = maxi(0, int(d.get("troops", 0)) - def_loss)
		# 围城进度：攻势越盛涨得越快；补给枯竭则停滞
		var wall: float = float(s.get("wall", 100.0))
		var gain := clampf(atk_power / maxf(1.0, def_power), 0.2, 3.0) * 9.0 * clampf(float(s.get("supply", 0)) / 100.0, 0.3, 1.0)
		# 工兵器械：云梯冲车助攻，围城进度 +15%（《墨子·公输》云梯之械）
		if str(au.get("unit_class", "")) == "工兵":
			gain *= 1.15
		s["progress"] = clampf(float(s.get("progress", 0.0)) + gain, 0.0, 100.0)
		s["rounds"] = int(s.get("rounds", 0)) + 1
		if int(d.get("troops", 0)) <= 60 or float(s.get("progress", 0.0)) >= wall:
			t["owner"] = str(s.get("attacker", ""))
			var b := army_at(str(target))
			b["troops"] = int(s.get("troops", 0))
			b["unit"] = str(s.get("unit", ""))
			b["general"] = str(s.get("general", ""))
			if str(b["general"]) != "":
				general_loc[str(b["general"])] = str(target)
				general_moves[str(b["general"])] = 0
			var c := corps_by_id(int(s.get("corps_id", -1)))
			if not c.is_empty():
				corps.erase(c)
			sieges.erase(target)
			reports.append("「陷」%s 围城 %d 回合后陷落（城防 %.0f%%），%d 兵进驻" % [str(t.get("name", target)), int(s.get("rounds", 0)), float(s.get("progress", 0.0)), int(s.get("troops", 0))])
		elif int(s.get("troops", 0)) <= 0 or int(s.get("supply", 0)) <= 0 or int(s.get("rounds", 0)) >= 12:
			var c2 := corps_by_id(int(s.get("corps_id", -1)))
			if not c2.is_empty():
				c2["location"] = str(s.get("source", c2.get("location", "")))
				c2["troops"] = int(s.get("troops", 0))
				c2["supply"] = 40
				c2["moves_left"] = 1
				c2["siege_target"] = ""
			sieges.erase(target)
			reports.append("「撤」%s 围城撤退（%s）" % [str(t.get("name", target)), "粮尽" if int(s.get("supply", 0)) <= 0 else "兵疲"])
		else:
			reports.append("「围」%s 第%d回合：城防 %.0f%% · 攻损%d 守损%d · 补给%d" % [
				str(t.get("name", target)), int(s.get("rounds", 0)), float(s.get("progress", 0.0)),
				atk_loss, def_loss, int(s.get("supply", 0))])
	return reports


## 强攻：HOI4 式「立即突击」——城防进度大增，但攻守伤亡都数倍于围困
func assault_siege(pid: String) -> Dictionary:
	if not sieges.has(pid):
		return {"ok": false, "msg": "此城未在围城"}
	var s: Dictionary = sieges[pid]
	if str(s.get("attacker", "")) != player:
		return {"ok": false, "msg": "只能指挥我方围城"}
	var t := _province(pid)
	if t.is_empty() or str(t.get("owner", "")) == str(s.get("attacker", "")):
		return {"ok": false, "msg": "此城已易主"}
	var troops := int(s.get("troops", 0))
	if troops <= 100:
		return {"ok": false, "msg": "围城兵力不足百，不可强攻"}
	var d := army_at(pid)
	var supplied := _has_supply_line(str(s.get("attacker", "")), pid)
	var au := unit_data(str(s.get("unit", "")))
	var du := unit_data(str(d.get("unit", unit_for_nation(str(t.get("owner", ""))))))
	var atk_power := float(troops) * (float(au.get("attack", 5)) / 10.0) * (0.9 + rng.randf() * 0.2) * general_bonus(str(s.get("general", ""))) * clampf(float(s.get("supply", 100)) / 100.0, 0.3, 1.0) * float(s.get("coord", 1.0))
	var def_power := float(d.get("troops", 0)) * (float(du.get("defense", 5)) / 10.0) * _terrain_mult(pid) * (1.3 if bool(t.get("cap", false)) else 1.0) * (0.9 + rng.randf() * 0.2) * general_bonus(str(d.get("general", ""))) * 1.15
	if statecraft != null:
		var wm := statecraft.mods()
		if str(s.get("attacker", "")) == player:
			atk_power *= float(wm.get("attack", 1.0)) * float(wm.get("siege", 1.0))
		if str(t.get("owner", "")) == player:
			def_power *= float(wm.get("defense", 1.0))
	var ratio := atk_power / maxf(1.0, def_power)
	var atk_loss := int(round(float(troops) * clampf(def_power / maxf(1.0, atk_power), 0.0, 1.0) * 0.30))
	var def_loss := int(round(float(d.get("troops", 0)) * clampf(atk_power / maxf(1.0, def_power), 0.0, 1.0) * 0.46))
	s["troops"] = maxi(0, troops - atk_loss)
	d["troops"] = maxi(0, int(d.get("troops", 0)) - def_loss)
	if not supplied:
		s["supply"] = maxi(0, int(s.get("supply", 100)) - 12)
	s["progress"] = clampf(float(s.get("progress", 0.0)) + clampf(ratio, 0.4, 2.5) * 16.0 * (1.15 if str(au.get("unit_class", "")) == "工兵" else 1.0), 0.0, 100.0)
	var fell := false
	if int(d.get("troops", 0)) <= 60 or float(s.get("progress", 0.0)) >= float(s.get("wall", 100.0)):
		fell = true
		t["owner"] = str(s.get("attacker", ""))
		var b := army_at(pid)
		b["troops"] = int(s.get("troops", 0))
		b["unit"] = str(s.get("unit", ""))
		b["general"] = str(s.get("general", ""))
		if str(b["general"]) != "":
			general_loc[str(b["general"])] = pid
			general_moves[str(b["general"])] = 0
		var c := corps_by_id(int(s.get("corps_id", -1)))
		if not c.is_empty():
			corps.erase(c)
		sieges.erase(pid)
		return {"ok": true, "win": true, "msg": "「破」强攻克城！%s 陷落，%d 兵破城而入（攻损%d 守损%d）" % [str(t.get("name", pid)), int(s.get("troops", 0)), atk_loss, def_loss]}
	var c2 := corps_by_id(int(s.get("corps_id", -1)))
	if int(s.get("troops", 0)) <= 0:
		if not c2.is_empty():
			c2["location"] = str(s.get("source", c2.get("location", "")))
			c2["troops"] = 0
			c2["siege_target"] = ""
		sieges.erase(pid)
		return {"ok": true, "win": false, "msg": "强攻受挫：%s 守军岿然不动，攻方折损殆尽（守损%d）" % [str(t.get("name", pid)), def_loss]}
	return {"ok": true, "win": false, "msg": "强攻 %s：城防 %.0f%%（+%.0f）· 攻损%d 守损%d" % [str(t.get("name", pid)), float(s.get("progress", 0.0)), clampf(ratio, 0.4, 2.5) * 16.0, atk_loss, def_loss]}


func _route_to_target(from_pid: String, target_pid: String, owner: String) -> Array:
	var start := from_pid
	var q: Array = [start]
	var prev := {start: ""}
	while not q.is_empty():
		var cur: String = str(q.pop_front())
		if cur != start and _adjacent(cur, target_pid):
			var path: Array = [cur]
			var p := cur
			while prev.get(p, "") != "":
				p = str(prev[p])
				path.push_front(p)
			return path
		for nxt in (_adj_map.get(cur, []) as Array):
			var npid := str(nxt)
			if prev.has(npid):
				continue
			var np := _province(npid)
			if np.is_empty():
				continue
			var ow := str(np.get("owner", ""))
			if ow != owner and ow != player:
				continue
			prev[npid] = cur
			q.append(npid)
	return []


func plan_allied_routes() -> Array:
	allied_plans.clear()
	var targets: Array = []
	for pid in sieges.keys():
		targets.append(str(pid))
	for t in player_visible_targets():
		if not targets.has(str(t)):
			targets.append(str(t))
	var used: Array = []
	for c in corps:
		# 只规划「盟军远征」军团；敌方 AI 围城军团不归盟军计划管辖
		if not bool(c.get("ai", false)) or not bool(c.get("expedition", false)):
			continue
		var owner := str(c.get("owner", ""))
		var best_target := ""
		var best_route: Array = []
		var best_len := 99999
		for t in targets:
			if used.has(str(t)):
				continue
			var route := _route_to_target(str(c.get("location", "")), str(t), owner)
			if route.is_empty():
				continue
			if route.size() < best_len:
				best_len = route.size()
				best_target = str(t)
				best_route = route
		if best_target != "":
			c["plan_target"] = best_target
			c["plan_route"] = best_route
			used.append(best_target)
			allied_plans.append({"corps": int(c.get("id", 0)), "owner": owner, "target": best_target, "route": best_route})
		else:
			c["plan_target"] = ""
			c["plan_route"] = []
	return allied_plans


func allied_ai_turn() -> Array:
	var reports: Array = []
	for c in corps.duplicate():
		# 只处理盟军远征军团（expedition）；敌方 AI 围城军团由 siege_tick 管理
		if not bool(c.get("ai", false)) or not bool(c.get("expedition", false)):
			continue
		c["turns_left"] = int(c.get("turns_left", 0)) - 1
		if int(c.get("turns_left", 0)) <= 0:
			corps.erase(c)
			reports.append("盟军 %s 军团撤离" % statecraft.nation_name(str(c.get("owner", ""))))
			continue
		# 多路协同路线：按计划向目标推进一格
		var route: Array = c.get("plan_route", [])
		if route.size() > 1 and str(route[0]) == str(c.get("location", "")):
			var nxt_pid := str(route[1])
			var nxt_p := _province(nxt_pid)
			if not nxt_p.is_empty() and str(nxt_p.get("owner", "")) == player:
				c["location"] = nxt_pid
				c["moves_left"] = 0
				route.pop_front()
				c["plan_route"] = route
				reports.append("盟军 %s 向 %s 推进" % [statecraft.nation_name(str(c.get("owner", ""))), str(_province(str(c.get("plan_target", ""))).get("name", ""))])
		# 优先加入玩家正在进行的围城
		var joined := false
		for target in sieges.keys():
			if _adjacent(str(c.get("location", "")), str(target)):
				var s: Dictionary = sieges[target]
				s["troops"] = int(s["troops"]) + int(c.get("troops", 0))
				s["flank"] = true
				corps.erase(c)
				reports.append("盟军 %s 从侧翼加入 %s 围城" % [statecraft.nation_name(str(c.get("owner", ""))), str(_province(str(target)).get("name", target))])
				joined = true
				break
		if joined:
			continue
		# 否则找相邻敌城自行围城（以玩家为受益方）
		var attacked := false
		for q in (_adj_map.get(str(c.get("location", "")), []) as Array):
			var qp := _province(str(q))
			if qp.is_empty() or str(qp.get("owner", "")) == player or str(qp.get("owner", "")) == str(c.get("owner", "")):
				continue
			var r := start_siege_from_corps(int(c.get("id", -1)), str(q), player, 1.0, true)
			if bool(r.get("ok", false)):
				if sieges.has(str(q)):
					sieges[str(q)]["flank"] = true
				reports.append("盟军 %s 包抄：%s" % [statecraft.nation_name(str(c.get("owner", ""))), str(r.get("msg", ""))])
				attacked = true
				break
		if attacked:
			continue
		# 协同目标：向目标方向移动一格（共享视野）
		var moved_this_step := false
		var coord_target := str(statecraft.coordination.get("target", ""))
		if coord_target != "" and str(statecraft.coordination.get("ally", "")) == str(c.get("owner", "")):
			var ct := _province(coord_target)
			var tc: Array = ct.get("centroid", [0.0, 0.0])
			var cc: Array = _province(str(c.get("location", ""))).get("centroid", [0.0, 0.0])
			var cur_d := absf(float(cc[0]) - float(tc[0])) + absf(float(cc[1]) - float(tc[1]))
			for q in (_adj_map.get(str(c.get("location", "")), []) as Array):
				var qp := _province(str(q))
				if qp.is_empty() or str(qp.get("owner", "")) != player:
					continue
				var qc: Array = qp.get("centroid", [0.0, 0.0])
				var nd := absf(float(qc[0]) - float(tc[0])) + absf(float(qc[1]) - float(tc[1]))
				if nd < cur_d:
					c["location"] = str(q)
					c["moves_left"] = 0
					moved_this_step = true
					break
		# 未参与协同行军时，才向我方都城方向移动一格（原实现会一回合连走两格）
		if not moved_this_step:
			var cap_pid := _capital_of(player)
			var cap_p := _province(cap_pid)
			var cap_c: Array = cap_p.get("centroid", [0.0, 0.0])
			var loc_c: Array = _province(str(c.get("location", ""))).get("centroid", [0.0, 0.0])
			var cur_cd := absf(float(loc_c[0]) - float(cap_c[0])) + absf(float(loc_c[1]) - float(cap_c[1]))
			for q in (_adj_map.get(str(c.get("location", "")), []) as Array):
				var qp := _province(str(q))
				if qp.is_empty() or str(qp.get("owner", "")) != player:
					continue
				var qc2: Array = qp.get("centroid", [0.0, 0.0])
				var nd2 := absf(float(qc2[0]) - float(cap_c[0])) + absf(float(qc2[1]) - float(cap_c[1]))
				if nd2 < cur_cd:
					c["location"] = str(q)
					c["moves_left"] = 0
					break
	return reports


func _terrain_mult(pid: String) -> float:
	var p := _province(pid)
	var terr := str(p.get("terrain", "平原"))
	if terr == "山地":
		return 1.25
	if terr == "水乡":
		return 1.15
	return 1.0


func counter_mult(attacker_unit: String, defender_unit: String, terrain: String) -> float:
	var au := unit_data(attacker_unit)
	var du := unit_data(defender_unit)
	var ac := str(au.get("category", ""))
	var dc := str(du.get("category", ""))
	var mult := 1.0
	# 八大类克制（新）
	mult *= class_counter(str(au.get("unit_class", "")), str(du.get("unit_class", "")), terrain)
	if ac == "水战":
		return (1.30 if terrain == "水乡" else 0.55) * mult
	if ac == "骑战" and (dc == "远程" or dc == "辎重·杂役"):
		return 1.20 * mult
	if ac == "远程" and (dc == "步战" or dc == "步战·精锐" or dc == "步战·敢死"):
		return 1.15 * mult
	if ac == "车战" and dc == "步战":
		return (1.15 if terrain == "平原" else 0.85) * mult
	if ac == "车战" and dc == "骑战":
		return 0.85 * mult
	if ac == "步战·精锐" and dc == "车战":
		return 1.10 * mult
	if ac == "特种":
		return 1.10 * mult
	return mult


func formation_mult(formation: String) -> Dictionary:
	return FORMATIONS.get(formation, FORMATIONS["line"])


func attack(from_pid: String, to_pid: String, amount: int, formation := "line", coord_bonus := 1.0) -> Dictionary:
	var f := _province(from_pid)
	var t := _province(to_pid)
	if f.is_empty() or t.is_empty():
		return {"ok": false, "msg": "城邑不存在"}
	if str(f.get("owner", "")) != player:
		return {"ok": false, "msg": "只能从我方城邑出兵"}
	if str(t.get("owner", "")) == player:
		return {"ok": false, "msg": "目标已是我方城邑"}
	var route: Array = []
	var route_mult := 1.0
	if not _adjacent(from_pid, to_pid):
		route = _passage_route(from_pid, to_pid)
		if route.is_empty():
			return {"ok": false, "msg": "两城不相邻，且无借道之途"}
		route_mult = 0.90  # 远征借道，师老于途
	var a := army_at(from_pid)
	if amount < 100 or amount > int(a["troops"]):
		return {"ok": false, "msg": "出兵至少100，且不能超过驻军"}
	# 出兵校验通过后才背弃条约（避免兵力不足的无效点击也扣信誉/破盟）
	if statecraft != null and statecraft.is_allied(str(t.get("owner", ""))):
		statecraft.violate_treaty(str(t.get("owner", "")))
	elif statecraft != null and statecraft.has_truce(str(t.get("owner", ""))):
		statecraft.violate_treaty(str(t.get("owner", "")))
	var r := _battle(player, from_pid, to_pid, amount, formation, coord_bonus * route_mult)
	if bool(r.get("ok", false)) and bool(r.get("win", false)) and not route.is_empty():
		var mids: Array = []
		for i in range(1, route.size() - 1):
			var mid_ow := str(_province(str(route[i])).get("owner", ""))
			if mid_ow != player and not mids.has(mid_ow):
				mids.append(mid_ow)
		if statecraft != null and not mids.is_empty():
			var br: Dictionary = statecraft.passage_breach(mids)
			if bool(br.get("ok", false)):
				(r as Dictionary)["lines"] = (r.get("lines", []) as Array) + [str(br["msg"])]
				(r as Dictionary)["msg"] = str(r.get("msg", "")) + "\n" + str(br["msg"])
	if not route.is_empty():
		var hops: Array = []
		for pid2 in route:
			hops.append(str(_province(str(pid2)).get("name", pid2)))
		(r as Dictionary)["lines"] = ([("借道行军：" + " → ".join(hops))] as Array) + (r.get("lines", []) as Array)
	return r


func _adjacent(a: String, b: String) -> bool:
	var p := _province(a)
	var adj: Array = p.get("adj", [])
	# 数据邻接在 provinces_data.adj，Claus 由外部注入
	if adj.has(b):
		return true
	if _adj_map.has(a):
		return (_adj_map[a] as Array).has(b)
	return false


var _adj_map: Dictionary = {}


func set_adj(adj: Dictionary) -> void:
	_adj_map = adj


## 关塞通行：setup 时从城邑层提取（type 关塞/要塞 所在省）。
## 史料口径：函谷「东有肴、函之固」、制「岩邑也」——据守关塞者战力加成。
var pass_provs: Dictionary = {}


func _extract_pass_provs() -> void:
	pass_provs.clear()
	for p in provinces:
		var pid := str(p.get("id", ""))
		var names: Array = []
		var pname := str(p.get("name", ""))
		# 省名即关隘（武关、昭关…）；函谷等由数据 pass 标记
		if pname.ends_with("关") or bool(p.get("pass", false)):
			names.append(pname)
		for c in p.get("cities", []):
			if str(c.get("type", "")) in ["关塞", "要塞"]:
				names.append(str(c.get("name", "")))
		if not names.is_empty():
			pass_provs[pid] = names


## 关塞守势加成：目标是关塞 ×1.20；目标旁有守方控制的其他关塞 ×1.15
func pass_defense_mult(to_pid: String, defender: String) -> float:
	var mult := 1.0
	if pass_provs.has(to_pid):
		return 1.20
	for q in (_adj_map.get(to_pid, []) as Array):
		var qp := _province(str(q))
		if qp.is_empty() or str(qp.get("owner", "")) != defender:
			continue
		if pass_provs.has(str(q)):
			return 1.15
	return mult


## 借道路径：from→to 的最短路，中间省须为我方/盟友/已许借道国（≤4 步）
func _passage_route(from_pid: String, to_pid: String, max_len := 4) -> Array:
	var prev := {from_pid: ""}
	var q: Array = [from_pid]
	var depth := {from_pid: 0}
	while not q.is_empty():
		var cur := str(q.pop_front())
		if int(depth[cur]) >= max_len:
			continue
		for nxt in (_adj_map.get(cur, []) as Array):
			var npid := str(nxt)
			if prev.has(npid):
				continue
			if npid == to_pid:
				# 回溯
				var path: Array = [npid]
				var c := cur
				while c != from_pid:
					path.push_front(c)
					c = str(prev[c])
				path.push_front(from_pid)
				return path
			var ow := str(_province(npid).get("owner", ""))
			var ok_owner := ow == player or statecraft.is_allied(ow) or statecraft.passages.has(ow)
			if not ok_owner:
				continue
			prev[npid] = cur
			depth[npid] = int(depth[cur]) + 1
			q.append(npid)
	return []


func _battle(attacker: String, from_pid: String, to_pid: String, send: int, formation := "line", coord_bonus := 1.0) -> Dictionary:
	var f := _province(from_pid)
	var t := _province(to_pid)
	var a := army_at(from_pid)
	var d := army_at(to_pid)
	var def_owner := str(t.get("owner", ""))  # 战前归属（战胜后 t.owner 会变）
	var au := unit_data(str(a.get("unit", unit_for_nation(attacker))))
	var du := unit_data(str(d.get("unit", unit_for_nation(str(t.get("owner", ""))))))
	var atk_troops := send + int(allied_at(from_pid).get("troops", 0))
	var def_troops := int(d.get("troops", 0))
	if def_troops <= 0:
		# 空城接管
		t["owner"] = attacker
		var b := army_at(to_pid)
		b["troops"] = atk_troops
		b["unit"] = str(a.get("unit", ""))
		b["general"] = str(a.get("general", ""))
		a["troops"] = int(a["troops"]) - send
		a["general"] = ""
		allied.erase(from_pid)
		var empty_line := "%s：%d 兵（%s）入空城 %s，兵不血刃" % [
			str(f.get("name", from_pid)), atk_troops, str(a.get("unit", "")), str(t.get("name", to_pid))]
		return {"ok": true, "win": true, "ratio": 999.0, "lines": [empty_line],
			"msg": "%s 空城归附，%d 兵进驻" % [str(t.get("name", to_pid)), atk_troops],
			"counter": 1.0, "formation": formation, "atk_unit": str(a.get("unit", "")),
			"def_unit": str(d.get("unit", "")), "terrain": str(t.get("terrain", "平原")),
			"attacker": attacker, "defender": def_owner, "atk_loss": 0, "def_loss": 0,
			"atk_troops": atk_troops, "def_troops": 0, "pass_mult": 1.0, "coord": coord_bonus}
	var atk_general := str(a.get("general", ""))
	var def_general := str(d.get("general", ""))
	var fm := formation_mult(formation)
	var counter := counter_mult(str(a.get("unit", "")), str(d.get("unit", "")), str(t.get("terrain", "平原")))
	var pm := pass_defense_mult(to_pid, str(t.get("owner", "")))
	var atk_power := float(atk_troops) * (float(au.get("attack", 5)) / 10.0) * (0.85 + rng.randf() * 0.30) * general_bonus(atk_general) * float(fm["atk"]) * counter * coord_bonus
	var def_power := float(def_troops) * (float(du.get("defense", 5)) / 10.0) * _terrain_mult(to_pid) * pm * (1.30 if bool(t.get("cap", false)) else 1.0) * (0.85 + rng.randf() * 0.30) * general_bonus(def_general) * float(fm["def"])
	# 国策树加成（玩家方）
	if statecraft != null:
		var wm := statecraft.mods()
		if attacker == player:
			atk_power *= float(wm.get("attack", 1.0))
		if def_owner == player:
			def_power *= float(wm.get("defense", 1.0))
	var ratio := atk_power / maxf(1.0, def_power)
	var win := ratio >= 1.0
	var atk_loss := int(round(float(atk_troops) * clampf(def_power / maxf(1.0, atk_power), 0.0, 1.0) * 0.38))
	var def_loss := int(round(float(def_troops) * clampf(atk_power / maxf(1.0, def_power), 0.0, 1.0) * 0.46))
	atk_loss = mini(atk_loss, atk_troops)
	def_loss = mini(def_loss, def_troops)
	var own_share := float(send) / maxf(1.0, float(atk_troops))
	var own_loss := int(round(float(atk_loss) * own_share))
	var allied_loss := atk_loss - own_loss
	var own_surv := maxi(0, send - own_loss)
	var allied_left := maxi(0, int(allied_at(from_pid).get("troops", 0)) - allied_loss)
	var allied_from := str(allied_at(from_pid).get("from", ""))
	a["troops"] = int(a["troops"]) - send + (own_surv if not win else 0)
	d["troops"] = maxi(0, def_troops - def_loss)
	var lines: Array = []
	lines.append("%s：%d 兵（%s）进攻 %s：%d 兵（%s）" % [
		str(f.get("name", from_pid)), atk_troops, str(a.get("unit", "")),
		str(t.get("name", to_pid)), def_troops, str(d.get("unit", ""))
	])
	lines.append("战力比 %.2f；攻损 %d，守损 %d" % [ratio, atk_loss, def_loss])
	if pm > 1.0:
		var pass_names: Array = pass_provs.get(to_pid, [])
		var pname := str(pass_names[0]) if not pass_names.is_empty() else "关塞"
		lines.append("【%s之固】守方据关 ×%.2f" % [pname, pm])
	if win:
		t["owner"] = attacker
		var b := army_at(to_pid)
		b["troops"] = own_surv
		b["unit"] = str(a.get("unit", ""))
		b["general"] = atk_general if own_surv > 0 else ""
		if atk_general != "" and own_surv > 0:
			general_loc[atk_general] = to_pid
			general_moves[atk_general] = 0
		a["general"] = ""
		allied.erase(from_pid)
		if allied_left > 0 and allied_from != "":
			add_allied(allied_from, to_pid, allied_left, 3)
		lines.append("城破：%s 归 %s，%d 兵进驻" % [str(t.get("name", to_pid)), str(statecraft.nation_name(attacker)), own_surv])
	else:
		if allied_left > 0:
			allied[from_pid]["troops"] = allied_left
		else:
			allied.erase(from_pid)
		lines.append("攻城失败，我军退回 %s" % str(f.get("name", from_pid)))
	return {"ok": true, "win": win, "ratio": ratio, "lines": lines, "msg": "\n".join(lines),
		"counter": counter, "formation": formation, "atk_unit": str(a.get("unit", "")),
		"def_unit": str(d.get("unit", "")), "terrain": str(t.get("terrain", "平原")),
		"attacker": attacker, "defender": def_owner, "atk_loss": atk_loss, "def_loss": def_loss,
		"atk_troops": atk_troops, "def_troops": def_troops, "coord": coord_bonus, "pass_mult": pm}


func tactical_roster(unit_name: String, troops: int) -> Array:
	var main_stats := unit_data(unit_name)
	var second := "车下属徒(春秋徒兵)"
	var third := "韩国强弩兵(弩兵)"
	if unit_name.contains("骑"):
		second = "胡服骑兵(赵骑射)"
	elif unit_name.contains("弩") or unit_name.contains("弓"):
		second = "韩国强弩兵(弩兵)"
	return [
		{"unit": unit_name, "stats": main_stats, "troops": int(round(troops * 0.55)), "role": "前军"},
		{"unit": second, "stats": unit_data(second), "troops": int(round(troops * 0.30)), "role": "左军"},
		{"unit": third, "stats": unit_data(third), "troops": int(round(troops * 0.15)), "role": "右军"}
	]


func apply_tactical_result(from_pid: String, to_pid: String, send: int, result: Dictionary) -> Dictionary:
	var f := _province(from_pid)
	var t := _province(to_pid)
	if f.is_empty() or t.is_empty():
		return {"ok": false, "msg": "城邑不存在"}
	var a := army_at(from_pid)
	var d := army_at(to_pid)
	a["troops"] = maxi(0, int(a["troops"]) - send)
	var atk_surv := int(result.get("atk_survivors", 0))
	var def_surv := int(result.get("def_survivors", 0))
	if bool(result.get("win", false)):
		t["owner"] = player
		var b := army_at(to_pid)
		var atk_gen := str(a.get("general", ""))
		b["troops"] = atk_surv
		b["unit"] = str(a.get("unit", ""))
		b["general"] = atk_gen
		a["general"] = ""
		if atk_gen != "":
			general_loc[atk_gen] = to_pid
			general_moves[atk_gen] = 0
		d["troops"] = 0
	else:
		a["troops"] = int(a["troops"]) + atk_surv
		d["troops"] = def_surv
	return {"ok": true, "win": bool(result.get("win", false)),
		"msg": "战术结算：%s\n%s" % [str(result.get("summary", "")), "城破" if bool(result.get("win", false)) else "撤退"]}


## AI 借道远征：若我许其假道，AI 可从本土经玩家省远征第三方
func _ai_passage_pick(nid: String) -> Dictionary:
	if not statecraft.passages_to.has(nid):
		return {}
	for p in provinces:
		var pid := str(p.get("id", ""))
		if str(p.get("owner", "")) != nid:
			continue
		var atk_t := int(army_at(pid).get("troops", 0))
		if atk_t < 600:
			continue
		for q in (_adj_map.get(pid, []) as Array):
			var qp := _province(str(q))
			if qp.is_empty() or str(qp.get("owner", "")) == nid:
				continue
			# 二跳目标：q 属玩家省 → 其邻接的第三方省
			if str(qp.get("owner", "")) != player:
				continue
			for r in (_adj_map.get(str(q), []) as Array):
				var rp := _province(str(r))
				if rp.is_empty() or str(rp.get("owner", "")) == nid or str(rp.get("owner", "")) == player:
					continue
				var def_t := int(army_at(str(r)).get("troops", 0))
				if float(atk_t) / maxf(1.0, float(def_t)) >= 1.6:
					return {"from": pid, "via": str(q), "to": str(r), "troops": int(atk_t * 0.6)}
	return {}


func ai_turn(turn: int) -> Array:
	var reports: Array = []
	if statecraft == null:
		return reports
	for nid in statecraft.nations.keys():
		if nid == player or statecraft.province_count(nid) <= 0:
			continue
		var cap_pid := _capital_of(nid)
		if cap_pid == "":
			continue
		# AI 征兵：每回合补 120，资源够则 240
		var u := unit_for_nation(nid)
		var ud := unit_data(u)
		var cg := int(ud.get("cost_money", 5)) * 12
		var cf := int(ud.get("cost_grain", 5)) * 8
		var ag := float(statecraft.ai_gold.get(nid, 0.0))
		var af := float(statecraft.ai_food.get(nid, 0.0))
		if ag >= cg and af >= cf:
			statecraft.ai_gold[nid] = ag - cg
			statecraft.ai_food[nid] = af - cf
			var a := army_at(cap_pid)
			a["troops"] = int(a["troops"]) + 180
		# AI 进攻：第5回合后，强于相邻玩家城 1.35 倍时 14% 概率（同盟/互不侵犯期间不进攻）
		if turn >= 5 and _ai_can_attack_player(str(nid)) and rng.randf() < 0.14:
			var best_from := ""
			var best_to := ""
			var best_ratio := 0.0
			for p in provinces:
				if str(p.get("owner", "")) != nid:
					continue
				var pid := str(p.get("id", ""))
				var atk_t := int(army_at(pid).get("troops", 0))
				if atk_t < 400:
					continue
				for q in (_adj_map.get(pid, []) as Array):
					var qp := _province(str(q))
					if qp.is_empty() or str(qp.get("owner", "")) != player:
						continue
					var def_t := int(army_at(str(q)).get("troops", 0))
					var rr := float(atk_t) / maxf(1.0, float(def_t))
					if rr > best_ratio:
						best_ratio = rr
						best_from = pid
						best_to = str(q)
			if best_from != "" and best_ratio >= 1.35:
				var send := int(int(army_at(best_from).get("troops", 0)) * 0.55)
				var src_army := army_at(best_from)
				src_army["troops"] = int(src_army["troops"]) - send
				var ai_gen := str(src_army.get("general", ""))
				var c := spawn_corps(nid, best_from, send, str(src_army.get("unit", unit_for_nation(nid))), ai_gen, true, 0)
				if ai_gen != "":
					src_army["general"] = ""  # 主将随军，避免都城与远征军团重复加成
				c["moves_left"] = 0
				corps.append(c)
				var r := start_siege_from_corps(int(c["id"]), best_to, nid, 1.0, true)
				if bool(r.get("ok", false)):
					reports.append("斗 %s 出兵：%s" % [statecraft.nation_name(nid), str(r.get("msg", ""))])
				else:
					# 出兵失败（如目标已在围城中）：撤销空壳军团并归还主将，避免残留永久孤立军团
					corps.erase(c)
					if ai_gen != "":
						src_army["general"] = ai_gen
		# 借道远征（第6回合后，12% 概率；受条约约束）
		elif turn >= 6 and _ai_can_attack_player(str(nid)) and rng.randf() < 0.12:
			var pk: Dictionary = _ai_passage_pick(nid)
			if not pk.is_empty():
				var send2 := int(pk["troops"])
				var via := str(pk["via"])
				var to2 := str(pk["to"])
				var from2 := str(pk["from"])
				var src2 := army_at(from2)
				src2["troops"] = int(src2["troops"]) - send2
				var atk_power := float(send2) * float(unit_data(str(src2.get("unit", unit_for_nation(nid)))).get("attack", 5)) / 10.0 * float(statecraft.ai_school_mods(str(nid)).get("attack", 1.0))
				var def_t := int(army_at(to2).get("troops", 0))
				var def_power := float(def_t) * float(unit_data(str(army_at(to2).get("unit", ""))).get("defense", 5)) / 10.0 * _terrain_mult(to2)
				if atk_power * 0.9 > def_power:
					# 简化结算：远征军直接进驻得城（借道行军的省战消耗省略为压制）
					var tp := _province(to2)
					var old_owner := str(tp.get("owner", ""))
					tp["owner"] = nid
					var nb := army_at(to2)
					nb["troops"] = send2
					nb["unit"] = str(src2.get("unit", unit_for_nation(nid)))
					nb["general"] = str(src2.get("general", ""))
					src2["general"] = ""
					var lost := int(round(float(send2) * 0.25))
					nb["troops"] = maxi(1, send2 - lost)
					# 假途灭虢镜像：AI 过境袭占后，玩家警觉
					statecraft.passages_to.erase(nid)
					statecraft.add_relation(nid, -20)
					statecraft.record_event(nid, "breach", -12.0, "假我道而袭其邻")
					statecraft.adjust_reputation(-6.0, "AI假道")
					reports.append("斗 %s 假道于秦，袭取 %s（自 %s 过境）——假途灭虢，秦当警之！" % [
						statecraft.nation_name(nid), str(tp.get("name", to2)), str(_province(via).get("name", via))])
				else:
					army_at(from2)["troops"] = int(army_at(from2).get("troops", 0)) + send2  # 未成，退兵
	return reports


func advance_turn(turn: int) -> Array:
	var reports: Array = []
	for nid in shared_vision.keys():
		shared_vision[nid] = int(shared_vision[nid]) - 1
		if int(shared_vision[nid]) <= 0:
			shared_vision.erase(nid)
	reports.append_array(siege_tick())
	plan_allied_routes()
	reports.append_array(allied_ai_turn())
	# 军团补给与行动力
	for c in corps.duplicate():
		if bool(c.get("ai", false)):
			continue
		var supply_owner := player
		if not _has_supply_line(supply_owner, str(c.get("location", ""))):
			c["supply"] = int(clampf(float(c.get("supply", 100)) - 18.0, 0.0, 100.0))
			if int(c["supply"]) <= 0:
				c["troops"] = int(round(float(c.get("troops", 0)) * 0.90))
		else:
			c["supply"] = int(clampf(float(c.get("supply", 100)) + 18.0, 0.0, 100.0))
		c["moves_left"] = 1
	# 武将每回合恢复 1 城移动力，赴任途中的武将推进 1 城
	for gname in player_generals():
		general_moves[str(gname)] = 1
	for gname in general_transit.keys():
		var tr: Dictionary = general_transit[gname]
		var path: Array = tr.get("path", [])
		var target := str(tr.get("target", ""))
		if path.is_empty():
			general_transit.erase(gname)
			continue
		var next_pid := str(path.pop_front())
		general_loc[str(gname)] = next_pid
		general_moves[str(gname)] = 0
		if path.is_empty() or next_pid == target:
			general_transit.erase(gname)
			var tp := _province(target)
			if not tp.is_empty() and str(tp.get("owner", "")) == player:
				army_at(target)["general"] = str(gname)
				reports.append("「任」武将 %s 抵达 %s 就任主将" % [str(gname), str(tp.get("name", target))])
	# AI 行动：征兵 + 新的多回合围城
	reports.append_array(ai_turn(turn))
	return reports
