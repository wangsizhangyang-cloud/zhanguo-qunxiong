extends SceneTree

## 静态数据完整性自检：省/兵种/武将/文官/城邑/国策树 交叉引用无悬空、字典键唯一、邻接对称。

func _init() -> void:
	var ok := true
	var fails: Array = []

	var map = _load_json("res://data/provinces.json")
	var units = _load_json("res://data/units.json")
	var gens = _load_json("res://data/generals.json")
	var offs = _load_json("res://data/officials.json")
	var cities_doc = _load_json("res://data/cities.json")
	if not (map is Dictionary) or not (units is Array) or not (gens is Array) \
			or not (offs is Array) or not (cities_doc is Dictionary):
		print("LOAD_JSON_FAIL")
		quit(1)
		return

	var nations: Dictionary = map.get("nations", {})
	var provs: Array = map.get("provinces", [])
	var adj: Dictionary = map.get("adj", {})
	var nids := {}
	for nid in nations.keys():
		nids[str(nid)] = true

	# ---------- 省 ----------
	var pids := {}
	var city_total := 0
	for p in provs:
		var pid := str(p.get("id", ""))
		if pid == "" or pids.has(pid):
			fails.append("prov_id:" + pid)
		pids[pid] = true
		if not nids.has(str(p.get("owner", ""))):
			fails.append("prov_owner:" + pid)
		var c: Array = p.get("centroid", [])
		if c.size() != 2:
			fails.append("prov_centroid:" + pid)
		if not adj.has(pid):
			fails.append("prov_adj_missing:" + pid)
		for city in p.get("cities", []):
			city_total += 1
			if str(city.get("name", "")) == "" or (city.get("pos", []) as Array).size() != 2 \
					or not city.has("evidence") or not city.has("cite"):
				fails.append("city_fields:" + pid + "/" + str(city.get("name", "")))
	if provs.size() != 87:
		fails.append("prov_count:%d" % provs.size())
	if city_total != int(cities_doc.get("count", -1)):
		fails.append("cities_count:%d/%d" % [city_total, int(cities_doc.get("count", -1))])
	for a in adj.keys():
		for b in (adj[a] as Array):
			if not (adj.get(str(b), []) as Array).has(str(a)):
				fails.append("adj_asym:%s-%s" % [a, b])
			if not pids.has(str(a)) or not pids.has(str(b)):
				fails.append("adj_bad_prov:%s-%s" % [a, b])

	# ---------- 兵种 ----------
	var allowed_classes := ["盾兵", "长矛兵", "弓兵", "骑兵", "骑射兵", "战车兵", "工兵", "杂兵", "水师", "亲卫死士"]
	var unit_ids := {}
	var unit_names := {}
	for u in units:
		var uid := int(u.get("id", -1))
		var uname := str(u.get("name", ""))
		if uid < 0 or unit_ids.has(uid):
			fails.append("unit_id:" + uname)
		unit_ids[uid] = true
		if uname == "" or unit_names.has(uname):
			fails.append("unit_name:" + uname)
		unit_names[uname] = true
		if not allowed_classes.has(str(u.get("unit_class", ""))):
			fails.append("unit_class:" + uname)
		var av: Array = u.get("available_to", [])
		if av.is_empty():
			fails.append("unit_avail_empty:" + uname)
		for a in av:
			if str(a) != "all" and not nids.has(str(a)):
				fails.append("unit_avail:" + uname + "/" + str(a))
		for key in ["attack", "defense", "mobility", "ranged", "endurance", "cost_eff"]:
			if not u.has(key):
				fails.append("unit_stat:" + uname + "/" + key)
		if str(u.get("citations", "")) == "" or str(u.get("rationale", "")) == "":
			fails.append("unit_cite:" + uname)
		var img := str(u.get("img_local", ""))
		if img != "" and not FileAccess.file_exists(img):
			fails.append("unit_img:" + uname)
	if units.size() != 18:
		fails.append("unit_count:%d" % units.size())

	# ---------- 武将 / 文官 ----------
	var gen_names := {}
	for g in gens:
		var gn := str(g.get("name", ""))
		if gn == "" or gen_names.has(gn):
			fails.append("gen_name:" + gn)
		gen_names[gn] = true
		if str(g.get("state", "")) == "" or not g.has("overall"):
			fails.append("gen_fields:" + gn)
		var gimg := str(g.get("img_local", ""))
		if gimg != "" and not FileAccess.file_exists(gimg):
			fails.append("gen_img:" + gn)
	if gens.size() != 190:
		fails.append("gen_count:%d" % gens.size())

	var off_names := {}
	for o in offs:
		var on := str(o.get("name", ""))
		if on == "" or off_names.has(on):
			fails.append("off_name:" + on)
		off_names[on] = true
		if not pids.has(str(o.get("home_prov", ""))):
			fails.append("off_home:" + on)
		if str(o.get("grade", "")) == "":
			fails.append("off_grade:" + on)
	if offs.size() != 47:
		fails.append("off_count:%d" % offs.size())

	# ---------- 国策树 ----------
	var tree_ids := {}
	for n in FocusTree.TREE:
		var nid := str(n.get("id", ""))
		if nid == "" or tree_ids.has(nid):
			fails.append("focus_id:" + nid)
		tree_ids[nid] = true
		if str(n.get("school", "")) != "" and not FocusTree.ALL_SCHOOLS.has(str(n.get("school", ""))):
			fails.append("focus_school:" + nid)
		for rq in (n.get("req", []) as Array):
			if not tree_ids.has(str(rq)) and not _tree_has(str(rq)):
				fails.append("focus_req:" + nid + "/" + str(rq))
	for nid2 in Statecraft.NATION_SCHOOLS.keys():
		if not nids.has(str(nid2)):
			fails.append("nation_school_nid:" + str(nid2))
		for s in (Statecraft.NATION_SCHOOLS[nid2] as Array):
			if not FocusTree.ALL_SCHOOLS.has(str(s)):
				fails.append("nation_school:" + str(nid2) + "/" + str(s))

	# ---------- Web 打包字体子集覆盖 ----------
	# 新增 UI 文案若引入子集外字符，Web 端会现豆腐块；这里静态扫描脚本+数据并对照字体 cmap。
	var font = load("res://assets/fonts/NotoSansSC-Bold-Sub.otf")
	if font == null:
		fails.append("font_load")
	else:
		var supported: String = font.get_supported_chars()
		var has := {}
		for i in range(supported.length()):
			has[supported.unicode_at(i)] = true
		var allowed_missing := [0xfeff]  # 仅放行 UTF-8 BOM（非可见字符）
		var miss: Array = []
		for dir_path in ["res://scripts", "res://data"]:
			for fn in DirAccess.get_files_at(dir_path):
				if not (fn.ends_with(".gd") or fn.ends_with(".json")):
					continue
				var txt := FileAccess.get_file_as_string(dir_path + "/" + fn)
				for i in range(txt.length()):
					var code := txt.unicode_at(i)
					if code > 31 and not has.has(code) and not allowed_missing.has(code) and not miss.has(code):
						miss.append(code)
		if not miss.is_empty():
			fails.append("font_missing:%d:%s" % [miss.size(), str(miss.slice(0, 12))])

	if not fails.is_empty():
		ok = false
		print("FAILS=", fails.slice(0, 20), " total=", fails.size())
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)


func _tree_has(id: String) -> bool:
	for n in FocusTree.TREE:
		if str(n.get("id", "")) == id:
			return true
	return false


func _load_json(path: String):
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	return JSON.parse_string(f.get_as_text())
