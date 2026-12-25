class_name SaveGame
extends RefCounted

## 存档/读档：完整序列化三大系统（statecraft / warfare / focus）+ 地图归属。
## 存到 user://save.json；_on_end_turn 后自动保存，选国界面可「继续上次战局」。

const PATH := "user://save.json"


## 自检脚本（--script）与玩家真实存档隔离：每个测试进程用独立临时档，
## 避免 test_* 的存档读写/清理污染或误删玩家进度，也避免并行测试互相覆盖。
static func _save_path() -> String:
	if OS.get_cmdline_args().has("--script"):
		return "user://save_test_%d.json" % OS.get_process_id()
	return PATH


static func exists() -> bool:
	return FileAccess.file_exists(_save_path())


static func clear() -> void:
	var p := _save_path()
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)


static func snapshot(main) -> Dictionary:
	var sc = main._statecraft
	var w = main._warfare
	var ft = main._focus
	var owners: Dictionary = {}
	for p in main._provinces:
		owners[str(p.get("id", ""))] = str(p.get("owner", ""))
	return {
		"v": 5,
		"turn": int(main._turn),
		"player": str(sc.player),
		"owners": owners,
		"annals": main._annals,
		"chronicle": main._chronicle,
		"statecraft": {
			"turn_no": sc.turn_no,
			"gold": sc.gold, "food": sc.food, "stability": sc.stability,
			"corruption": sc.corruption, "law": sc.law, "last_law_turn": sc.last_law_turn,
			"policies": sc.policies, "relations": sc.relations, "treaties": sc.treaties,
			"marriages": sc.marriages, "dev": sc.dev,
			"ai_gold": sc.ai_gold, "ai_food": sc.ai_food, "ai_stability": sc.ai_stability,
			"ai_corruption": sc.ai_corruption, "recruited_generals": sc.recruited_generals,
			"recruited_officials": sc.recruited_officials, "city_officials": sc.city_officials,
			"official_loc": sc.official_loc, "official_moves": sc.official_moves, "official_transit": sc.official_transit,
			"proposal_queue": sc.proposal_queue, "proposal_seq": sc.proposal_seq,
			"coordination": sc.coordination, "reputation": sc.reputation, "pp": sc.pp,
			"trust": sc.trust, "memory": sc.memory, "commitments": sc.commitments,
			"passages": sc.passages, "passages_to": sc.passages_to,
		},
		"warfare": {
			"armies": w.armies, "corps": w.corps, "sieges": w.sieges,
			"allied": w.allied, "allied_plans": w.allied_plans, "lost_generals": w.lost_generals,
			"general_loc": w.general_loc, "general_moves": w.general_moves, "general_transit": w.general_transit,
			"shared_vision": w.shared_vision, "next_corps_id": w.next_corps_id,
		},
		"focus": {"completed": ft.completed, "active": ft.active, "schools": ft.schools},
	}


static func apply(main) -> bool:
	if not exists():
		return false
	var f := FileAccess.open(_save_path(), FileAccess.READ)
	if f == null:
		return false
	var j := JSON.new()
	if j.parse(f.get_as_text()) != OK:
		return false
	var data = j.data
	if data == null or not (data is Dictionary) or int(data.get("v", 0)) < 3:
		return false
	var sc = main._statecraft
	var w = main._warfare
	# 先按存档国家重建基础状态（_apply_player 会重置 _turn，之后再恢复回数）
	main._apply_player(str(data.get("player", "QIN")), false)
	main._turn = int(data.get("turn", 1))
	# 灭国编年 / 史官纪事（旧档无此字段则留空）
	var saved_annals = data.get("annals", [])
	main._annals = saved_annals if saved_annals is Array else []
	var saved_chron = data.get("chronicle", [])
	main._chronicle = saved_chron if saved_chron is Array else []
	# 地图归属
	var owners: Dictionary = data.get("owners", {})
	for p in main._provinces:
		var pid := str(p.get("id", ""))
		if owners.has(pid):
			p["owner"] = str(owners[pid])
	# 内政外交
	var s2: Dictionary = data.get("statecraft", {})
	sc.turn_no = int(s2.get("turn_no", main._turn))
	sc.gold = float(s2.get("gold", sc.gold))
	sc.food = float(s2.get("food", sc.food))
	sc.stability = float(s2.get("stability", sc.stability))
	sc.corruption = float(s2.get("corruption", sc.corruption))
	sc.law = str(s2.get("law", ""))
	sc.last_law_turn = int(s2.get("last_law_turn", -99))
	sc.policies = s2.get("policies", {})
	sc.relations = s2.get("relations", {})
	sc.treaties = s2.get("treaties", {})
	sc.marriages = s2.get("marriages", {})
	sc.dev = s2.get("dev", {})
	sc.ai_gold = s2.get("ai_gold", {})
	sc.ai_food = s2.get("ai_food", {})
	sc.ai_stability = s2.get("ai_stability", {})
	sc.ai_corruption = s2.get("ai_corruption", {})
	sc.recruited_generals = s2.get("recruited_generals", [])
	sc.recruited_officials = s2.get("recruited_officials", [])
	if s2.has("city_officials"):
		sc.city_officials = s2.get("city_officials", {})
	if s2.has("official_loc"):
		sc.official_loc = s2.get("official_loc", {})
	if s2.has("official_moves"):
		sc.official_moves = s2.get("official_moves", {})
	if s2.has("official_transit"):
		sc.official_transit = s2.get("official_transit", {})
	sc.proposal_queue = s2.get("proposal_queue", [])
	sc.proposal_seq = int(s2.get("proposal_seq", 0))
	sc.coordination = s2.get("coordination", {})
	sc.reputation = float(s2.get("reputation", 50.0))
	sc.pp = float(s2.get("pp", 30.0))
	sc.trust = s2.get("trust", {})
	sc.memory = s2.get("memory", {})
	sc.commitments = s2.get("commitments", {})
	sc.passages = s2.get("passages", {})
	sc.passages_to = s2.get("passages_to", {})
	# 军事
	var w2: Dictionary = data.get("warfare", {})
	w.armies = w2.get("armies", {})
	w.corps = w2.get("corps", [])
	w.sieges = w2.get("sieges", {})
	w.allied = w2.get("allied", {})
	w.allied_plans = w2.get("allied_plans", [])
	w.lost_generals = w2.get("lost_generals", [])
	if w2.has("general_loc"):
		w.general_loc = w2.get("general_loc", {})
	if w2.has("general_moves"):
		w.general_moves = w2.get("general_moves", {})
	if w2.has("general_transit"):
		w.general_transit = w2.get("general_transit", {})
	if w2.has("shared_vision"):
		w.shared_vision = w2.get("shared_vision", {})
	# 军团自增 ID：取「存档值 / 现有最大 ID+1」之较大者，避免旧档/异常档读回后 ID 撞车
	var max_cid := 0
	for c in w.corps:
		if c is Dictionary:
			max_cid = maxi(max_cid, int(c.get("id", 0)))
	w.next_corps_id = maxi(int(w2.get("next_corps_id", 1)), max_cid + 1)
	# 国策
	var f2: Dictionary = data.get("focus", {})
	main._focus.completed = f2.get("completed", {})
	main._focus.active = f2.get("active", {})
	main._focus.schools = f2.get("schools", {})
	sc.focus_mods = main._focus.mods()
	# UI 全面刷新
	main._refresh_resources()
	main._refresh_realm()
	main._refresh_army_provinces()
	main._refresh_corps()
	main._refresh_diplomacy_nations()
	main._refresh_ai_proposals()
	main._refresh_focus()
	if main._focus_panel != null:
		main._focus_panel.rebuild()
	# 恢复当前选城的一站式指令卡与详情（否则读档后可能显示旧资源/旧归属）
	if str(main._selected_province) != "" and main._province_by_id.has(str(main._selected_province)):
		main._select_province(str(main._selected_province))
	main._map_view.queue_redraw()
	return true


static func write(main) -> bool:
	var f := FileAccess.open(_save_path(), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(snapshot(main)))
	return true
