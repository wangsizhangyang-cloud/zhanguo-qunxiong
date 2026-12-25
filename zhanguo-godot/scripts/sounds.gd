class_name Sounds
extends RefCounted

## 先秦乐器音效（真实采样，见 assets/audio/CREDITS.md 的来源与授权）：
## 编钟=回合/警报 · 战鼓=进攻/围城 · 鐃=行军/克城 · 埙=征兵/内政 · 瑟=外交/国策 · 柝=点击

const SFX := {
	"end_turn": "res://assets/audio/bell_end_turn.mp3",
	"alert": "res://assets/audio/bell_alert.mp3",
	"win": "res://assets/audio/nao_win.mp3",
	"lose": "res://assets/audio/drum_lose.mp3",
	"attack": "res://assets/audio/drum_attack.mp3",
	"move": "res://assets/audio/nao_move.mp3",
	"recruit": "res://assets/audio/xun_recruit.mp3",
	"build": "res://assets/audio/xun_build.mp3",
	"diplomacy": "res://assets/audio/qin_diplomacy.mp3",
	"focus": "res://assets/audio/qin_focus.mp3",
	"click": "res://assets/audio/tuo_click.mp3",
	"select": "res://assets/audio/tuo_select.mp3",
	"siege": "res://assets/audio/drum_siege.mp3",
}

## 国风战曲（Pixabay 免版权，尾首交叉淡化处理为无缝循环）：
## war=主地图 · menu=选国/菜单 · siege=围城/紧张 · victory=结局/凯旋
const MUSIC := {
	"war": "res://assets/audio/bgm_warStates.mp3",
	"menu": "res://assets/audio/bgm_menu.mp3",
	"siege": "res://assets/audio/bgm_siege.mp3",
	"victory": "res://assets/audio/bgm_victory.mp3",
}

const MUSIC_DEFAULT := "war"

static var _cache: Dictionary = {}
static var _mute := false
static var _music_player: AudioStreamPlayer = null
static var _music_on := true
static var _music_key := MUSIC_DEFAULT


static func play_music(track := "", volume_db := -13.0) -> void:
	# 换曲时直接热切换；同曲只调音量
	if track == "":
		track = _music_key
	var eff_db := volume_db if _music_on else -60.0
	if _music_player != null and is_instance_valid(_music_player):
		if track == _music_key:
			_music_player.volume_db = eff_db
			return
		_music_player.queue_free()
		_music_player = null
	_music_key = track
	var tree := Engine.get_main_loop()
	if tree == null or tree.root == null:
		return
	var path: String = MUSIC.get(track, MUSIC[MUSIC_DEFAULT])
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamWAV:
		# 循环整段（帧数 = 数据长度 / 每帧字节数）
		var w := stream as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.data.size() / 2)  # 16-bit mono: 每帧 2 字节
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = stream
	_music_player.volume_db = eff_db
	tree.root.add_child.call_deferred(_music_player)
	var start := func() -> void:
		if _music_player != null and is_instance_valid(_music_player):
			_music_player.play()
	start.call_deferred()


static func music_track() -> String:
	return _music_key


static func music_on() -> bool:
	return _music_on


static func toggle_music() -> bool:
	_music_on = not _music_on
	if _music_player != null and is_instance_valid(_music_player):
		if _music_on:
			_music_player.volume_db = -13.0
			if not _music_player.playing:
				_music_player.play()
		else:
			_music_player.volume_db = -60.0
	return _music_on


static func play(action: String, volume_db := -6.0) -> void:
	if _mute or not SFX.has(action):
		return
	var tree := Engine.get_main_loop()
	if tree == null or tree.root == null:
		return
	var path: String = SFX[action]
	var stream: AudioStream = _cache.get(path)
	if stream == null:
		if not ResourceLoader.exists(path):
			return
		stream = load(path)
		if stream == null:
			return
		_cache[path] = stream
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.finished.connect(p.queue_free)
	# 场景建立期间 add_child 会被拒绝，统一延迟一帧再入树播放
	var add_and_play := func() -> void:
		if is_instance_valid(p) and tree.root != null:
			tree.root.add_child(p)
			p.play()
	add_and_play.call_deferred()


static func set_mute(v: bool) -> void:
	_mute = v


static func is_mute() -> bool:
	return _mute
