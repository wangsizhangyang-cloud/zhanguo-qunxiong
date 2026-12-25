extends SceneTree

## 无头自检：第三方调停

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var sc = main._statecraft
	sc.gold = 1000.0
	var rel0: int = sc.get_relation("CHU")
	var before: float = float(sc.ai_stability.get("ZHAO", 50.0))
	var r: Dictionary = sc.mediate("CHU", "ZHAO")
	print("mediate=", r)
	print("rel=", sc.get_relation("CHU"), " (was ", rel0, ")")
	# 无效参数
	var r2: Dictionary = sc.mediate("CHU", "CHU")
	print("self_block=", not bool(r2.get("ok", true)))
	var r3: Dictionary = sc.mediate("CHU", "XXX")
	print("bad_block=", not bool(r3.get("ok", true)))
	# 金钱扣减
	print("gold_spent=", sc.gold <= 880.0)
	quit()
