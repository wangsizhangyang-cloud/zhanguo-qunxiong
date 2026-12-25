extends SceneTree

## 真实 GUI 输入管线自检：经 Input.parse_input_event 走完整 Viewport 路由。
## 判定「事件到达地图」而非特定省份：province_clicked 信号触发 / zoom 增大 / pan 变化。
## 点击点自适应地图矩形，带重试（省份边界上偶发命中差分）。

var clicked_province := ""

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1440, 900))
	var main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if main._nation_overlay != null:
		main._nation_overlay.queue_free()
		main._nation_overlay = null
	main._apply_player("QIN", false)
	await process_frame
	await process_frame
	if main._tut_overlay != null:
		main._tut_overlay.visible = false
	await process_frame
	var mv = main._map_view
	mv.province_clicked.connect(func(id: String) -> void: clicked_province = id)
	var base_zoom: float = mv._zoom
	var gr: Rect2 = mv.get_global_rect()

	# --- 点击：重试最多 4 个点位 ---
	var click_ok := false
	for off in [Vector2(0, 0), Vector2(-50, 30), Vector2(50, 30), Vector2(110, -30), Vector2(-90, 70)]:
		var pt: Vector2 = gr.get_center() + off
		var prov: String = mv._province_at(pt - gr.position)
		if prov == "":
			continue
		clicked_province = ""
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		ev.position = pt
		ev.global_position = pt
		Input.parse_input_event(ev)
		var ev2 := InputEventMouseButton.new()
		ev2.button_index = MOUSE_BUTTON_LEFT
		ev2.pressed = false
		ev2.position = pt
		ev2.global_position = pt
		Input.parse_input_event(ev2)
		await process_frame
		await process_frame
		print("try off=", off, " prov=", prov, " clicked=", clicked_province)
		if clicked_province != "":
			click_ok = true
			break
	print("CLICK_OK=", click_ok)

	# --- 滚轮：重试 ---
	var wheel_ok := false
	for i in range(3):
		var w1 := InputEventMouseButton.new()
		w1.button_index = MOUSE_BUTTON_WHEEL_UP
		w1.pressed = true
		w1.position = gr.get_center()
		w1.global_position = gr.get_center()
		Input.parse_input_event(w1)
		await process_frame
		await process_frame
		if mv._zoom > base_zoom:
			wheel_ok = true
			break
	print("WHEEL_OK=", wheel_ok, " zoom=", mv._zoom)

	# --- 中键拖动：重试 ---
	var pan_ok := false
	for i in range(3):
		var pan_before: Vector2 = mv._pan
		var p0: Vector2 = gr.get_center() + Vector2(60, 40)
		var md := InputEventMouseButton.new()
		md.button_index = MOUSE_BUTTON_MIDDLE
		md.pressed = true
		md.position = p0
		md.global_position = p0
		Input.parse_input_event(md)
		var mm := InputEventMouseMotion.new()
		mm.position = p0 + Vector2(-70, -45)
		mm.global_position = p0 + Vector2(-70, -45)
		mm.relative = Vector2(-70, -45)
		Input.parse_input_event(mm)
		var mu := InputEventMouseButton.new()
		mu.button_index = MOUSE_BUTTON_MIDDLE
		mu.pressed = false
		mu.position = p0 + Vector2(-70, -45)
		mu.global_position = p0 + Vector2(-70, -45)
		Input.parse_input_event(mu)
		await process_frame
		await process_frame
		if (mv._pan - pan_before).length() > 1.0:
			pan_ok = true
			break
	print("PAN_OK=", pan_ok)

	# --- 文明式交互：左键选城同步指令卡 + 右键邻省调兵 ---
	main._select_province("xianyang")
	var adj_list: Array = main._provinces_data.get("adj", {}).get("xianyang", [])
	var friend_target := ""
	for q in adj_list:
		if str(main._province_by_id.get(str(q), {}).get("owner", "")) == "QIN":
			friend_target = str(q)
			break
	var civ_move_ok := false
	if friend_target != "":
		var before_tr := int(main._warfare.army_at(friend_target).get("troops", 0))
		main._on_map_province_right_clicked(friend_target)
		var after_tr := int(main._warfare.army_at(friend_target).get("troops", 0))
		civ_move_ok = after_tr > before_tr and main._selected_province == friend_target
	print("CIV_RIGHT_MOVE_OK=", civ_move_ok)

	var all_ok: bool = click_ok and wheel_ok and pan_ok and civ_move_ok
	print("PASS" if all_ok else "FAIL")
	quit(0 if all_ok else 1)
