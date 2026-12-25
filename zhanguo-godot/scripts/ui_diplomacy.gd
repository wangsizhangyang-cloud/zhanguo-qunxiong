extends RefCounted
class_name DiplomacyUI

## 外交页 UI（自 main.gd 拆出）：提案队列 / 国家列表 / 详情 / 行动。
## m 为主界面节点；成员一律经 m.<member> 访问，主界面状态不变。

var m: Node


func build(main: Node) -> void:
	m = main
	var v: Control = m._make_tab("外交")
	var hint := Label.new()
	hint.text = "关系 -100～+100。赠礼、联姻、政策可改善关系；劝降/策反需接壤或兵力优势。"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", m.C_DIM)
	v.add_child(hint)

	m._proposal_box = VBoxContainer.new()
	m._proposal_box.add_theme_constant_override("separation", 5)
	v.add_child(m._proposal_box)

	m._diplo_nation_select = OptionButton.new()
	m._diplo_nation_select.item_selected.connect(on_nation_selected)
	v.add_child(m._diplo_nation_select)

	m._diplo_detail = m._make_rich()
	m._diplo_detail.custom_minimum_size = Vector2(0, 120)
	v.add_child(m._diplo_detail)

	m._diplo_province_select = OptionButton.new()
	m._diplo_province_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(m._diplo_province_select)
	m._diplo_general_select = OptionButton.new()
	m._diplo_general_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(m._diplo_general_select)

	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 5)
	flow.add_theme_constant_override("v_separation", 5)
	v.add_child(flow)
	var actions := [
		["结盟(200)", "alliance"], ["互不侵犯(100)", "truce"], ["赠礼(100)", "gift"],
		["联姻(150)", "marriage"], ["索贡", "tribute"], ["劝降(250)", "surrender"],
		["离间(80)", "sow"], ["请盟军(50)", "aid"]
	]
	for a in actions:
		var b := Button.new()
		b.text = str(a[0])
		b.pressed.connect(on_action.bind(str(a[1])))
		flow.add_child(b)
	var def_prov := Button.new()
	def_prov.text = "策反城池(180)"
	def_prov.pressed.connect(on_action.bind("defect_province"))
	flow.add_child(def_prov)
	var def_gen := Button.new()
	def_gen.text = "策反武将(150)"
	def_gen.pressed.connect(on_action.bind("defect_general"))
	flow.add_child(def_gen)
	m._diplo_mediator_select = OptionButton.new()
	m._diplo_mediator_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(m._diplo_mediator_select)
	var med := Button.new()
	med.text = "请调停(120)"
	med.pressed.connect(on_action.bind("mediate"))
	flow.add_child(med)
	var passage := Button.new()
	passage.text = "请借道(150)"
	passage.pressed.connect(on_action.bind("passage"))
	flow.add_child(passage)



func refresh_proposals() -> void:
	if m._proposal_box == null:
		return
	m._clear_children(m._proposal_box)
	var proposals: Array = m._statecraft.proposal_queue if m._statecraft != null else []
	if proposals.is_empty():
		return
	var title := Label.new()
	title.text = "使 外交提案队列（%d）" % proposals.size()
	title.add_theme_color_override("font_color", Color("#f0c867"))
	m._proposal_box.add_child(title)
	for i in range(proposals.size()):
		var p: Dictionary = proposals[i]
		var panel := PanelContainer.new()
		var vb := VBoxContainer.new()
		panel.add_child(vb)
		# 头行：轮次/性质标签
		var head := HBoxContainer.new()
		var tag := Label.new()
		var round := int(p.get("round", 0))
		if bool(p.get("player_counter", false)):
			tag.text = "我方还价 · 第%d轮 · 待对方答复" % round
		elif bool(p.get("counter", false)):
			tag.text = "对方反提案 · 第%d轮" % round
		else:
			tag.text = "初次提案"
		tag.add_theme_color_override("font_color", Color("#f0c867"))
		tag.add_theme_font_size_override("font_size", 11)
		head.add_child(tag)
		var ttl := Label.new()
		ttl.text = "（剩 %d 回合有效）" % int(p.get("turns_left", 0))
		ttl.add_theme_color_override("font_color", m.C_DIM)
		ttl.add_theme_font_size_override("font_size", 11)
		head.add_child(ttl)
		vb.add_child(head)
		var lab := Label.new()
		lab.text = str(p.get("text", ""))
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(lab)
		# 条款明细
		var terms: Dictionary = p.get("terms", {})
		if not terms.is_empty():
			var parts: Array = []
			if terms.has("gold"):
				parts.append("金 %d" % int(terms["gold"]))
			if terms.has("food"):
				parts.append("粮 %d" % int(terms["food"]))
			if terms.has("turns"):
				parts.append("%d 回合" % int(terms["turns"]))
			if terms.has("target"):
				parts.append("目标 %s" % str(m._province_by_id.get(str(terms["target"]), {}).get("name", terms["target"])))
			if not parts.is_empty():
				var tl := Label.new()
				tl.text = "条款：" + " · ".join(parts)
				tl.add_theme_color_override("font_color", Color("#81c784"))
				tl.add_theme_font_size_override("font_size", 12)
				vb.add_child(tl)
		var row := HBoxContainer.new()
		var yes := Button.new()
		yes.text = "接受"
		yes.pressed.connect(on_ai_proposal.bind(i, true))
		row.add_child(yes)
		var no := Button.new()
		no.text = "拒绝"
		no.pressed.connect(on_ai_proposal.bind(i, false))
		row.add_child(no)
		var bargain := Button.new()
		bargain.text = "还价"
		bargain.pressed.connect(on_ai_counter.bind(i))
		row.add_child(bargain)
		vb.add_child(row)
		m._proposal_box.add_child(panel)



func on_ai_proposal(index: int, accept: bool) -> void:
	if m._statecraft == null or index < 0 or index >= m._statecraft.proposal_queue.size():
		return
	var p: Dictionary = m._statecraft.proposal_queue[index]
	var nid := str(p.get("from", ""))
	var kind := str(p.get("type", ""))
	var msg := ""
	if accept:
		match kind:
			"alliance":
				m._statecraft.set_treaty("ally", nid, 12)
				m._statecraft.add_commitment(nid, "ally", 12)
				m._statecraft.add_relation(nid, 10)
				if m._warfare != null:
					m._warfare.cancel_sieges_by(nid)
				var aterms: Dictionary = p.get("terms", {})
				var agift := int(aterms.get("gold", 0))
				if agift > 0:
					var apay := mini(agift, int(float(m._statecraft.ai_gold.get(nid, 0.0))))
					m._statecraft.ai_gold[nid] = maxf(0.0, float(m._statecraft.ai_gold.get(nid, 0.0)) - apay)
					m._statecraft.gold += apay
				msg = "接受 %s 结盟，关系 +10%s" % [m._statecraft.nation_name(nid), ("，得金%d" % agift) if agift > 0 else ""]
			"truce":
				m._statecraft.set_treaty("truce", nid, 8)
				m._statecraft.add_commitment(nid, "truce", 8)
				m._statecraft.add_relation(nid, 5)
				if m._warfare != null:
					m._warfare.cancel_sieges_by(nid)
				var terms: Dictionary = p.get("terms", {})
				var gift := int(terms.get("gold", 0))
				if gift > 0:
					var pay := mini(gift, int(float(m._statecraft.ai_gold.get(nid, 0.0))))
					m._statecraft.ai_gold[nid] = maxf(0.0, float(m._statecraft.ai_gold.get(nid, 0.0)) - pay)
					m._statecraft.gold += pay
					msg = "接受 %s 互不侵犯，并得金 %d" % [m._statecraft.nation_name(nid), pay]
				else:
					msg = "接受 %s 互不侵犯" % m._statecraft.nation_name(nid)
			"ally_coord":
				var tgt := str(p.get("target", ""))
				m._statecraft.set_coordination(nid, tgt, 3)
				if m._warfare != null:
					m._warfare.set_shared_vision(nid, 3)
					var cap := ""
					for q in m._statecraft.provinces:
						if str(q.get("owner", "")) == m._statecraft.player and bool(q.get("cap", false)):
							cap = str(q.get("id", ""))
							break
					if cap != "":
						m._warfare.add_allied(nid, cap, 200, 5)
				msg = "接受 %s 协同：%s 方向 3 回合内攻势 +25%%，盟军 200 兵来援" % [
					m._statecraft.nation_name(nid), str(m._province_by_id.get(tgt, {}).get("name", tgt))]
			"tribute":
				var terms: Dictionary = p.get("terms", {})
				var turns := int(terms.get("turns", 0))
				if turns > 0:
					m._statecraft.add_commitment(nid, "tribute", turns, {"gold": int(terms.get("gold", 0)), "food": int(terms.get("food", 0))})
					msg = "接受 %s 岁贡：金%d、粮%d，共 %d 回合" % [m._statecraft.nation_name(nid), int(terms.get("gold", 0)), int(terms.get("food", 0)), turns]
				else:
					var tg := mini(100, int(float(m._statecraft.ai_gold.get(nid, 0.0))))
					var tf := mini(80, int(float(m._statecraft.ai_food.get(nid, 0.0))))
					m._statecraft.ai_gold[nid] = maxf(0.0, float(m._statecraft.ai_gold.get(nid, 0.0)) - tg)
					m._statecraft.ai_food[nid] = maxf(0.0, float(m._statecraft.ai_food.get(nid, 0.0)) - tf)
					m._statecraft.gold += tg
					m._statecraft.food += tf
					msg = "接受 %s 岁贡：金+%d、粮+%d" % [m._statecraft.nation_name(nid), tg, tf]
			"surrender":
				var r: Dictionary = m._statecraft.accept_ai_surrender(nid)
				msg = str(r["msg"])
				if bool(r.get("ok", false)) and m._warfare != null:
					m._warfare.sanitize_player_assignments()  # 清理降国城邑内残留的敌将任职
			"pass":
				var pgold := int(p.get("terms", {}).get("gold", 0))
				var apay := mini(pgold, int(float(m._statecraft.ai_gold.get(nid, 0.0))))
				m._statecraft.ai_gold[nid] = maxf(0.0, float(m._statecraft.ai_gold.get(nid, 0.0)) - apay)
				m._statecraft.gold += apay
				m._statecraft.passages_to[nid] = 6
				m._statecraft.add_relation(nid, 5)
				m._statecraft.record_event(nid, "passage", 3.0, "许其假道（6回合）")
				msg = "许 %s 假道（6回合），得金 %d\n——宜察其后。" % [m._statecraft.nation_name(nid), apay]
			"defect":
				var target := str(p.get("target", ""))
				if m._warfare != null and target != "":
					m._warfare.remove_general(target)
				var dg := mini(100, int(float(m._statecraft.ai_gold.get(nid, 0.0))))
				m._statecraft.ai_gold[nid] = maxf(0.0, float(m._statecraft.ai_gold.get(nid, 0.0)) - dg)
				m._statecraft.gold += float(dg)
				msg = "接受 %s 的条件：%s 离秦，得金%d" % [m._statecraft.nation_name(nid), target, dg]
			"mediate_req":
				var mr: Dictionary = m._statecraft.accept_mediation_request(p)
				msg = str(mr["msg"])
				if bool(mr["ok"]):
					m._chron_line("居中斡旋：" + msg)
	else:
		m._statecraft.add_relation(nid, -8)
		msg = "拒绝 %s 的提案，关系 -8" % m._statecraft.nation_name(nid)
		m._statecraft.proposal_queue.erase(p)  # 先腾出队列位，满 4 条时也能生成反提案
		var counter: Dictionary = m._statecraft.make_counter(p)
		if not counter.is_empty():
			msg += "；对方提出反提案：" + str(counter.get("text", ""))
	m._statecraft.record_event(nid, "diplomacy", 4.0 if accept else -4.0, "AI提案：" + kind)
	if accept:
		m._statecraft.adjust_reputation(0.5, "守信")
	else:
		m._statecraft.adjust_reputation(-1.5, "拒约")
	m._log_line("[color=#90caf9]%s[/color]" % msg)
	m._statecraft.proposal_queue.erase(p)
	m._refresh_resources()
	m._refresh_realm()
	m._refresh_army_provinces()
	m._refresh_corps()
	refresh_nations()
	refresh_proposals()
	m._check_annexation()
	m._map_view.queue_redraw()



func on_ai_counter(index: int) -> void:
	if m._statecraft == null or index < 0 or index >= m._statecraft.proposal_queue.size():
		return
	var p: Dictionary = m._statecraft.proposal_queue[index]
	var c: Dictionary = m._statecraft.player_counter(p)
	if c.is_empty():
		m._log_line("[color=#ef9a9a]已无可还价空间[/color]")
		return
	m._statecraft.proposal_queue.erase(p)
	m._statecraft.proposal_queue.append(c)
	m._log_line("[color=#90caf9]秦还价：%s[/color]" % str(c.get("text", "")))
	refresh_proposals()



func refresh_nations() -> void:
	if m._diplo_nation_select == null or m._statecraft == null:
		return
	m._diplo_nation_select.set_block_signals(true)
	m._diplo_nation_select.clear()
	var idx := 0
	var found := -1
	for nid in m._statecraft.nations.keys():
		if str(nid) == m._statecraft.player:
			continue
		if m._statecraft.province_count(str(nid)) <= 0:
			continue
		m._diplo_nation_select.add_item(m._statecraft.nation_name(str(nid)))
		m._diplo_nation_select.set_item_metadata(idx, str(nid))
		if str(nid) == m._diplo_nation:
			found = idx
		idx += 1
	if found >= 0:
		m._diplo_nation_select.select(found)
	elif idx > 0:
		m._diplo_nation_select.select(0)
		m._diplo_nation = str(m._diplo_nation_select.get_item_metadata(0))
	else:
		m._diplo_nation = ""
	m._diplo_nation_select.set_block_signals(false)
	# 调停国下拉：排除我方与当前目标国
	if m._diplo_mediator_select != null:
		m._diplo_mediator_select.set_block_signals(true)
		m._diplo_mediator_select.clear()
		var m_idx := 0
		for nid2 in m._statecraft.nations.keys():
			if str(nid2) == m._statecraft.player or str(nid2) == m._diplo_nation:
				continue
			if m._statecraft.province_count(str(nid2)) <= 0:
				continue
			var mrel: float = float(m._statecraft.get_relation(str(nid2)))
			var mtrust: float = float(m._statecraft.get_trust(str(nid2)))
			# 与 Statecraft.mediate() 实际公式/上限保持一致（0.05..0.90）
			var mchance := clampf(0.30 + mrel / 300.0 + mtrust / 300.0 + (m._statecraft.reputation - 50.0) / 300.0
				+ (0.15 if m._statecraft.is_allied(str(nid2)) else 0.0), 0.05, 0.90)
			m._diplo_mediator_select.add_item("%s（关系%d · 调停成功率 %.0f%%）" % [
				m._statecraft.nation_name(str(nid2)), mrel, mchance * 100.0])
			m._diplo_mediator_select.set_item_metadata(m_idx, str(nid2))
			m_idx += 1
		if m_idx > 0:
			m._diplo_mediator_select.select(0)
		m._diplo_mediator_select.set_block_signals(false)
	refresh_detail()



func on_nation_selected(index: int) -> void:
	if index < 0 or m._diplo_nation_select == null:
		return
	m._diplo_nation = str(m._diplo_nation_select.get_item_metadata(index))
	refresh_detail()



func refresh_detail() -> void:
	if m._diplo_detail == null or m._statecraft == null:
		return
	if m._diplo_nation == "":
		m._diplo_detail.text = "[color=#a9bac6]暂无可外交国家。[/color]"
		return
	var nid: String = m._diplo_nation
	var rel: int = m._statecraft.get_relation(nid)
	var s := "[b][color=#f0c867]%s[/color][/b]  关系 [b]%+d[/b]  占城 %d  强度 %.0f\n" % [
		m._statecraft.nation_name(nid), rel, m._statecraft.province_count(nid), m._statecraft.nation_strength(nid)
	]
	var tier: Dictionary = m._statecraft.reputation_tier()
	s += "[color=#a9bac6]我国信誉[/color] [b]%d（%s）[/b]    [color=#a9bac6]对方信任[/color] [b]%+.1f[/b]\n" % [
		int(round(m._statecraft.reputation)), str(tier.get("name", "")), m._statecraft.get_trust(nid)
	]
	var sch: Array = Statecraft.NATION_SCHOOLS.get(nid, []) as Array
	var sch_txt := "、".join(sch) if not sch.is_empty() else "未立诸子之学"
	s += "[color=#a9bac6]本土学派[/color] [b]%s[/b]  [color=#9caab5]（%s）[/color]\n" % [
		sch_txt, m._statecraft.ai_school_bonus_text(nid)
	]
	s += "[color=#9caab5]承诺：%s[/color]\n" % m._statecraft.commitment_summary(nid)
	# —— 谈判档案：完整记忆事件（最多6条，带回合与信任增减） ——
	var mem: Array = m._statecraft.memory.get(nid, []) if m._statecraft.memory.has(nid) else []
	if not mem.is_empty():
		s += "\n[b][color=#80cbc4]谈判档案[/color][/b]\n"
		for i in range(mem.size() - 1, -1, -1):
			var e: Dictionary = mem[i]
			var w := float(e.get("weight", 0.0))
			var wcol := "#81c784" if w >= 0 else "#ef9a9a"
			s += "[color=#a9bac6]第%d回合[/color] %s [color=%s]%+.0f 信任[/color]\n" % [
				int(e.get("turn", 0)), str(e.get("text", "")), wcol, w]
	if m._statecraft.is_allied(nid):
		s += "[color=#66bb6a]★ 同盟中（剩 %d 回合）[/color]  " % m._statecraft.treaty_turns("ally", nid)
	if m._statecraft.has_truce(nid):
		s += "[color=#42a5f5]信 互不侵犯中（剩 %d 回合）[/color]" % m._statecraft.treaty_turns("truce", nid)
	if m._statecraft.passages.has(nid):
		s += "  [color=#7ec893]道·许借道（剩 %d 回合）[/color]" % int(m._statecraft.passages[nid])
	if not m._statecraft.coordination.is_empty():
		s += "\n[color=#66bb6a]协同作战：%s（剩 %d 回合，攻势 +25%%）[/color]" % [
			str(m._province_by_id.get(str(m._statecraft.coordination.get("target", "")), {}).get("name", "")),
			int(m._statecraft.coordination.get("turns", 0))
		]
	s += "\n[color=#a9bac6]赠礼/联姻改善关系；结盟后请盟军可助饷；策反城池需接壤。[/color]"
	m._diplo_detail.text = s

	m._diplo_province_select.set_block_signals(true)
	m._diplo_province_select.clear()
	var pi := 0
	for p in m._statecraft.provinces:
		if str(p.get("owner", "")) == nid:
			m._diplo_province_select.add_item("城·%s%s" % [str(p.get("name", "")), " 王" if bool(p.get("cap", false)) else ""])
			m._diplo_province_select.set_item_metadata(pi, str(p.get("id", "")))
			pi += 1
	if pi > 0:
		m._diplo_province_select.select(0)
	m._diplo_province_select.set_block_signals(false)
	m._diplo_province_select.disabled = pi == 0

	m._diplo_general_select.set_block_signals(true)
	m._diplo_general_select.clear()
	var gs: Array = m._statecraft.nation_generals(nid)
	var gi := 0
	for g in gs:
		m._diplo_general_select.add_item("%s [%s]" % [str(g.get("name", "")), str(g.get("grade", ""))])
		m._diplo_general_select.set_item_metadata(gi, str(g.get("name", "")))
		gi += 1
	if gi > 0:
		m._diplo_general_select.select(0)
	m._diplo_general_select.set_block_signals(false)
	m._diplo_general_select.disabled = gi == 0



func on_action(kind: String) -> void:
	if m._statecraft == null or m._diplo_nation == "":
		return
	var r: Dictionary = {"ok": false, "msg": "无法执行"}
	match kind:
		"gift":
			r = m._statecraft.gift(m._diplo_nation)
		"alliance":
			r = m._statecraft.propose("alliance", m._diplo_nation, m._turn)
			if bool(r["ok"]) and m._warfare != null:
				m._warfare.cancel_sieges_by(m._diplo_nation)
		"truce":
			r = m._statecraft.propose("truce", m._diplo_nation, m._turn)
			if bool(r["ok"]) and m._warfare != null:
				m._warfare.cancel_sieges_by(m._diplo_nation)
		"marriage":
			r = m._statecraft.marriage(m._diplo_nation)
			if bool(r["ok"]) and m._warfare != null:
				m._warfare.cancel_sieges_by(m._diplo_nation)
		"tribute":
			r = m._statecraft.tribute(m._diplo_nation)
		"surrender":
			r = m._statecraft.surrender(m._diplo_nation)
			if bool(r["ok"]) and m._warfare != null:
				m._warfare.sanitize_player_assignments()
		"sow":
			r = m._statecraft.sow(m._diplo_nation)
		"aid":
			r = m._statecraft.aid(m._diplo_nation)
			if bool(r["ok"]) and m._warfare != null:
				var cap_pid := ""
				for p in m._statecraft.provinces:
					if str(p.get("owner", "")) == m._statecraft.player and bool(p.get("cap", false)):
						cap_pid = str(p.get("id", ""))
						break
				if cap_pid != "":
					m._warfare.add_allied(m._diplo_nation, cap_pid, 300, 5)
					r["msg"] = "%s 遣盟军 300 进驻 %s（5回合）" % [m._statecraft.nation_name(m._diplo_nation), str(m._province_by_id.get(cap_pid, {}).get("name", cap_pid))]
		"defect_province":
			var pid := ""
			if m._diplo_province_select.selected >= 0:
				pid = str(m._diplo_province_select.get_item_metadata(m._diplo_province_select.selected))
			r = m._statecraft.defect_province(m._diplo_nation, pid)
			if bool(r["ok"]) and m._warfare != null:
				m._warfare.sanitize_player_assignments()  # 献城守将若属他国，清除其任职
		"defect_general":
			var gname := ""
			if m._diplo_general_select.selected >= 0:
				gname = str(m._diplo_general_select.get_item_metadata(m._diplo_general_select.selected))
			r = m._statecraft.defect_general(m._diplo_nation, gname)
			if bool(r["ok"]) and m._warfare != null:
				m._warfare.clear_general_assignment(gname)  # 去其原主将职，防 AI 仍借其名号加成
		"passage":
			r = m._statecraft.request_passage(m._diplo_nation, m._turn)
		"mediate":
			var mid := ""
			if m._diplo_mediator_select != null and m._diplo_mediator_select.selected >= 0:
				mid = str(m._diplo_mediator_select.get_item_metadata(m._diplo_mediator_select.selected))
			r = m._statecraft.mediate(m._diplo_nation, mid)
			if bool(r["ok"]):
				m._chron_line("秦请调停：" + str(r["msg"]))
	var color := "#81c784" if bool(r["ok"]) else "#ef9a9a"
	m._log_line("[color=%s]%s[/color]" % [color, str(r["msg"])])
	m._refresh_resources()
	m._refresh_realm()
	m._refresh_army_provinces()
	m._refresh_corps()
	refresh_nations()
	if bool(r["ok"]):
		m._check_annexation()  # 劝降/策反夺其最后一城时即时记入编年并判胜
	m._map_view.queue_redraw()
	if m._selected_province != "":
		m._select_province(m._selected_province)
