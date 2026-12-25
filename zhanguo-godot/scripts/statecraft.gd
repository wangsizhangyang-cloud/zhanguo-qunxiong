class_name Statecraft
extends RefCounted

## 战国群雄 · 内政与外交（Godot 版）
## 法律 / 政策 / 民心 / 腐败 / 城邑开发 / 关系 / 条约 / 劝降 / 策反

# >>> statecraft_data (auto) >>>
const LAWS := {
	"shang_nong": {
		"id": "shang_nong",
		"name": "耕战之法",
		"school": "法家",
		"desc": "废井田、奖耕战，以农养战、以战劝农。粮食大增，征兵略廉，但民心偏紧。",
		"effects": {
			"food": 1.2,
			"gold": 1.1,
			"recruit": 0.9,
			"upkeep": 1.05,
			"stabilityTurn": -0.3,
			"corruptionTurn": 0.15
		},
		"cite": "《商君书·农战》“国之所以兴者，农战也。”"
	},
	"li_zhi": {
		"id": "li_zhi",
		"name": "礼乐教化",
		"school": "儒家",
		"desc": "以礼齐民、以德化俗。稳定与外交见长，征兵与军费略高。",
		"effects": {
			"gold": 1.05,
			"food": 1.05,
			"recruit": 1.05,
			"upkeep": 1.0,
			"stabilityTurn": 0.6,
			"corruptionTurn": -0.2,
			"diplomacy": 5
		},
		"cite": "《论语·为政》“道之以德，齐之以礼，有耻且格。”"
	},
	"wu_wei": {
		"id": "wu_wei",
		"name": "无为而治",
		"school": "道家",
		"desc": "清静省事，与民休息。金粮俱增、军费下降，但征兵稍慢。",
		"effects": {
			"gold": 1.15,
			"food": 1.1,
			"recruit": 1.08,
			"upkeep": 0.9,
			"stabilityTurn": 0.3,
			"corruptionTurn": 0.1
		},
		"cite": "《道德经》“道常无为而无不为。”"
	},
	"jie_yong": {
		"id": "jie_yong",
		"name": "节用尚贤",
		"school": "墨家",
		"desc": "去无用之费，尚贤使能。军费大减、粮食略增，征兵稍廉。",
		"effects": {
			"gold": 1.0,
			"food": 1.1,
			"recruit": 0.95,
			"upkeep": 0.85,
			"stabilityTurn": 0.2,
			"corruptionTurn": -0.1
		},
		"cite": "《墨子·节用》“去无用之务，行圣王之道，天下之大利也。”"
	},
	"jun_gong": {
		"id": "jun_gong",
		"name": "军功爵制",
		"school": "法家",
		"desc": "以首级授爵、以军功授田。征兵极廉，军费与民力压力大，外交偏硬。",
		"effects": {
			"gold": 0.95,
			"food": 1.0,
			"recruit": 0.8,
			"upkeep": 1.1,
			"stabilityTurn": -0.4,
			"diplomacy": -3
		},
		"cite": "《史记·商君列传》“有军功者，各以率受上爵。”"
	},
	"zong_heng": {
		"id": "zong_heng",
		"name": "纵横捭阖",
		"school": "纵横家",
		"desc": "以辞令与间谍立国。外交行动成功率大增，内政生产力平平。",
		"effects": {
			"gold": 1.0,
			"food": 1.0,
			"recruit": 1.0,
			"upkeep": 1.0,
			"diplomacy": 15,
			"stabilityTurn": -0.1
		},
		"cite": "《鬼谷子·捭阖》“捭阖者，道之大化，说之变也。”"
	}
}

const POLICIES := {
	"light_tax": {
		"id": "light_tax",
		"name": "轻徭薄赋",
		"cost": 80,
		"turns": 4,
		"desc": "减徭役、薄赋敛。粮食与民心上升，金收入略降。",
		"effects": {
			"food": 1.15,
			"gold": 0.9,
			"stabilityTurn": 0.8
		},
		"cite": "《论语·学而》“节用而爱人，使民以时。”"
	},
	"agriculture": {
		"id": "agriculture",
		"name": "重农抑商",
		"cost": 100,
		"turns": 5,
		"desc": "尽地力、禁游食。粮食大增，商税与民心略降。",
		"effects": {
			"food": 1.25,
			"gold": 0.9,
			"stabilityTurn": -0.2
		},
		"cite": "《商君书·农战》“国之所以兴者，农战也。”"
	},
	"recruit_sages": {
		"id": "recruit_sages",
		"name": "招贤纳士",
		"cost": 120,
		"turns": 4,
		"desc": "卑身厚币以招贤者。征兵略廉、外交加分。",
		"effects": {
			"recruit": 0.9,
			"diplomacy": 10,
			"stabilityTurn": 0.2
		},
		"cite": "《史记·燕召公世家》“卑身厚币以招贤者。”"
	},
	"anti_corruption": {
		"id": "anti_corruption",
		"name": "整肃吏治",
		"cost": 150,
		"turns": 3,
		"desc": "循名责实、严查贪墨。腐败大降、金收入上升。",
		"effects": {
			"gold": 1.1,
			"corruptionTurn": -3.0,
			"stabilityTurn": 0.3
		},
		"cite": "《韩非子·有度》“法不阿贵，绳不挠曲。”"
	},
	"war_reward": {
		"id": "war_reward",
		"name": "奖励军功",
		"cost": 120,
		"turns": 4,
		"desc": "重赏战功、宽征兵。征兵大廉，军费与民力压力上升。",
		"effects": {
			"recruit": 0.8,
			"upkeep": 1.1,
			"stabilityTurn": -0.4
		},
		"cite": "《商君书·农战》“国之所以兴者，农战也。”"
	},
	"rest": {
		"id": "rest",
		"name": "与民休息",
		"cost": 80,
		"turns": 3,
		"desc": "省刑薄敛、不夺农时。民心大升、军费下降。",
		"effects": {
			"food": 1.1,
			"upkeep": 0.9,
			"stabilityTurn": 1.0
		},
		"cite": "《道德经》“道常无为而无不为。”"
	},
	"irrigation": {
		"id": "irrigation",
		"name": "修渠垦荒",
		"cost": 200,
		"turns": 6,
		"desc": "引水溉田、开垦荒地。粮食与金收入俱增。",
		"effects": {
			"food": 1.2,
			"gold": 1.05,
			"stabilityTurn": 0.2
		},
		"cite": "《史记·河渠书》“西门豹引漳水溉邺，以富魏之河内。”"
	},
	"commerce": {
		"id": "commerce",
		"name": "通商宽农",
		"cost": 150,
		"turns": 5,
		"desc": "开关梁、弛山泽之禁。金收入大增、粮食略增。",
		"effects": {
			"gold": 1.2,
			"food": 1.05,
			"stabilityTurn": 0.1
		},
		"cite": "《史记·货殖列传》“待农而食之，虞而出之，工而成之，商而通之。”"
	},
	"marriage_policy": {
		"id": "marriage_policy",
		"name": "联姻结好",
		"cost": 100,
		"turns": 4,
		"desc": "以婚姻结诸侯。外交成功率上升，民心略安。",
		"effects": {
			"diplomacy": 15,
			"stabilityTurn": 0.2
		},
		"cite": "《史记·张仪列传》“秦楚娶妇嫁女，长为兄弟之国。”"
	},
	"espionage": {
		"id": "espionage",
		"name": "刺探敌情",
		"cost": 120,
		"turns": 3,
		"desc": "遣间入敌，离间其君臣。策反与离间成功率上升。",
		"effects": {
			"diplomacy": 5,
			"corruptionTurn": 0.1,
			"espionage": 1
		},
		"cite": "《孙子兵法·用间》“先知者，必取于人，知敌之情者也。”"
	}
}

const DEFAULT_LAW := {
	"QIN": "shang_nong",
	"ZHAO": "jun_gong",
	"QI": "wu_wei",
	"CHU": "wu_wei",
	"WEI": "li_zhi",
	"HAN": "shang_nong",
	"YAN": "jie_yong",
	"ZHOU": "li_zhi",
	"YUE": "wu_wei",
	"SONG": "li_zhi",
	"LU": "li_zhi",
	"W": "li_zhi",
	"ZS": "jie_yong"
}

const START_REALM := {
	"QIN": {
		"stability": 58,
		"corruption": 8
	},
	"ZHAO": {
		"stability": 55,
		"corruption": 10
	},
	"QI": {
		"stability": 60,
		"corruption": 8
	},
	"CHU": {
		"stability": 52,
		"corruption": 12
	},
	"WEI": {
		"stability": 50,
		"corruption": 14
	},
	"HAN": {
		"stability": 48,
		"corruption": 16
	},
	"YAN": {
		"stability": 55,
		"corruption": 10
	},
	"ZHOU": {
		"stability": 48,
		"corruption": 14
	},
	"YUE": {
		"stability": 50,
		"corruption": 12
	},
	"SONG": {
		"stability": 46,
		"corruption": 16
	},
	"LU": {
		"stability": 48,
		"corruption": 14
	},
	"W": {
		"stability": 45,
		"corruption": 16
	},
	"ZS": {
		"stability": 44,
		"corruption": 18
	}
}

const REL0 := {
	"QIN|ZHAO": -25,
	"QIN|CHU": -20,
	"QIN|WEI": -15,
	"QIN|HAN": -20,
	"QIN|QI": -10,
	"QIN|YAN": -10,
	"ZHAO|QI": -10,
	"ZHAO|YAN": 10,
	"ZHAO|WEI": -10,
	"ZHAO|HAN": 5,
	"ZHAO|CHU": -5,
	"CHU|QI": 0,
	"CHU|WEI": -5,
	"CHU|HAN": -5,
	"CHU|YAN": 0,
	"WEI|HAN": -15,
	"WEI|QI": -5,
	"WEI|YAN": -5,
	"HAN|QI": -5,
	"HAN|YAN": 0,
	"QI|YAN": 0
}

const ACTION_COST := {
	"gift": 100,
	"marriage": 150,
	"tribute": 0,
	"surrender": 250,
	"defect_province": 180,
	"defect_general": 150,
	"sow": 80,
	"aid": 50,
	"alliance": 200,
	"truce": 100,
	"mediate": 120,
	"passage": 150
}
# <<< statecraft_data (auto) <<<

## 诸子百家：各国本土学派（[证] 历史依据；原属 FocusTree，移至此处供学派被动加成共用）
## 秦：商鞅变法/锐士军功/张仪连横；齐：稷下学宫（孟子儒、田骈道、邹衍阴阳）+司马穰苴兵；
## 楚：老庄道家；魏：西河学派（子夏儒、李悝法、吴起兵）；韩：申不害术法；赵：慎到法+武灵王兵；
## 燕：昭王筑台迎邹衍阴阳；越：范蠡计然兵；吴：孙武伍员兵；宋：惠施名家+庄子道；
## 鲁：孔孟儒；周：老子为周守藏室之史（道）；中山：无诸子记录。
const NATION_SCHOOLS := {
	"QIN": ["法家", "兵家", "纵横家"],
	"QI": ["儒家", "道家", "阴阳家", "兵家"],
	"CHU": ["道家"],
	"WEI": ["儒家", "法家", "兵家"],
	"HAN": ["法家"],
	"ZHAO": ["法家", "兵家"],
	"YAN": ["阴阳家"],
	"YUE": ["兵家"],
	"W": ["兵家"],
	"SONG": ["名家", "道家"],
	"LU": ["儒家"],
	"ZHOU": ["道家"],
	"ZS": [],
}

var player := "QIN"
var gold := 350.0
var food := 400.0
var stability := 58.0
var corruption := 8.0
var law := ""
var policies: Dictionary = {}
var last_law_turn := -99
var relations: Dictionary = {}
var treaties: Dictionary = {}
var marriages: Dictionary = {}
var dev: Dictionary = {}
var ai_gold: Dictionary = {}
var ai_food: Dictionary = {}
var ai_stability: Dictionary = {}
var ai_corruption: Dictionary = {}
var recruited_generals: Array = []
var proposal_queue: Array = []
var proposal_seq := 0
var coordination: Dictionary = {}
var reputation := 50.0
## 政点：HOI4 式政治点数，用于推行国策（FocusTree）
var pp := 30.0
## 国策树累计加成（由 main 注入 FocusTree.mods()）
var focus_mods: Dictionary = {}
var trust: Dictionary = {}
var memory: Dictionary = {}
var commitments: Dictionary = {}
var passages: Dictionary = {}  # 借道：nid -> 剩余回合
var passages_to: Dictionary = {}  # 我许给 AI 的借道：nid -> 剩余回合
var turn_no := 1
var nations: Dictionary = {}
var provinces: Array = []
var generals: Array = []
var officials: Array = []
var _official_by_name: Dictionary = {}
var _prov_by_id: Dictionary = {}          # pid -> 省字典（O(1) 查找）
var city_officials: Dictionary = {}       # pid -> 文官名（驻城治民创收）
var recruited_officials: Array = []       # 招揽/策反所得文官
var official_loc: Dictionary = {}         # 文官名 -> 当前所在城邑 pid（初始按历史驻地）
var official_moves: Dictionary = {}       # 文官名 -> 本回合剩余移动城数（每回合 1 城）
var official_transit: Dictionary = {}     # 文官名 -> {target: pid, path: [pid...]}


func setup(map_data: Dictionary, gens: Array, player_nation: String = "QIN", offs: Array = []) -> void:
	player = player_nation
	nations = map_data.get("nations", {})
	provinces = map_data.get("provinces", [])
	if map_data.has("adj"):
		_cached_adj = map_data.get("adj", {})
	generals = gens
	if not offs.is_empty():
		officials = offs
	elif officials.is_empty():
		var f := FileAccess.open("res://data/officials.json", FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Array:
				officials = parsed
	_official_by_name.clear()
	for o in officials:
		_official_by_name[str(o.get("name", ""))] = o
	_prov_by_id.clear()
	for p in provinces:
		_prov_by_id[str(p.get("id", ""))] = p
	gold = 350.0
	food = 400.0
	law = ""
	policies.clear()
	last_law_turn = -99
	relations.clear()
	treaties.clear()
	marriages.clear()
	dev.clear()
	ai_gold.clear()
	ai_food.clear()
	ai_stability.clear()
	ai_corruption.clear()
	recruited_generals.clear()
	recruited_officials.clear()
	city_officials.clear()
	official_loc.clear()
	official_moves.clear()
	official_transit.clear()
	proposal_queue.clear()
	proposal_seq = 0
	coordination.clear()
	reputation = 50.0
	trust.clear()
	memory.clear()
	commitments.clear()
	passages.clear()
	passages_to.clear()
	for p in provinces:
		dev[str(p.get("id", ""))] = 0
	for nid in nations.keys():
		ai_gold[nid] = 300.0
		ai_food[nid] = 320.0
		trust[nid] = 0
		var st: Dictionary = START_REALM.get(nid, {"stability": 50.0, "corruption": 12.0})
		ai_stability[nid] = float(st["stability"])
		ai_corruption[nid] = float(st["corruption"])
	for k in REL0.keys():
		relations[k] = int(REL0[k])
	stability = float(START_REALM.get(player, {"stability": 58.0})["stability"])
	corruption = float(START_REALM.get(player, {"corruption": 8.0})["corruption"])
	_init_official_locations()


func nation_name(nid: String) -> String:
	return str(nations.get(nid, {}).get("name", nid))


func is_player(nid: String) -> bool:
	return nid == player


func player_provinces() -> Array:
	var out: Array = []
	for p in provinces:
		if str(p.get("owner", "")) == player:
			out.append(p)
	return out


func province_count(nid: String) -> int:
	var n := 0
	for p in provinces:
		if str(p.get("owner", "")) == nid:
			n += 1
	return n


func relation_key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


func get_relation(nid: String) -> int:
	var k := relation_key(player, nid)
	return int(relations.get(k, 0))


func add_relation(nid: String, d: int) -> void:
	var k := relation_key(player, nid)
	relations[k] = clampi(int(relations.get(k, 0)) + d, -100, 100)


func get_trust(nid: String) -> float:
	return float(trust.get(nid, 0.0))


## 任意两国关系（对称键）
func get_relation_pair(a: String, b: String) -> int:
	return int(relations.get(relation_key(a, b), 0))


func add_relation_pair(a: String, b: String, d: int) -> void:
	var k := relation_key(a, b)
	relations[k] = clampi(int(relations.get(k, 0)) + d, -100, 100)


## AI 回应我方还价：接受则按条款兑现，拒绝则关系 -5（可能再提反提案）
func _ai_answer_counter(p: Dictionary, warfare = null) -> String:
	var nid := str(p.get("from", ""))
	var typ := str(p.get("type", ""))
	var rel := get_relation(nid)
	var chance := clampf(0.40 + rel / 250.0 + get_trust(nid) / 250.0 + (reputation - 50.0) / 400.0, 0.2, 0.9)
	var terms: Dictionary = p.get("terms", {})
	if randf() < chance:
		match typ:
			"alliance":
				set_treaty("ally", nid, 10)
				add_commitment(nid, "ally", 10)
				add_relation(nid, 8)
				if warfare != null:
					warfare.cancel_sieges_by(nid)
				var ag := mini(int(terms.get("gold", 0)), int(float(ai_gold.get(nid, 0.0))))
				ai_gold[nid] = maxf(0.0, float(ai_gold.get(nid, 0.0)) - ag)
				gold += ag
				return "%s 接受我方还价：结盟 10 回合%s" % [nation_name(nid), ("，助金 %d 入账" % ag) if ag > 0 else ""]
			"truce":
				set_treaty("truce", nid, 10)
				add_commitment(nid, "truce", 10)
				add_relation(nid, 5)
				if warfare != null:
					warfare.cancel_sieges_by(nid)
				return "%s 接受我方还价：互不侵犯 10 回合" % nation_name(nid)
			"tribute":
				var t := int(terms.get("turns", 3))
				add_commitment(nid, "tribute", t, {"gold": int(terms.get("gold", 0)), "food": int(terms.get("food", 0))})
				return "%s 接受我方还价：岁贡金 %d、粮 %d（%d 回合）" % [
					nation_name(nid), int(terms.get("gold", 0)), int(terms.get("food", 0)), t]
			"pass":
				# 我方还价：借道金加倍；接受则付金并许其假道 6 回合
				var pg := int(terms.get("gold", 0))
				var paid := mini(pg, int(float(ai_gold.get(nid, 0.0))))
				ai_gold[nid] = maxf(0.0, float(ai_gold.get(nid, 0.0)) - paid)
				gold += paid
				passages_to[nid] = 6
				add_relation(nid, 5)
				record_event(nid, "passage", 3.0, "许其假道（6回合）")
				return "%s 接受我方还价：许其假道 6 回合，得金 %d" % [nation_name(nid), paid]
			"ally_coord":
				# 我方还价：协同再加援 200（合计 400 兵）；无 warfare 引用时仅结算协同状态
				var tgt := str(p.get("target", ""))
				set_coordination(nid, tgt, 3)
				if warfare != null:
					warfare.set_shared_vision(nid, 3)
					var cap := _capital_of(player)
					if cap != "":
						warfare.add_allied(nid, cap, 400, 5)
				return "%s 接受我方还价：协同 %s 3 回合，盟军增援 400 兵" % [
					nation_name(nid), str(_province(tgt).get("name", tgt))]
			_:
				add_relation(nid, 5)
				return "%s 接受我方还价" % nation_name(nid)
	add_relation(nid, -5)
	var back := make_counter(p)
	var out := "%s 拒绝我方还价，关系 -5" % nation_name(nid)
	if not back.is_empty():
		out += "；" + str(back.get("text", ""))
	return out


func adjust_reputation(delta: float, reason: String) -> void:
	reputation = clampf(reputation + delta, 0.0, 100.0)
	# 声誉传播：列国对秦的信任随全局信誉小幅变化
	for nid in trust.keys():
		trust[nid] = clampf(float(trust[nid]) + delta * 0.15, -100.0, 100.0)
	if absf(delta) >= 5.0:
		for nid in memory.keys():
			record_event(str(nid), "reputation", delta * 0.05, "闻秦%s" % reason)


func breach_commitment(nid: String, kind: String, reason: String) -> Dictionary:
	if not commitments.has(nid):
		return {"ok": false, "msg": "无承诺"}
	var kept: Array = []
	var found := false
	for c in commitments[nid]:
		if str(c.get("kind", "")) == kind:
			found = true
		else:
			kept.append(c)
	if not found:
		return {"ok": false, "msg": "无此承诺"}
	commitments[nid] = kept
	adjust_reputation(-12.0, "违约")
	record_event(nid, "breach", -20.0, reason)
	return {"ok": true, "msg": "违背对 %s 的%s：信誉 -12" % [nation_name(nid), kind]}


func record_event(nid: String, kind: String, weight: float, text: String) -> void:
	if not memory.has(nid):
		memory[nid] = []
	var arr: Array = memory[nid]
	arr.append({"turn": turn_no, "kind": kind, "weight": weight, "text": text})
	if arr.size() > 6:
		arr.pop_front()
	memory[nid] = arr
	trust[nid] = clampf(float(trust.get(nid, 0.0)) + weight, -100.0, 100.0)


func memory_summary(nid: String) -> String:
	if not memory.has(nid) or (memory[nid] as Array).is_empty():
		return "无"
	var arr: Array = memory[nid]
	var out: Array = []
	for i in range(maxi(0, arr.size() - 3), arr.size()):
		var e: Dictionary = arr[i]
		out.append("前%d年 %s" % [int(e.get("turn", 0)), str(e.get("text", ""))])
	return "；".join(out)


func reputation_tier() -> Dictionary:
	if reputation >= 80.0:
		return {"name": "天下所信", "level": 4}
	if reputation >= 60.0:
		return {"name": "信义", "level": 3}
	if reputation >= 40.0:
		return {"name": "守常", "level": 2}
	if reputation >= 20.0:
		return {"name": "反复", "level": 1}
	return {"name": "无信", "level": 0}


func add_commitment(nid: String, kind: String, turns: int, terms := {}) -> void:
	if not commitments.has(nid):
		commitments[nid] = []
	(commitments[nid] as Array).append({"kind": kind, "turns": turns, "terms": terms})


func commitment_summary(nid: String) -> String:
	if not commitments.has(nid) or (commitments[nid] as Array).is_empty():
		return "无"
	var out: Array = []
	for c in commitments[nid]:
		var kind := str(c.get("kind", ""))
		var label := kind
		match kind:
			"ally": label = "同盟协防"
			"truce": label = "互不侵犯"
			"tribute": label = "岁贡"
			"coord": label = "协同作战"
		out.append("%s(%d回合)" % [label, int(c.get("turns", 0))])
	return "、".join(out)


func violate_treaty(nid: String) -> Dictionary:
	var broke := ""
	if is_allied(nid):
		broke = "同盟"
		treaties.erase("ally:%s:%s" % [player, nid])
		treaties.erase("ally:%s:%s" % [nid, player])
	elif has_truce(nid):
		broke = "互不侵犯"
		treaties.erase("truce:%s:%s" % [player, nid])
		treaties.erase("truce:%s:%s" % [nid, player])
	if broke == "":
		return {"ok": false, "msg": ""}
	var tier := reputation_tier()
	var penalty := 20.0 + float(tier["level"]) * 2.0
	adjust_reputation(-penalty, "背盟")
	record_event(nid, "betray", -30.0, "背弃%s" % broke)
	add_relation(nid, -25)
	if commitments.has(nid):
		var kept: Array = []
		for c in commitments[nid]:
			if str(c.get("kind", "")) not in ["ally", "truce"]:
				kept.append(c)
		commitments[nid] = kept
	return {"ok": true, "msg": "背弃与 %s 的%s：信誉 -%d，关系 -25" % [nation_name(nid), broke, int(penalty)]}


## 某条约剩余回合（取双向键中的有效值；无约返回 0）
func treaty_turns(kind: String, nid: String) -> int:
	var k1 := "%s:%s:%s" % [kind, player, nid]
	if treaties.has(k1):
		return int(treaties[k1].get("turns", 0))
	var k2 := "%s:%s:%s" % [kind, nid, player]
	if treaties.has(k2):
		return int(treaties[k2].get("turns", 0))
	return 0


## 灭国/举国归附后的外交状态清理（条约、承诺、借道、协同）
func cleanup_annexed_nation(nid: String) -> void:
	for kind in ["ally", "truce"]:
		treaties.erase("%s:%s:%s" % [kind, player, nid])
		treaties.erase("%s:%s:%s" % [kind, nid, player])
	commitments.erase(nid)
	passages.erase(nid)
	passages_to.erase(nid)
	if str(coordination.get("ally", "")) == nid:
		coordination.clear()


func has_treaty(kind: String, nid: String) -> bool:
	return treaties.has("%s:%s:%s" % [kind, player, nid]) or treaties.has("%s:%s:%s" % [kind, nid, player])


func is_allied(nid: String) -> bool:
	return has_treaty("ally", nid)


func has_truce(nid: String) -> bool:
	return has_treaty("truce", nid)


func set_treaty(kind: String, nid: String, turns: int) -> void:
	treaties["%s:%s:%s" % [kind, player, nid]] = {"turns": turns}


func _law_effects() -> Dictionary:
	if law == "" or not LAWS.has(law):
		return {}
	return LAWS[law].get("effects", {})


func _apply_effect(m: Dictionary, e: Dictionary) -> void:
	if e.has("gold"):
		m["gold"] = float(m["gold"]) * float(e["gold"])
	if e.has("food"):
		m["food"] = float(m["food"]) * float(e["food"])
	if e.has("upkeep"):
		m["upkeep"] = float(m["upkeep"]) * float(e["upkeep"])
	if e.has("recruit"):
		m["recruit"] = float(m["recruit"]) * float(e["recruit"])
	if e.has("diplomacy"):
		m["diplomacy"] = float(m["diplomacy"]) + float(e["diplomacy"])
	if e.has("stabilityTurn"):
		m["stabilityTurn"] = float(m["stabilityTurn"]) + float(e["stabilityTurn"])
	if e.has("corruptionTurn"):
		m["corruptionTurn"] = float(m["corruptionTurn"]) + float(e["corruptionTurn"])
	if e.has("espionage"):
		m["espionage"] = float(m["espionage"]) + float(e["espionage"])
	# 国策树扩展键
	if e.has("attack"):
		m["attack"] = float(m["attack"]) * float(e["attack"])
	if e.has("defense"):
		m["defense"] = float(m["defense"]) * float(e["defense"])
	if e.has("siege"):
		m["siege"] = float(m["siege"]) * float(e["siege"])
	if e.has("ppTurn"):
		m["ppTurn"] = float(m["ppTurn"]) + float(e["ppTurn"])


## AI 各国本土学派被动加成（与玩家国策树门槛同一套学派归属；AI 不推国策，改以被动折算）
## [证] 各国学派归属见 NATION_SCHOOLS；[设] 数值为游戏化折算：
##   法家=编户耕战 -> 金 +8%；农家=劝课农桑 -> 粮 +12%；兵家=缮甲厉兵 -> 攻方战力 +5%；
##   儒家=礼乐教化 -> 民心 +0.10/回合；道家=清静无为 -> 民心 +0.15/回合；
##   阴阳家=顺天应时 -> 民心 +0.10/回合；纵横家=游说诸侯 -> AI 提案倾向 +25%。
func ai_school_mods(nid: String) -> Dictionary:
	var m := {"gold": 1.0, "food": 1.0, "stabilityTurn": 0.0, "attack": 1.0, "proposal_bias": 1.0}
	for s in (NATION_SCHOOLS.get(nid, []) as Array):
		match str(s):
			"法家":
				m["gold"] = float(m["gold"]) * 1.08
			"农家":
				m["food"] = float(m["food"]) * 1.12
			"兵家":
				m["attack"] = float(m["attack"]) * 1.05
			"儒家":
				m["stabilityTurn"] = float(m["stabilityTurn"]) + 0.10
			"道家":
				m["stabilityTurn"] = float(m["stabilityTurn"]) + 0.15
			"阴阳家":
				m["stabilityTurn"] = float(m["stabilityTurn"]) + 0.10
			"纵横家":
				m["proposal_bias"] = float(m["proposal_bias"]) * 1.25
	return m


## AI 学派被动加成的简短说明（外交详情展示用）
func ai_school_bonus_text(nid: String) -> String:
	var m := ai_school_mods(nid)
	var parts: Array = []
	if float(m["gold"]) > 1.0:
		parts.append("金%s" % _pct(float(m["gold"])))
	if float(m["food"]) > 1.0:
		parts.append("粮%s" % _pct(float(m["food"])))
	if float(m["attack"]) > 1.0:
		parts.append("攻%s" % _pct(float(m["attack"])))
	if float(m["stabilityTurn"]) > 0.0:
		parts.append("民心%+.2f/回合" % float(m["stabilityTurn"]))
	if float(m["proposal_bias"]) > 1.0:
		parts.append("提案倾向%s" % _pct(float(m["proposal_bias"])))
	return "无" if parts.is_empty() else "、".join(parts)


func mods() -> Dictionary:
	var m := {"gold": 1.0, "food": 1.0, "upkeep": 1.0, "recruit": 1.0,
		"diplomacy": 0.0, "stabilityTurn": 0.0, "corruptionTurn": 0.0, "espionage": 0.0,
		"attack": 1.0, "defense": 1.0, "siege": 1.0, "ppTurn": 0.0}
	_apply_effect(m, _law_effects())
	for id in policies.keys():
		if POLICIES.has(id):
			_apply_effect(m, POLICIES[id].get("effects", {}))
	if not focus_mods.is_empty():
		_apply_effect(m, focus_mods)
	# 在任文官对国家政点与吏治的贡献（[证]《商君书·修权》「法者，国之权衡也」；[设] 在任文官每回合增政点、抑腐败）
	for pid in city_officials.keys():
		var p := _province(str(pid))
		if p.is_empty() or str(p.get("owner", "")) != player:
			continue
		var o := official_data(str(city_officials[pid]))
		if o.is_empty():
			continue
		m["ppTurn"] = float(m["ppTurn"]) + float(o.get("pp_gain", 0.3))
		if float(o.get("governance", 0.0)) >= 8.0:
			m["corruptionTurn"] = float(m["corruptionTurn"]) - 0.12
	var sf := 0.75 + clampf(stability, 0.0, 100.0) / 200.0
	var cf := maxf(0.55, 1.0 - clampf(corruption, 0.0, 100.0) / 200.0)
	m["gold"] = float(m["gold"]) * sf * cf
	m["food"] = float(m["food"]) * sf * cf
	m["diplomacy"] = float(m["diplomacy"]) + roundf((stability - 50.0) / 5.0)
	return m


func income() -> Dictionary:
	if provinces.is_empty():
		return {"gold": 0, "food": 0}
	var g := 0.0
	var f := 0.0
	for p in provinces:
		if str(p.get("owner", "")) != player:
			continue
		var pid := str(p.get("id", ""))
		var d := int(dev.get(pid, 0))
		var dm := 1.0 + d * 0.12
		var ob := city_official_bonus(pid)
		var prod: Dictionary = p.get("prod", {})
		var pg := float(prod.get("gold", 0)) * 1.8 * dm * float(ob["gold_mult"]) + float(ob["flat_gold"])
		var pf := float(prod.get("food", 0)) * 1.8 * dm * float(ob["food_mult"]) + float(ob["flat_food"])
		g += pg
		f += pf
	var m := mods()
	return {"gold": int(round(g * float(m["gold"]))), "food": int(round(f * float(m["food"])))}


## 判定人物是否为文官（文官只可治城创收，不可带兵；武将只可带兵，不可治城）
const PURE_CIVIL_IN_GENERALS := [
	"管仲", "百里奚", "由余", "蹇叔", "赵衰", "孙叔敖", "大夫种", "文种", "伯嚭",
	"商鞅", "孟尝君", "平原君", "春申君", "蔺相如", "楼缓", "李兑", "公子成", "张孟同",
	"子之", "将渠", "胡阳", "李由", "屠岸贾", "程婴", "公孙杵臼", "范增", "李同"
]


func is_official(person_name: String) -> bool:
	if person_name == "":
		return false
	if _official_by_name.has(person_name):
		return true
	return PURE_CIVIL_IN_GENERALS.has(person_name)


func official_data(oname: String) -> Dictionary:
	if _official_by_name.has(oname):
		return _official_by_name[oname]
	return {}


func _official_matches_nation(o: Dictionary, nid: String) -> bool:
	var nn := nation_name(nid)
	var st := str(o.get("state", ""))
	if st.contains(nn):
		return true
	if nid == "W" and st.contains("吴"):
		return true
	if nid == "HAN" and st.contains("郑"):
		return true
	return false


func _best_official_of(nid: String) -> String:
	var best := ""
	var best_ov := -1.0
	for o in officials:
		if not _official_matches_nation(o, nid):
			continue
		var ov := float(o.get("overall", 0.0))
		if ov > best_ov:
			best_ov = ov
			best = str(o.get("name", ""))
	return best


func player_officials() -> Array:
	var out: Array = []
	for o in officials:
		var oname := str(o.get("name", ""))
		if _official_matches_nation(o, player) and not out.has(oname):
			out.append(oname)
	for oname in recruited_officials:
		if _official_by_name.has(str(oname)) and not out.has(str(oname)):
			out.append(str(oname))
	for gname in recruited_generals:
		if _official_by_name.has(str(gname)) and not out.has(str(gname)):
			out.append(str(gname))
	return out


func assigned_officials_map() -> Dictionary:
	var m: Dictionary = {}
	for pid in city_officials.keys():
		var p := _province(str(pid))
		if p.is_empty() or str(p.get("owner", "")) != player:
			continue
		var oname := str(city_officials[pid])
		if oname != "":
			m[oname] = str(pid)
	return m


func _capital_of(nid: String) -> String:
	var fallback := ""
	for p in provinces:
		if str(p.get("owner", "")) == nid:
			if fallback == "":
				fallback = str(p.get("id", ""))
			if bool(p.get("cap", false)):
				return str(p.get("id", ""))
	return fallback


## 按历史初始驻地安放本国文官，并在其所在城邑自动就职（每城取评分最高者）
func _init_official_locations() -> void:
	official_loc.clear()
	official_moves.clear()
	official_transit.clear()
	city_officials.clear()
	var cap_pid := _capital_of(player)
	for oname in player_officials():
		var o := official_data(str(oname))
		var hp := str(o.get("home_prov", ""))
		var p_home := _province(hp)
		if hp != "" and not p_home.is_empty() and str(p_home.get("owner", "")) == player:
			official_loc[str(oname)] = hp
		else:
			official_loc[str(oname)] = cap_pid
		official_moves[str(oname)] = 1
	# 每座有文官驻留的我方城邑，默认由当地综合评分最高的文官就地治城
	for p in player_provinces():
		var pid := str(p.get("id", ""))
		var best_o := ""
		var best_ov := -1.0
		for oname in player_officials():
			if str(official_loc.get(str(oname), "")) != pid:
				continue
			var ov := float(official_data(str(oname)).get("overall", 0.0))
			if ov > best_ov:
				best_ov = ov
				best_o = str(oname)
		if best_o != "":
			city_officials[pid] = best_o


func official_location(oname: String) -> String:
	if official_loc.has(oname):
		return str(official_loc[oname])
	var o := official_data(oname)
	var hp := str(o.get("home_prov", ""))
	var p_home := _province(hp)
	var loc := hp if (hp != "" and not p_home.is_empty() and str(p_home.get("owner", "")) == player) else _capital_of(player)
	official_loc[oname] = loc
	if not official_moves.has(oname):
		official_moves[oname] = 1
	return loc


func official_transit_to(pid: String) -> Dictionary:
	for oname in official_transit.keys():
		var tr: Dictionary = official_transit[oname]
		if str(tr.get("target", "")) == pid:
			return {"name": str(oname), "loc": official_location(str(oname)), "eta": (tr.get("path", []) as Array).size()}
	return {}


## 城邑最短路（BFS，返回不含起点的途经城邑序列 [step1, ..., to_pid]；优先走我方/盟国/借道境，不通则走全局邻接）
func shortest_path(from_pid: String, to_pid: String) -> Array:
	if from_pid == "" or to_pid == "" or from_pid == to_pid:
		return []
	var adj := _adj_map()
	for friendly_only in [true, false]:
		var q: Array = [from_pid]
		var prev: Dictionary = {from_pid: ""}
		var found := false
		while not q.is_empty():
			var cur := str(q.pop_front())
			if cur == to_pid:
				found = true
				break
			for nxt in (adj.get(cur, []) as Array):
				var npid := str(nxt)
				if prev.has(npid):
					continue
				if friendly_only and npid != to_pid:
					var np := _province(npid)
					var ow := str(np.get("owner", ""))
					if ow != player and not is_allied(ow) and not passages.has(ow):
						continue
				prev[npid] = cur
				q.append(npid)
		if found:
			var path: Array = []
			var step := to_pid
			while step != "" and step != from_pid:
				path.push_front(step)
				step = str(prev.get(step, ""))
			return path
	return [to_pid]


func province_distance(from_pid: String, to_pid: String) -> int:
	return shortest_path(from_pid, to_pid).size()


func available_officials(pid: String) -> Array:
	var out: Array = []
	for oname in player_officials():
		out.append(oname)
	# 按距目标城距离升序、评分降序排列，方便玩家优先选就近文官
	out.sort_custom(func(a, b):
		var da := province_distance(official_location(str(a)), pid)
		var db := province_distance(official_location(str(b)), pid)
		if da != db:
			return da < db
		return float(official_data(str(a)).get("overall", 0.0)) > float(official_data(str(b)).get("overall", 0.0)))
	return out


func official_at(pid: String) -> String:
	var p := _province(pid)
	if p.is_empty() or str(p.get("owner", "")) != player:
		return ""
	return str(city_officials.get(pid, ""))


func city_official_bonus(pid: String) -> Dictionary:
	var oname := official_at(pid)
	if oname == "":
		return {"name": "", "gold_mult": 1.0, "food_mult": 1.0, "flat_gold": 0, "flat_food": 0, "gold_pct": 0, "food_pct": 0, "pp_gain": 0.0}
	var o := official_data(oname)
	if o.is_empty():
		return {"name": "", "gold_mult": 1.0, "food_mult": 1.0, "flat_gold": 0, "flat_food": 0, "gold_pct": 0, "food_pct": 0, "pp_gain": 0.0}
	var gp := int(o.get("gold_pct", 20))
	var fp := int(o.get("food_pct", 20))
	var fg := int(o.get("flat_gold", 2))
	var ff := int(o.get("flat_food", 2))
	var ppg := float(o.get("pp_gain", 0.3))
	return {
		"name": oname,
		"gold_mult": 1.0 + float(gp) / 100.0,
		"food_mult": 1.0 + float(fp) / 100.0,
		"flat_gold": fg,
		"flat_food": ff,
		"gold_pct": gp,
		"food_pct": fp,
		"pp_gain": ppg,
	}


func official_yield_text(oname: String) -> String:
	var o := official_data(oname)
	if o.is_empty():
		return ""
	return "金+%d%% 粮+%d%% 另+%d金+%d粮/回合 政+%.1f/回合" % [
		int(o.get("gold_pct", 20)), int(o.get("food_pct", 20)),
		int(o.get("flat_gold", 2)), int(o.get("flat_food", 2)),
		float(o.get("pp_gain", 0.3))
	]


## 任命/调派文官：每回合只能移动 1 座城！若在异城则按最短路逐回合赴任
func assign_official(pid: String, oname: String) -> Dictionary:
	var p := _province(pid)
	if p.is_empty() or str(p.get("owner", "")) != player:
		return {"ok": false, "msg": "只能为我方城邑任命文官"}
	if oname == "":
		city_officials.erase(pid)
		for k in official_transit.keys():
			if str(official_transit[k].get("target", "")) == pid:
				official_transit.erase(k)
		return {"ok": true, "msg": "已卸任 %s 守臣" % str(p.get("name", pid))}
	if not is_official(oname) or not _official_by_name.has(oname):
		return {"ok": false, "msg": "%s 为武将，不可治城，请任命文官" % oname}
	if not player_officials().has(oname):
		return {"ok": false, "msg": "%s 不在我方朝堂" % oname}
	# 卸去原城职务与旧行程
	for other_pid in city_officials.keys():
		if str(city_officials[other_pid]) == oname and str(other_pid) != pid:
			city_officials.erase(other_pid)
	official_transit.erase(oname)
	var cur_loc := official_location(oname)
	if not official_moves.has(oname):
		official_moves[oname] = 1
	if cur_loc == pid:
		city_officials[pid] = oname
		return {"ok": true, "in_transit": false, "loc": pid, "eta": 0,
			"msg": "任命文官 %s 就地治理 %s（%s）" % [oname, str(p.get("name", pid)), official_yield_text(oname)]}
	var path := shortest_path(cur_loc, pid)
	var start_name := str(_province(cur_loc).get("name", cur_loc))
	if int(official_moves.get(oname, 1)) > 0 and not path.is_empty():
		cur_loc = str(path.pop_front())
		official_loc[oname] = cur_loc
		official_moves[oname] = 0
	if cur_loc == pid:
		city_officials[pid] = oname
		return {"ok": true, "in_transit": false, "loc": pid, "eta": 0,
			"msg": "文官 %s 自 %s 行1城抵 %s 就任（%s）" % [oname, start_name, str(p.get("name", pid)), official_yield_text(oname)]}
	city_officials.erase(pid)
	official_transit[oname] = {"target": pid, "path": path}
	var cur_name := str(_province(cur_loc).get("name", cur_loc))
	return {"ok": true, "in_transit": true, "loc": cur_loc, "eta": path.size(),
		"msg": "文官 %s 自 %s 启程赴 %s（每回合行1城，现至 %s，尚需 %d 回合抵达就任）" % [
			oname, start_name, str(p.get("name", pid)), cur_name, path.size()]}


func nation_strength(nid: String) -> float:
	if nid == player:
		return gold + food + province_count(nid) * 45.0
	var g := float(ai_gold.get(nid, 0.0))
	var f := float(ai_food.get(nid, 0.0))
	return g + f + province_count(nid) * 90.0


func _can_pay(cost: int) -> bool:
	return gold >= float(cost)


func enact_law(id: String, turn: int = -1) -> Dictionary:
	if not LAWS.has(id):
		return {"ok": false, "msg": "未知法律"}
	if law == id:
		return {"ok": false, "msg": "此法已在施行"}
	var cost := 0 if law == "" else 150
	if law != "" and turn >= 0 and turn - last_law_turn < 5:
		return {"ok": false, "msg": "变法需缓，距上次立法不足5回合"}
	if cost > 0 and not _can_pay(cost):
		return {"ok": false, "msg": "变法需 %d 金" % cost}
	gold -= cost
	law = id
	if turn >= 0:
		last_law_turn = turn
	if cost > 0:
		stability = clampf(stability - 5.0, 0.0, 100.0)
	return {"ok": true, "msg": "颁布法律「%s」（%s）%s" % [LAWS[id]["name"], LAWS[id]["school"], ("，耗金%d" % cost) if cost > 0 else "，首法免费"]}


func can_change_law(turn: int) -> bool:
	return law == "" or turn - last_law_turn >= 5


func enact_policy(id: String) -> Dictionary:
	if not POLICIES.has(id):
		return {"ok": false, "msg": "未知政策"}
	if policies.has(id):
		return {"ok": false, "msg": "此政策已在施行"}
	if policies.size() >= 2:
		return {"ok": false, "msg": "同时最多施行两项政策"}
	var cost := int(POLICIES[id]["cost"])
	if not _can_pay(cost):
		return {"ok": false, "msg": "政策需 %d 金" % cost}
	gold -= cost
	policies[id] = {"left": int(POLICIES[id]["turns"])}
	return {"ok": true, "msg": "颁布政策「%s」（%d回合，耗金%d）" % [POLICIES[id]["name"], int(POLICIES[id]["turns"]), cost]}


func cancel_policy(id: String) -> Dictionary:
	if not policies.has(id):
		return {"ok": false, "msg": "政策未施行"}
	policies.erase(id)
	return {"ok": true, "msg": "提前废止「%s」" % str(POLICIES.get(id, {}).get("name", id))}


func develop(pid: String) -> Dictionary:
	var p := _province(pid)
	if p.is_empty():
		return {"ok": false, "msg": "城邑不存在"}
	if str(p.get("owner", "")) != player:
		return {"ok": false, "msg": "只能开发我方城邑"}
	var d := int(dev.get(pid, 0))
	if d >= 3:
		return {"ok": false, "msg": "此城开发已至上限"}
	var cg := 100 + d * 60
	var cf := 60 + d * 40
	if gold < cg or food < cf:
		return {"ok": false, "msg": "开发需金%d、粮%d" % [cg, cf]}
	gold -= cg
	food -= cf
	dev[pid] = d + 1
	return {"ok": true, "msg": "%s 开发至 Lv.%d（产出 +12%%）" % [str(p.get("name", pid)), d + 1]}


func _province(pid: String) -> Dictionary:
	return _prov_by_id.get(pid, {})


## 招揽客卿：重金聘他国游历之士（史实：商鞅、张仪、范雎皆以客卿入秦）
## 成功率随外交/民心/信誉；成功则入「招贤馆」（文官可治城创收，武将可带兵出征）
func recruit_keqing(exclude: Array = []) -> Dictionary:
	if gold < 300.0:
		return {"ok": false, "msg": "招揽客卿需金 300"}
	if pp < 15.0:
		return {"ok": false, "msg": "遣使访贤需政点 15"}
	var nn := str(nations.get(player, {}).get("name", player))
	var cands: Array = []
	for g in generals:
		var gname := str(g.get("name", ""))
		if exclude.has(gname) or recruited_generals.has(gname):
			continue
		var st := str(g.get("state", ""))
		if st.contains(nn) or not st.contains("→"):
			continue  # 只招「游历四方」之士（履历含改换门庭）
		cands.append(g)
	for o in officials:
		var oname := str(o.get("name", ""))
		if exclude.has(oname) or recruited_generals.has(oname) or recruited_officials.has(oname):
			continue
		var ost := str(o.get("state", ""))
		if ost.contains(nn) or not ost.contains("→"):
			continue
		cands.append(o)
	if cands.is_empty():
		return {"ok": false, "msg": "四方已无游历之士可招"}
	gold -= 300.0
	pp -= 15.0
	var chance := clampf(0.30 + stability / 220.0 + reputation / 280.0
		+ float(mods().get("diplomacy", 0.0)) * 0.008, 0.2, 0.9)
	var roll := randf()
	# 取三名候选中最优者作目标；失败则其转投他国（暂不追踪）
	cands.sort_custom(func(a, b): return float(a.get("overall", 0)) > float(b.get("overall", 0)))
	var pick = cands[randi() % mini(3, cands.size())]
	if roll < chance:
		var gname := str(pick.get("name", ""))
		recruited_generals.append(gname)
		var is_off := is_official(gname)
		if is_off and not recruited_officials.has(gname):
			recruited_officials.append(gname)
		var kind_tag := "文官·可治城" if is_off else "武将·可统兵"
		return {"ok": true, "msg": "客卿来投：[%s] %s（%s，评级 %s）已入招贤馆" % [
			kind_tag, gname, str(pick.get("role", "")), str(pick.get("grade", ""))]}
	return {"ok": false, "msg": "游士拜谢而去，未肯留下（成功率 %.0f%%）" % (chance * 100.0)}


func _adjacent_to(nid: String) -> bool:
	for p in provinces:
		if str(p.get("owner", "")) != player:
			continue
		var pid := str(p.get("id", ""))
		var adj: Dictionary = _adj_map()
		for q in adj.get(pid, []):
			var qp := _province(str(q))
			if not qp.is_empty() and str(qp.get("owner", "")) == nid:
				return true
	return false


var _cached_adj: Dictionary = {}


func _adj_map() -> Dictionary:
	if not _cached_adj.is_empty():
		return _cached_adj
	return {}


func set_adj(adj: Dictionary) -> void:
	_cached_adj = adj


func advance_turn(turn: int, warfare = null) -> Dictionary:
	turn_no = turn
	var inc := income()
	gold += float(inc["gold"])
	food += float(inc["food"])
	var m := mods()
	stability = clampf(stability + float(m["stabilityTurn"]), 0.0, 100.0)
	corruption = clampf(corruption + 0.3 + float(m["corruptionTurn"]), 0.0, 80.0)
	# 政点：基础 +2/回合，国策树可再增（HOI4 式政治点数）
	pp = clampf(pp + 2.0 + float(m.get("ppTurn", 0.0)), 0.0, 500.0)
	if food < 10.0:
		stability -= 4.0
	if stability > 75.0:
		stability -= 1.0
	if stability < 25.0:
		stability += 1.0
	stability = clampf(stability, 0.0, 100.0)
	var expired: Array = []
	for id in policies.keys():
		policies[id]["left"] = int(policies[id]["left"]) - 1
		if int(policies[id]["left"]) <= 0:
			expired.append(id)
	for id in expired:
		policies.erase(id)
	# AI 经济与民心（含本土学派被动加成，见 ai_school_mods）
	for nid in nations.keys():
		if nid == player:
			continue
		var c := province_count(nid)
		var sm := ai_school_mods(str(nid))
		ai_gold[nid] = float(ai_gold.get(nid, 0.0)) + c * 26.0 * float(sm["gold"])
		ai_food[nid] = float(ai_food.get(nid, 0.0)) + c * 30.0 * float(sm["food"])
		ai_stability[nid] = clampf(float(ai_stability.get(nid, 50.0)) + 0.25 + float(sm["stabilityTurn"]), 0.0, 100.0)
	# 条约倒计时
	for key in treaties.keys():
		treaties[key]["turns"] = int(treaties[key]["turns"]) - 1
		if int(treaties[key]["turns"]) <= 0:
			treaties.erase(key)
	if not coordination.is_empty():
		coordination["turns"] = int(coordination.get("turns", 0)) - 1
		if int(coordination["turns"]) <= 0:
			coordination.clear()
	# 借道倒计时
	var kept_p: Array = []
	for p_nid in passages.keys():
		passages[p_nid] = int(passages[p_nid]) - 1
		if int(passages[p_nid]) > 0:
			kept_p.append(p_nid)
	passages.clear()
	for p_nid in kept_p:
		passages[p_nid] = int(passages.get(p_nid, 0))
	var kept_pt: Array = []
	for pt_nid in passages_to.keys():
		passages_to[pt_nid] = int(passages_to[pt_nid]) - 1
		if int(passages_to[pt_nid]) > 0:
			kept_pt.append(pt_nid)
	passages_to.clear()
	for pt_nid in kept_pt:
		passages_to[pt_nid] = int(passages_to.get(pt_nid, 0))
	# 承诺链：岁贡履约、到期清理（先于本回合新提案答复，避免新签承诺当回合即被扣减）
	for nid in commitments.keys():
		var kept_c: Array = []
		for c in commitments[nid]:
			var kind := str(c.get("kind", ""))
			if kind == "tribute":
				var terms: Dictionary = c.get("terms", {})
				var tg := mini(int(terms.get("gold", 0)), int(float(ai_gold.get(nid, 0.0))))
				var tf := mini(int(terms.get("food", 0)), int(float(ai_food.get(nid, 0.0))))
				ai_gold[nid] = maxf(0.0, float(ai_gold.get(nid, 0.0)) - tg)
				ai_food[nid] = maxf(0.0, float(ai_food.get(nid, 0.0)) - tf)
				gold += tg
				food += tf
				if tg < int(terms.get("gold", 0)) or tf < int(terms.get("food", 0)):
					record_event(nid, "breach", -8.0, "岁贡不继")
					adjust_reputation(-3.0, "岁贡不继")
			c["turns"] = int(c.get("turns", 0)) - 1
			if int(c["turns"]) > 0:
				kept_c.append(c)
		commitments[nid] = kept_c
	# 提案队列：我方还价在回合末由 AI 答复（接受则立即兑现条款，且新条款本回合不再扣时）
	# 先清空原队列再遍历副本：拒绝时 make_counter 会向 proposal_queue 追加新反提案，
	# 避免边迭代边改原数组导致新反提案丢失或当回合被扣减回合数。
	var pending: Array = proposal_queue.duplicate()
	proposal_queue = []
	var kept: Array = []
	var replies: Array = []
	for p in pending:
		p["turns_left"] = int(p.get("turns_left", 3)) - 1
		if bool(p.get("player_counter", false)):
			replies.append(_ai_answer_counter(p, warfare))
			continue
		if int(p["turns_left"]) > 0:
			kept.append(p)
	var fresh: Array = proposal_queue.duplicate()
	proposal_queue = kept + fresh
	while proposal_queue.size() > 4:
		proposal_queue.pop_back()
	# 长期外交记忆：信任缓慢回归，记忆权重衰减
	for nid in trust.keys():
		var tv := float(trust[nid])
		if tv > 0.0:
			trust[nid] = maxf(0.0, tv - 0.5)
		elif tv < 0.0:
			trust[nid] = minf(0.0, tv + 0.5)
	for nid in memory.keys():
		var arr: Array = memory[nid]
		var kept_mem: Array = []
		for e in arr:
			e["weight"] = float(e.get("weight", 0.0)) * 0.92
			if absf(float(e["weight"])) >= 1.0:
				kept_mem.append(e)
		memory[nid] = kept_mem
	# 信誉过低时，盟友可能离散
	if reputation < 25.0:
		for nid in nations.keys():
			if nid == player or not is_allied(nid):
				continue
			if get_trust(nid) < 0.0 and randf() < 0.25:
				treaties.erase("ally:%s:%s" % [player, nid])
				treaties.erase("ally:%s:%s" % [nid, player])
				record_event(nid, "abandon", -10.0, "因秦失信而解盟")
	# 文官每回合恢复 1 城移动力，赴任途中的文官推进 1 城
	for oname in player_officials():
		official_moves[str(oname)] = 1
	var official_reports: Array = []
	for oname in official_transit.keys():
		var tr: Dictionary = official_transit[oname]
		var path: Array = tr.get("path", [])
		var target := str(tr.get("target", ""))
		if path.is_empty():
			official_transit.erase(oname)
			continue
		var next_pid := str(path.pop_front())
		official_loc[str(oname)] = next_pid
		official_moves[str(oname)] = 0
		if path.is_empty() or next_pid == target:
			official_transit.erase(oname)
			var tp := _province(target)
			if not tp.is_empty() and str(tp.get("owner", "")) == player:
				city_officials[target] = str(oname)
				official_reports.append("「任」文官 %s 抵达 %s 就任守臣（%s）" % [
					str(oname), str(tp.get("name", target)), official_yield_text(str(oname))])
	return {"gold": inc["gold"], "food": inc["food"], "expired": expired, "counter_replies": replies, "official_reports": official_reports}


func gift(nid: String) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	if not _can_pay(ACTION_COST["gift"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["gift"]}
	gold -= ACTION_COST["gift"]
	var gain := 10 + int(round(float(mods()["diplomacy"]) / 3.0))
	add_relation(nid, gain)
	record_event(nid, "gift", 4.0, "遣使赠礼")
	adjust_reputation(0.3, "赠礼")
	return {"ok": true, "msg": "遣使赠礼，%s 关系 +%d" % [nation_name(nid), gain]}


func propose(kind: String, nid: String, turn: int) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	if kind == "alliance" and is_allied(nid):
		return {"ok": false, "msg": "已是同盟"}
	if kind == "truce" and has_truce(nid):
		return {"ok": false, "msg": "已有互不侵犯之约"}
	var cost := int(ACTION_COST["alliance"] if kind == "alliance" else ACTION_COST["truce"])
	if not _can_pay(cost):
		return {"ok": false, "msg": "需金%d" % cost}
	gold -= cost
	var rel := get_relation(nid)
	var chance := 0.35 + rel / 250.0 + float(mods()["diplomacy"]) / 100.0 + get_trust(nid) / 400.0 + (reputation - 50.0) / 400.0
	if kind == "truce":
		chance += 0.15
	if nation_strength(nid) > nation_strength(player):
		chance -= 0.10
	chance = clampf(chance, 0.05, 0.92)
	if randf() < chance:
		set_treaty(kind, nid, 12 if kind == "alliance" else 8)
		add_relation(nid, 12)
		add_commitment(nid, "ally" if kind == "alliance" else "truce", 12 if kind == "alliance" else 8)
		record_event(nid, "treaty", 6.0, "签订%s" % ("同盟" if kind == "alliance" else "互不侵犯"))
		return {"ok": true, "msg": "%s应允%s" % [nation_name(nid), "结盟" if kind == "alliance" else "互不侵犯"]}
	add_relation(nid, -4)
	record_event(nid, "refuse", -2.0, "拒绝我方提议")
	return {"ok": false, "msg": "%s 婉拒（关系 %d）" % [nation_name(nid), rel]}


func marriage(nid: String) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	var k := relation_key(player, nid)
	if marriages.has(k):
		return {"ok": false, "msg": "两国已有婚姻之约"}
	if get_relation(nid) < 15:
		return {"ok": false, "msg": "关系不足（需≥15），对方不愿联姻"}
	if not _can_pay(ACTION_COST["marriage"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["marriage"]}
	gold -= ACTION_COST["marriage"]
	var chance := clampf(0.55 + get_relation(nid) / 300.0 + float(mods()["diplomacy"]) / 200.0, 0.25, 0.95)
	if randf() < chance:
		marriages[k] = true
		add_relation(nid, 25)
		set_treaty("truce", nid, 12)
		add_commitment(nid, "truce", 12)
		stability = clampf(stability + 4.0, 0.0, 100.0)
		record_event(nid, "marriage", 10.0, "两国联姻")
		return {"ok": true, "msg": "与 %s 联姻：关系 +25，互不侵犯12回合，民心 +4" % nation_name(nid)}
	add_relation(nid, -5)
	return {"ok": false, "msg": "%s 婉拒联姻" % nation_name(nid)}


func tribute(nid: String) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	var ratio := nation_strength(player) / maxf(1.0, nation_strength(nid))
	if ratio < 1.05:
		return {"ok": false, "msg": "国力不足以威服，索贡难成"}
	var chance := clampf(0.20 + (ratio - 1.0) * 0.35 + get_relation(nid) / 400.0 + float(mods()["diplomacy"]) / 250.0, 0.05, 0.90)
	if randf() < chance:
		var g := mini(80, int(round(float(ai_gold.get(nid, 0.0)) * 0.25)))
		var f := mini(60, int(round(float(ai_food.get(nid, 0.0)) * 0.25)))
		ai_gold[nid] = maxf(0.0, float(ai_gold.get(nid, 0.0)) - g)
		ai_food[nid] = maxf(0.0, float(ai_food.get(nid, 0.0)) - f)
		gold += g
		food += f
		add_relation(nid, -5)
		return {"ok": true, "msg": "索贡成功：%s 献金%d、粮%d" % [nation_name(nid), g, f]}
	add_relation(nid, -15)
	return {"ok": false, "msg": "%s 拒绝索贡，关系 -15" % nation_name(nid)}


func surrender(nid: String) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	var his_p := province_count(nid)
	var ratio := nation_strength(player) / maxf(1.0, nation_strength(nid))
	if his_p > 2 and ratio < 1.6:
		return {"ok": false, "msg": "其国尚大（%d城），劝降难成" % his_p}
	if not _adjacent_to(nid):
		return {"ok": false, "msg": "需与目标接壤，才能陈兵劝降"}
	if get_relation(nid) < 20:
		return {"ok": false, "msg": "关系不足（需≥20），对方不肯听命"}
	if not _can_pay(ACTION_COST["surrender"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["surrender"]}
	gold -= ACTION_COST["surrender"]
	var chance := 0.05 + get_relation(nid) / 300.0 + (ratio - 1.0) * 0.25 + float(mods()["diplomacy"]) / 200.0
	if his_p <= 2:
		chance += 0.20
	if float(ai_stability.get(nid, 50.0)) < 35.0:
		chance += 0.10
	chance = clampf(chance, 0.05, 0.90)
	if randf() < chance:
		var got := 0
		for p in provinces:
			if str(p.get("owner", "")) == nid:
				p["owner"] = player
				got += 1
		var g := int(round(float(ai_gold.get(nid, 0.0)) * 0.5))
		var f := int(round(float(ai_food.get(nid, 0.0)) * 0.5))
		gold += g
		food += f
		ai_gold[nid] = 0.0
		ai_food[nid] = 0.0
		cleanup_annexed_nation(nid)
		return {"ok": true, "msg": "%s 举国归降！得 %d 城、金%d、粮%d" % [nation_name(nid), got, g, f]}
	add_relation(nid, -20)
	ai_stability[nid] = clampf(float(ai_stability.get(nid, 50.0)) + 5.0, 0.0, 100.0)
	return {"ok": false, "msg": "%s 拒绝劝降，关系 -20" % nation_name(nid)}


func defect_province(nid: String, pid: String) -> Dictionary:
	var p := _province(pid)
	if p.is_empty() or str(p.get("owner", "")) != nid:
		return {"ok": false, "msg": "目标城邑已易手"}
	if not _adjacent_to(nid):
		return {"ok": false, "msg": "需与目标接壤"}
	if not _can_pay(ACTION_COST["defect_province"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["defect_province"]}
	gold -= ACTION_COST["defect_province"]
	var chance := 0.06 + (50.0 - float(ai_stability.get(nid, 50.0))) / 300.0 + get_relation(nid) / 400.0 + float(mods()["espionage"]) * 0.12
	chance = clampf(chance, 0.03, 0.80)
	if randf() < chance:
		p["owner"] = player
		return {"ok": true, "msg": "策反成功：%s 献城归附！" % str(p.get("name", pid))}
	add_relation(nid, -15)
	ai_stability[nid] = clampf(float(ai_stability.get(nid, 50.0)) + 3.0, 0.0, 100.0)
	return {"ok": false, "msg": "策反失败：%s 清查内奸，关系 -15" % nation_name(nid)}


func defect_general(nid: String, gname: String) -> Dictionary:
	if gname == "" or not nations.has(nid) or province_count(nid) <= 0:
		return {"ok": false, "msg": "目标无效"}
	if recruited_generals.has(gname):
		return {"ok": false, "msg": "此将已在我方"}
	if not _can_pay(ACTION_COST["defect_general"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["defect_general"]}
	gold -= ACTION_COST["defect_general"]
	var grade := "B"
	for g in generals:
		if str(g.get("name", "")) == gname:
			grade = str(g.get("grade", "B"))
			break
	var chance := 0.08 + get_relation(nid) / 350.0 + float(mods()["espionage"]) * 0.15
	if float(ai_stability.get(nid, 50.0)) < 35.0:
		chance += 0.10
	if grade.begins_with("S"):
		chance -= 0.10
	chance = clampf(chance, 0.03, 0.75)
	if randf() < chance:
		recruited_generals.append(gname)
		return {"ok": true, "msg": "策反成功：%s 弃暗投明，入我招贤馆！" % gname}
	add_relation(nid, -20)
	return {"ok": false, "msg": "策反 %s 失败，事泄，关系 -20" % gname}


func sow(nid: String) -> Dictionary:
	if not nations.has(nid) or province_count(nid) <= 0:
		return {"ok": false, "msg": "无此国"}
	if not _can_pay(ACTION_COST["sow"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["sow"]}
	gold -= ACTION_COST["sow"]
	var chance := clampf(0.5 + float(mods()["espionage"]) * 0.15 + float(mods()["diplomacy"]) / 250.0, 0.2, 0.9)
	if randf() < chance:
		ai_stability[nid] = clampf(float(ai_stability.get(nid, 50.0)) - 8.0, 0.0, 100.0)
		return {"ok": true, "msg": "离间成功：%s 民心 -8" % nation_name(nid)}
	add_relation(nid, -10)
	return {"ok": false, "msg": "离间失败：%s 察觉，关系 -10" % nation_name(nid)}


## 请借道：向他国请求过境通行（假途伐虢之资）
func request_passage(nid: String, turn: int = -1) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	if nid == player:
		return {"ok": false, "msg": "无需向自己借道"}
	if province_count(nid) <= 0:
		return {"ok": false, "msg": "其国已亡，无道可借"}
	if is_allied(nid):
		passages[nid] = 8
		return {"ok": true, "msg": "%s 与我同盟，通行无阻（8回合）" % nation_name(nid)}
	if passages.has(nid):
		return {"ok": true, "msg": "%s 已许借道（剩 %d 回合）" % [nation_name(nid), int(passages[nid])]}
	if not _can_pay(ACTION_COST["passage"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["passage"]}
	gold -= ACTION_COST["passage"]
	var chance := 0.25 + get_relation(nid) / 300.0 + get_trust(nid) / 300.0 + (reputation - 50.0) / 400.0
	chance = clampf(chance, 0.05, 0.90)
	if randf() < chance:
		passages[nid] = 8
		add_relation(nid, 2)
		record_event(nid, "passage", 2.0, "许我借道")
		return {"ok": true, "msg": "%s 许借道（8回合，耗金%d）" % [nation_name(nid), ACTION_COST["passage"]]}
	add_relation(nid, -5)
	record_event(nid, "refuse", -2.0, "拒我借道之请")
	return {"ok": false, "msg": "%s 不许借道，关系 -5" % nation_name(nid)}


## 假途灭虢：借道国在我借其道攻灭第三方后起疑（晋袭虞故事）
func passage_breach(mids: Array) -> Dictionary:
	var touched: Array = []
	for mid in mids:
		var nid := str(mid)
		if nid == player or not nations.has(nid) or province_count(nid) <= 0:
			continue
		if not passages.has(nid) and not is_allied(nid):
			continue
		passages.erase(nid)
		add_relation(nid, -15)
		trust[nid] = clampf(get_trust(nid) - 10.0, -50.0, 50.0)
		record_event(nid, "breach", -12.0, "假道而还师，其国自危")
		adjust_reputation(-6.0, "假道伐虢")
		touched.append(nation_name(nid))
	if touched.is_empty():
		return {"ok": false, "msg": ""}
	return {"ok": true, "msg": "假道伐虢：%s 惧而背约（关系 -15，信誉 -6）" % "、".join(touched)}


## 第三方调停：请中间国出面，为我方与目标修好
func mediate(nid: String, mediator: String) -> Dictionary:
	if not nations.has(nid) or not nations.has(mediator):
		return {"ok": false, "msg": "无此国"}
	if nid == mediator or nid == player or mediator == player:
		return {"ok": false, "msg": "调停方无效"}
	if not _can_pay(ACTION_COST["mediate"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["mediate"]}
	gold -= ACTION_COST["mediate"]
	var chance := 0.30 + get_relation(mediator) / 300.0 + get_trust(mediator) / 300.0 + (reputation - 50.0) / 300.0
	if is_allied(mediator):
		chance += 0.15
	chance = clampf(chance, 0.05, 0.90)
	if randf() < chance:
		var rel := get_relation(nid)
		var gain := 12 if rel < 0 else 6
		add_relation(nid, gain)
		add_relation(mediator, 4)
		record_event(nid, "mediation", 3.0, "%s 为两国调停" % nation_name(mediator))
		record_event(mediator, "mediation", 2.0, "出面调停")
		return {"ok": true, "msg": "%s 出面调停：%s 关系 +%d" % [nation_name(mediator), nation_name(nid), gain]}
	add_relation(mediator, -3)
	return {"ok": false, "msg": "%s 不愿出面，关系 -3" % nation_name(mediator)}


func aid(nid: String) -> Dictionary:
	if not is_allied(nid):
		return {"ok": false, "msg": "需先结盟，才能请盟军"}
	if not _can_pay(ACTION_COST["aid"]):
		return {"ok": false, "msg": "需金%d" % ACTION_COST["aid"]}
	# 请盟军：花费 50 金，由 UI 调 Warfare.add_allied 派 300 盟军进驻都城
	gold -= float(ACTION_COST["aid"])
	return {"ok": true, "msg": "%s 应允助战（耗金%d）" % [nation_name(nid), ACTION_COST["aid"]]}


func _player_adjacent_enemy(warfare) -> String:
	if warfare == null:
		return ""
	for p in warfare.provinces:
		if str(p.get("owner", "")) != player:
			continue
		var pid := str(p.get("id", ""))
		for q in (warfare._adj_map.get(pid, []) as Array):
			var qp: Dictionary = warfare._province(str(q))
			if qp.is_empty():
				continue
			var ow := str(qp.get("owner", ""))
			if ow != player:
				return str(q)
	return ""


## AI 借道的假想目标：与我接壤的他国防御薄弱城（其路径需经我境）
func _player_far_target(warfare, nid: String) -> String:
	if warfare == null:
		return ""
	var best := ""
	var best_t := 1e18
	for p in warfare.provinces:
		var pid := str(p.get("id", ""))
		var ow := str(p.get("owner", ""))
		if ow == player or ow == nid:
			continue
		var adj_p := false
		for q in (warfare._adj_map.get(pid, []) as Array):
			if str(warfare._province(str(q)).get("owner", "")) == player:
				adj_p = true
				break
		if not adj_p:
			continue
		var t := float(warfare.army_at(pid).get("troops", 0))
		if t < best_t:
			best_t = t
			best = pid
	return best


func accept_ai_surrender(nid: String) -> Dictionary:
	if not nations.has(nid):
		return {"ok": false, "msg": "无此国"}
	var got := 0
	for p in provinces:
		if str(p.get("owner", "")) == nid:
			p["owner"] = player
			got += 1
	var g := int(round(float(ai_gold.get(nid, 0.0)) * 0.5))
	var f := int(round(float(ai_food.get(nid, 0.0)) * 0.5))
	gold += g
	food += f
	ai_gold[nid] = 0.0
	ai_food[nid] = 0.0
	cleanup_annexed_nation(nid)
	return {"ok": true, "msg": "%s 举国归附：得 %d 城、金%d、粮%d" % [nation_name(nid), got, g, f]}


func generate_ai_proposals(turn: int, warfare) -> Array:
	var out: Array = []
	if turn < 3:
		return out
	if proposal_queue.size() >= 4:
		return out
	for nid in nations.keys():
		if nid == player or province_count(nid) <= 0:
			continue
		var exists := false
		for q in proposal_queue:
			if str(q.get("from", "")) == str(nid):
				exists = true
				break
		if exists:
			continue
		var rel := get_relation(nid)
		var ratio := nation_strength(player) / maxf(1.0, nation_strength(nid))
		var bias := float(ai_school_mods(str(nid))["proposal_bias"])
		var p: Dictionary = {}
		if ratio > 1.7 and rel > 10 and randf() < 0.10 * bias:
			p = {"type": "surrender", "from": nid, "text": "%s 遣使请降：愿举国归附，求保宗庙。" % nation_name(nid)}
		elif ratio > 0.85 and rel > 25 and not is_allied(nid) and randf() < 0.08 * bias:
			p = {"type": "alliance", "from": nid, "text": "%s 遣使结好：愿结盟共御强邻。" % nation_name(nid)}
		elif rel < 5 and warfare != null and warfare.player_generals().size() > 0 and randf() < 0.07 * bias:
			var pool: Array = warfare.player_generals()
			var target := str(pool[randi() % pool.size()])
			p = {"type": "defect", "from": nid, "target": target,
				"text": "%s 阴遣间使：愿以百金结好，请 %s 弃秦来投。" % [nation_name(nid), target]}
		elif rel > 15 and not is_allied(nid) and not passages_to.has(nid) and randf() < 0.08 * bias:
			# AI 借道：想经我境远征，愿以金买路（假途之约）
			var ggold := 120 + (randi() % 4) * 30
			var t2 := _player_far_target(warfare, nid)
			if t2 != "":
				p = {"type": "pass", "from": nid, "target": t2, "terms": {"gold": ggold},
					"text": "%s 遣使：愿以金 %d 假道于秦，伐 %s，过而不入。\n——秦若许之，宜察其后。" % [
						nation_name(nid), ggold, str(warfare._province(t2).get("name", t2))]}
		elif is_allied(nid) and warfare != null and warfare.sieges.is_empty() and randf() < 0.06:
			var tgt := _player_adjacent_enemy(warfare)
			if tgt != "":
				p = {"type": "ally_coord", "from": nid, "target": tgt,
					"text": "%s 请协同进攻 %s：若允，盟军将派兵助战。" % [nation_name(nid), str(warfare._province(tgt).get("name", tgt))]}
		if not p.is_empty():
			proposal_seq += 1
			p["id"] = proposal_seq
			p["turns_left"] = 3
			p["counter"] = false
			proposal_queue.append(p)
			out.append(p)
		if out.size() >= 2 or proposal_queue.size() >= 4:
			break
	# —— 反向斡旋：两国交恶，闻我信誉素著，请我居中调停，愿奉金 ——
	if reputation >= 40.0 and out.size() < 2 and proposal_queue.size() < 4 and randf() < 0.05:
		var foes: Array = []
		for a in nations.keys():
			if str(a) == player or province_count(str(a)) <= 0:
				continue
			for b in nations.keys():
				if str(b) == player or str(b) == str(a) or province_count(str(b)) <= 0:
					continue
				if get_relation_pair(str(a), str(b)) < -20:
					foes.append([str(a), str(b)])
		if not foes.is_empty():
			var f: Array = foes[randi() % foes.size()]
			var m_gold := 80 + (randi() % 3) * 40
			proposal_seq += 1
			var mp: Dictionary = {"type": "mediate_req", "from": str(f[0]), "target": str(f[1]),
				"terms": {"gold": m_gold}, "id": proposal_seq, "turns_left": 3, "counter": false,
				"text": "%s 与 %s 积怨已深，闻我信誉素著——愿奉金 %d，请寡人居中斡旋，二国修好。燕昭王资苏代以间其君；昔周天子亦有平晋楚之斡旋。" % [
					nation_name(str(f[0])), nation_name(str(f[1])), m_gold]}
			proposal_queue.append(mp)
			out.append(mp)
	return out


## 接受斡旋请求：两国关系 +8，我得金/信誉，与二国关系微升
func accept_mediation_request(p: Dictionary) -> Dictionary:
	var a := str(p.get("from", ""))
	var b := str(p.get("target", ""))
	var pay := int(p.get("terms", {}).get("gold", 0))
	if a == "" or b == "" or a == b:
		return {"ok": false, "msg": "斡旋对象无效"}
	add_relation_pair(a, b, 8)
	var gain := mini(pay, int(float(ai_gold.get(a, 0.0))))
	ai_gold[a] = maxf(0.0, float(ai_gold.get(a, 0.0)) - gain)
	gold += gain
	add_relation(a, 6)
	add_relation(b, 4)
	adjust_reputation(2.0, "居中斡旋")
	record_event(a, "mediation", 4.0, "我为二国斡旋修好")
	return {"ok": true, "msg": "斡旋功成：%s 与 %s 关系 +8，我得金 %d、信誉 +2" % [
		nation_name(a), nation_name(b), gain]}


func player_counter(proposal: Dictionary) -> Dictionary:
	var nid := str(proposal.get("from", ""))
	var round := int(proposal.get("round", 0)) + 1
	if round > 2 or nid == "":
		return {}
	var p: Dictionary = {}
	match str(proposal.get("type", "")):
		"alliance":
			p = {"type": "alliance", "from": nid, "text": "秦还价：可结盟，但请先助金 60、共守 10 回合。",
				"terms": {"gold": 60}, "round": round, "player_counter": true}
		"surrender":
			p = {"type": "tribute", "from": nid, "text": "秦还价：不必举国，岁贡金 150、粮 100（3 回合）即可。",
				"terms": {"gold": 150, "food": 100, "turns": 3}, "round": round, "player_counter": true}
		"defect":
			p = {"type": "truce", "from": nid, "text": "秦还价：武将不遣，但可互不侵犯 10 回合。",
				"terms": {}, "round": round, "player_counter": true}
		"tribute":
			p = {"type": "tribute", "from": nid, "text": "秦还价：岁贡再加金 50。",
				"terms": {"gold": int(proposal.get("terms", {}).get("gold", 0)) + 50,
					"food": int(proposal.get("terms", {}).get("food", 0)), "turns": 3},
				"round": round, "player_counter": true}
		"ally_coord":
			p = {"type": "ally_coord", "from": nid, "target": proposal.get("target", ""),
				"text": "秦还价：协同可以，但请再增援 200 兵。", "round": round, "player_counter": true}
		"pass":
			p = {"type": "pass", "from": nid, "target": proposal.get("target", ""),
				"text": "秦还价：借道可以，金加倍，且不得过而袭我。",
				"terms": {"gold": int(proposal.get("terms", {}).get("gold", 0)) * 2}, "round": round, "player_counter": true}
	if p.is_empty():
		return {}
	proposal_seq += 1
	p["id"] = proposal_seq
	p["turns_left"] = 3
	p["counter"] = true
	return p


func make_counter(proposal: Dictionary) -> Dictionary:
	var nid := str(proposal.get("from", ""))
	if nid == "" or province_count(nid) <= 0:
		return {}
	var p: Dictionary = {}
	var tier := reputation_tier()
	var tlevel := int(tier.get("level", 0))
	match str(proposal.get("type", "")):
		"alliance":
			if tlevel >= 3:
				p = {"type": "truce", "from": nid, "text": "%s 退而求其次：愿互不侵犯 8 回合，并助金 60。" % nation_name(nid), "terms": {"gold": 60}}
			else:
				p = {"type": "truce", "from": nid, "text": "%s 只肯互不侵犯，并要求秦先释俘。" % nation_name(nid), "terms": {}}
		"surrender":
			if tlevel >= 2:
				p = {"type": "tribute", "from": nid, "text": "%s 不愿降，愿岁贡金 100、粮 80（3 回合）。" % nation_name(nid), "terms": {"gold": 100, "food": 80, "turns": 3}}
			else:
				p = {"type": "truce", "from": nid, "text": "%s 拒降，只愿互不侵犯。" % nation_name(nid), "terms": {}}
		"defect":
			if get_trust(nid) >= 0.0:
				p = {"type": "truce", "from": nid, "text": "%s 改提互不侵犯：请勿追索，愿结 8 回合之好。" % nation_name(nid), "terms": {}}
			else:
				p = {"type": "tribute", "from": nid, "text": "%s 要求秦以金 80 换将，否则兵戎相见。" % nation_name(nid), "terms": {"gold": 80, "food": 0, "turns": 1}}
		"pass", "ally_coord", "mediate_req":
			p = {"type": "truce", "from": nid, "text": "%s 退求互不侵犯：既不允前议，愿先修 8 回合之好。" % nation_name(nid), "terms": {}}
	if p.is_empty():
		return {}
	proposal_seq += 1
	p["id"] = proposal_seq
	p["turns_left"] = 3
	p["counter"] = true
	if proposal_queue.size() < 4:
		proposal_queue.append(p)
	return p


func coordination_bonus(pid: String) -> float:
	if coordination.is_empty():
		return 1.0
	if str(coordination.get("target", "")) != pid:
		return 1.0
	return 1.25


func set_coordination(nid: String, pid: String, turns: int = 3) -> void:
	coordination = {"ally": nid, "target": pid, "turns": turns}


func nation_generals(nid: String) -> Array:
	var out: Array = []
	var nn := nation_name(nid)
	for g in generals:
		var gname := str(g.get("name", ""))
		# 文武分职：纯文官不入「策反武将」名录（可走客卿或内政文官途径）
		if is_official(gname):
			continue
		var st := str(g.get("state", ""))
		if st.contains(nn) and not recruited_generals.has(gname):
			out.append(g)
	return out


func effect_text(e: Dictionary) -> String:
	var parts: Array = []
	if e.has("gold"):
		parts.append("金" + _pct(float(e["gold"])))
	if e.has("food"):
		parts.append("粮" + _pct(float(e["food"])))
	if e.has("upkeep"):
		parts.append("军费" + _pct(float(e["upkeep"])))
	if e.has("recruit"):
		parts.append("征兵" + _pct(float(e["recruit"])))
	if e.has("diplomacy"):
		parts.append("外交%+d" % int(e["diplomacy"]))
	if e.has("stabilityTurn"):
		parts.append("稳定%+.1f/回合" % float(e["stabilityTurn"]))
	if e.has("corruptionTurn"):
		parts.append("腐败%+.1f/回合" % float(e["corruptionTurn"]))
	if e.has("espionage"):
		parts.append("策反+")
	if e.has("attack"):
		parts.append("攻击" + _pct(float(e["attack"])))
	if e.has("defense"):
		parts.append("防御" + _pct(float(e["defense"])))
	if e.has("siege"):
		parts.append("围城" + _pct(float(e["siege"])))
	if e.has("ppTurn"):
		parts.append("政点%+.1f/回合" % float(e["ppTurn"]))
	return " · ".join(parts)


func _pct(v: float) -> String:
	var d := int(round((v - 1.0) * 100.0))
	return ("%+d%%" % d)
