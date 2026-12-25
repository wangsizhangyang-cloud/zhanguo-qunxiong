extends SceneTree

## 音频资源自检：全部 SFX/MUSIC 路径可加载，MP3 可循环
func _init() -> void:
	var sd := load("res://scripts/sounds.gd")
	var fails: Array[String] = []
	for key in sd.SFX:
		var path: String = sd.SFX[key]
		if not ResourceLoader.exists(path) or load(path) == null:
			fails.append("sfx:" + key)
	for key in sd.MUSIC:
		var path2: String = sd.MUSIC[key]
		if not ResourceLoader.exists(path2) or load(path2) == null:
			fails.append("music:" + key)
	var bgm := load(sd.MUSIC["war"])
	if bgm is AudioStreamMP3:
		(bgm as AudioStreamMP3).loop = true
	else:
		fails.append("bgm_not_mp3")
	if fails.is_empty():
		print("AUDIO CHECK PASS")
	else:
		print("AUDIO CHECK FAIL: ", fails)
	quit(0 if fails.is_empty() else 1)
