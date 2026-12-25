extends SceneTree

## 无头自检：MapView 省索引 O(1) 查找 / 悬停清理 / 首帧 center_on 布局基准

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var mv = main._map_view
	var ok := true

	# 1) 索引与 _provinces 一致
	var first_id := str(main._provinces[0].get("id", ""))
	var last_id := str(main._provinces[main._provinces.size() - 1].get("id", ""))
	var idx_ok: bool = mv._province_index(first_id) == 0 \
		and mv._province_index(last_id) == main._provinces.size() - 1 \
		and mv._province_index("__missing__") == -1
	print("INDEX_OK=", idx_ok)
	ok = ok and idx_ok

	# 2) 离开地图清悬停态（tooltip/高亮不残留）
	mv._hover_id = first_id
	mv._hover_btn = "in"
	mv._hover_t = 0.5
	mv.clear_hover()
	var hover_ok: bool = mv._hover_id == "" and mv._hover_btn == "" and mv._hover_t == 0.0
	print("HOVER_CLEAR_OK=", hover_ok)
	ok = ok and hover_ok

	# 3) 首帧绘制前调用 center_on 也能算对缩放与平移
	mv.size = Vector2(900, 600)
	mv._scale = 1.0
	mv._offset = Vector2.ZERO
	mv._zoom = 1.0
	mv._pan = Vector2.ZERO
	mv.center_on(first_id, 2.0)
	var center_ok: bool = absf(mv._zoom - 2.0) < 0.001 \
		and is_finite(mv._pan.x) and is_finite(mv._pan.y) and mv._scale > 0.0
	print("CENTER_OK=", center_ok, " zoom=", mv._zoom, " scale=", mv._scale)
	ok = ok and center_ok

	# 4) _update_layout 在零尺寸下安全返回 false
	mv.size = Vector2.ZERO
	var zero_ok: bool = not mv._update_layout()
	print("ZERO_SIZE_SAFE=", zero_ok)
	ok = ok and zero_ok

	main.queue_free()
	await process_frame
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
