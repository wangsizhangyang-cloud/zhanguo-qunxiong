extends SceneTree

## 无头自检：城邑层数据 + 地图渲染 + 省详情显示城邑史料

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	# 1) 数据：50 城挂到 31 省，每城必有证据与出处
	var total := 0
	var no_ev := 0
	for p in main._map_view._provinces:
		for c in p.get("cities", []):
			total += 1
			if str(c.get("evidence", "")) == "" or str(c.get("cite", "")) == "":
				no_ev += 1
	print("cities_total=", total, " missing_evidence=", no_ev)

	# 2) 地图渲染（含城邑层）不报错
	main._map_view.set_selection("chenggao", [])
	await process_frame
	print("map_render_ok=", main._map_view._selected_id == "chenggao")

	# 3) 省详情显示城邑史料
	var bb = main._province_bbcode({"id": "chenggao", "name": "成皋·荥阳", "owner": "HAN",
		"terrain": "山地", "prod": {"gold": 5, "food": 4}, "lon": 113.4, "lat": 34.85,
		"cells": 4, "cities": [
			{"name": "成皋", "type": "关塞", "state": "HAN", "evidence": "秦拔我城皋、荥阳",
			 "cite": "《史记·韩世家》", "note": ""},
			{"name": "荥阳", "type": "郡城", "state": "HAN", "evidence": "秦拔我城皋、荥阳",
			 "cite": "《史记·韩世家》", "note": ""}]}, [])
	print("detail_city=", bb.contains("成皋"), bb.contains("秦拔我城皋、荥阳"), bb.contains("史记·韩世家"))
	quit()
