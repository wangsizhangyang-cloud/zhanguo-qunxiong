extends SceneTree

## 工具脚本（非 test_ 前缀，不进入回归轮换）：为 data/units.json 中缺图兵种
## 用 UnitIcons 程序化图标补 assets/units/<id>.png。

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var f := FileAccess.open("res://data/units.json", FileAccess.READ)
	if f == null:
		push_error("units.json missing")
		quit(1)
		return
	var units = JSON.parse_string(f.get_as_text())
	if not (units is Array):
		push_error("units.json parse failed")
		quit(1)
		return
	var wrote := 0
	for u in units:
		var rel := str(u.get("img_local", ""))
		if rel == "" or FileAccess.file_exists(rel):
			continue
		var tex := UnitIcons.icon(int(u.get("id", 0)), str(u.get("category", "")))
		var img := tex.get_image()
		var err := img.save_png(ProjectSettings.globalize_path(rel))
		if err == OK:
			wrote += 1
			print("wrote ", rel)
		else:
			print("FAILED ", rel, " err=", err)
	print("generated=", wrote)
	quit(0 if wrote >= 0 else 1)
