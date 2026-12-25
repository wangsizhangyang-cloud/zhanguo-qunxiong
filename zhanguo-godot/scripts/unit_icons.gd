class_name UnitIcons
## 兵种图标工厂（钢铁雄心4风格：扁平剪影 + 类别配色）
## 运行时用光栅化画出 64x64 的剪影图标，按兵种特点设计：
## 车战=战车、步战=持兵卒、骑战=骑射、远程=弩、水战=舟、特种=双剑、技术=云梯工具。

const SIZE := 64
const BG_ALPHA := 0.0

# 类别 -> 主色（HOI4 式图标微着色）
const CAT_COLOR := {
	"车战": Color("#c9a86a"),
	"步战": Color("#d8dee4"),
	"步战·精锐": Color("#f0c867"),
	"步战·敢死": Color("#d98b6a"),
	"辎重·杂役": Color("#9aa5ad"),
	"骑战": Color("#8fc79a"),
	"远程": Color("#7fa8d9"),
	"水战": Color("#6fb3c9"),
	"特种": Color("#d97a7a"),
	"技术": Color("#b39ddb"),
}

static var _cache: Dictionary = {}
static var _img: Image = null


static func _pts(arr: Array) -> Array:
	return arr


static func icon(unit_id: int, category: String = "") -> Texture2D:
	var key := "%d_%s" % [unit_id, category]
	if _cache.has(key):
		return _cache[key]
	var col: Color = CAT_COLOR.get(category, Color("#d8dee4"))
	_img = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	_draw_icon(unit_id, col)
	var tex := ImageTexture.create_from_image(_img)
	_cache[key] = tex
	return tex


# ---------- 光栅化基础 ----------

static func _px(x: float, y: float, c: Color, r: float = 0.7) -> void:
	if r <= 0.7:
		if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
			return
		_img.set_pixel(int(x), int(y), c)
		return
	for iy in range(int(y - r), int(y + r) + 1):
		for ix in range(int(x - r), int(x + r) + 1):
			if ix < 0 or iy < 0 or ix >= SIZE or iy >= SIZE:
				continue
			if float(ix - x) * (ix - x) + float(iy - y) * (iy - y) <= r * r:
				_img.set_pixel(ix, iy, c)


static func _clamp_v(v: Vector2) -> Vector2:
	return Vector2(clampf(v.x, 0.0, float(SIZE - 1)), clampf(v.y, 0.0, float(SIZE - 1)))


static func _line(a: Vector2, b: Vector2, c: Color, w: float = 2.0) -> void:
	var d := b - a
	var n := int(d.length()) * 2 + 1
	for i in range(n + 1):
		_px(a.x + d.x * i / n, a.y + d.y * i / n, c, w * 0.5)


static func _circle(cen: Vector2, r: float, c: Color, hollow := false) -> void:
	for iy in range(int(cen.y - r) - 1, int(cen.y + r) + 2):
		for ix in range(int(cen.x - r) - 1, int(cen.x + r) + 2):
			if ix < 0 or iy < 0 or ix >= SIZE or iy >= SIZE:
				continue
			var dd := Vector2(ix - cen.x, iy - cen.y).length()
			if hollow:
				if abs(dd - r) <= 1.0:
					_img.set_pixel(ix, iy, c)
			elif dd <= r:
				_img.set_pixel(ix, iy, c)


static func _poly(pts: Array, c: Color) -> void:
	# 扫描线 + 奇偶规则填充
	var miny := int(pts[0].y)
	var maxy := int(pts[0].y)
	for p in pts:
		miny = mini(miny, int(p.y))
		maxy = maxi(maxy, int(p.y))
	for iy in range(maxi(0, miny), mini(SIZE - 1, maxy) + 1):
		var xs: Array = []
		var y := iy + 0.5
		for i in range(pts.size()):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			if (a.y <= y and b.y > y) or (b.y <= y and a.y > y):
				xs.append(a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		for k in range(0, xs.size() - 1, 2):
			for ix in range(max(0, int(xs[k]) - 1), min(SIZE, int(xs[k + 1]) + 2)):
				if ix >= 0 and iy >= 0 and ix < SIZE and iy < SIZE:
					_img.set_pixel(ix, iy, c)
	# 描轮廓防锯齿孔
	for i in range(pts.size()):
		_line(pts[i], pts[(i + 1) % pts.size()], c, 1.6)


static func _arc(cen: Vector2, r: float, a0: float, a1: float, c: Color, w := 2.0) -> void:
	var n := 24
	for i in range(n + 1):
		var a := deg_to_rad(lerpf(a0, a1, float(i) / n))
		_px(cen.x + cos(a) * r, cen.y + sin(a) * r, c, w * 0.5)


# ---------- 各兵种剪影（64x64，y 向下） ----------

static func _person(c: Color, hx: float, hy: float, lean := 0.0) -> void:
	# 头 + 躯干 + 双腿的通用小人剪影
	_circle(Vector2(hx, hy), 3.4, c)
	_line(Vector2(hx, hy + 3.0), Vector2(hx + lean, hy + 15.0), c, 3.6)
	_line(Vector2(hx + lean, hy + 15.0), Vector2(hx + lean - 4.0, hy + 25.0), c, 3.0)
	_line(Vector2(hx + lean, hy + 15.0), Vector2(hx + lean + 4.0, hy + 25.0), c, 3.0)


static func _draw_icon(id: int, c: Color) -> void:
	match id:
		1: _chariot_heavy(c)      # 车兵：驷马戎车
		2: _chariot_light(c)      # 轻车：驰车
		3: _foot_spear(c)         # 车下属徒：持戈徒兵
		4: _duelist(c)            # 齐技击：双剑散斗
		5: _wei_zu(c)             # 魏武卒：重甲大盾长杆
		6: _qin_rui(c)            # 秦锐士：斧钺锐士
		7: _wei_wushi(c)          # 魏武士：举剑
		8: _cangtou(c)            # 魏苍头军：青头巾+军旗
		9: _fenji(c)              # 魏奋击：冲锋敢死
		10: _porter(c)            # 魏厮徒：挑担辎重
		11: _cavalry(c)           # 胡服骑兵：骑射
		12: _crossbow(c)          # 韩强弩
		13: _navy(c)              # 舟师
		14: _junzi(c)             # 越君子军：亲军死士
		15: _engineer(c)          # 工兵：云梯器械
		16: _cavalry_charge(c)    # 代地边骑：持戟冲骑
		17: _wang_chariot(c)      # 乘广王卒：楚王车+车右
		18: _border_guard(c)      # 塞上戍卒：大盾戍卒


static func _cavalry_charge(c: Color) -> void:
	_cavalry(c)
	# 长戟前指
	_line(Vector2(40, 22), Vector2(60, 12), c, 2.4)
	_poly(_pts([Vector2(60, 12), Vector2(56, 20), Vector2(64, 16)]), c)


static func _wang_chariot(c: Color) -> void:
	_chariot_heavy(c)
	# 王旗
	_line(Vector2(32, 30), Vector2(32, 8), c, 2.0)
	_poly(_pts([Vector2(32, 8), Vector2(44, 11), Vector2(32, 15)]), c)


static func _border_guard(c: Color) -> void:
	# 大盾
	_poly(_pts([Vector2(14, 24), Vector2(30, 22), Vector2(30, 52), Vector2(14, 54)]), c)
	_line(Vector2(22, 24), Vector2(22, 54), c, 1.4)
	_person(c, 42, 22)
	_line(Vector2(46, 26), Vector2(46, 46), c, 2.2)


static func _chariot_heavy(c: Color) -> void:
	# 车舆 + 两轮 + 车辕 + 戈
	_poly(_pts([Vector2(10, 30), Vector2(54, 30), Vector2(50, 40), Vector2(14, 40)]), c)
	_circle(Vector2(18, 44), 6.0, c, true)
	_circle(Vector2(46, 44), 6.0, c, true)
	_line(Vector2(18, 44), Vector2(18, 44), c)
	_line(Vector2(32, 40), Vector2(32, 50), c, 2.5)
	_line(Vector2(32, 50), Vector2(52, 52), c, 2.5)  # 辕
	_line(Vector2(16, 30), Vector2(10, 12), c, 2.5)  # 戈杆
	_poly(_pts([Vector2(10, 12), Vector2(18, 10), Vector2(12, 4)]), c)
	_circle(Vector2(28, 22), 3.2, c)  # 甲士


static func _chariot_light(c: Color) -> void:
	_poly(_pts([Vector2(18, 32), Vector2(48, 32), Vector2(45, 40), Vector2(21, 40)]), c)
	_circle(Vector2(24, 44), 5.0, c, true)
	_circle(Vector2(44, 44), 5.0, c, true)
	_line(Vector2(48, 40), Vector2(58, 48), c, 2.2)
	_line(Vector2(20, 32), Vector2(16, 16), c, 2.2)
	_poly(_pts([Vector2(16, 16), Vector2(22, 14), Vector2(18, 9)]), c)
	# 速度线
	_line(Vector2(4, 36), Vector2(12, 36), c, 1.6)
	_line(Vector2(2, 42), Vector2(10, 42), c, 1.6)
	_line(Vector2(4, 48), Vector2(12, 48), c, 1.6)


static func _foot_spear(c: Color) -> void:
	_person(c, 30, 14)
	# 长戈斜持
	_line(Vector2(44, 6), Vector2(22, 44), c, 2.4)
	_poly(_pts([Vector2(44, 6), Vector2(51, 4), Vector2(46, -1)]), c)
	# 圆盾
	_circle(Vector2(37, 26), 5.5, c, true)
	_line(Vector2(37, 26), Vector2(37, 26), c)


static func _duelist(c: Color) -> void:
	_person(c, 30, 13)
	# 交叉双剑
	_line(Vector2(18, 8), Vector2(44, 40), c, 2.2)
	_line(Vector2(44, 8), Vector2(18, 40), c, 2.2)
	_line(Vector2(21, 11), Vector2(27, 18), c, 3.2)  # 护手
	_line(Vector2(41, 11), Vector2(35, 18), c, 3.2)


static func _wei_zu(c: Color) -> void:
	# 重甲武卒：大盾 + 长戟
	_person(c, 30, 12)
	_poly(_pts([Vector2(20, 22), Vector2(36, 22), Vector2(36, 42), Vector2(28, 46), Vector2(20, 42)]), c)
	_line(Vector2(46, 8), Vector2(46, 48), c, 2.4)   # 戟杆
	_poly(_pts([Vector2(46, 8), Vector2(54, 12), Vector2(46, 18)]), c)  # 戟刃
	_poly(_pts([Vector2(40, 14), Vector2(46, 12), Vector2(46, 20)]), c)  # 戈钩


static func _qin_rui(c: Color) -> void:
	_person(c, 26, 12)
	# 斧钺
	_line(Vector2(42, 6), Vector2(42, 50), c, 2.4)
	_poly(_pts([Vector2(42, 6), Vector2(54, 12), Vector2(54, 24), Vector2(42, 20)]), c)
	_circle(Vector2(48, 14), 2.6, c, true)
	# 头盔
	_arc(Vector2(26, 12), 5.0, 180, 360, c, 2.2)


static func _wei_wushi(c: Color) -> void:
	_person(c, 28, 14, 2.0)
	# 举剑
	_line(Vector2(34, 24), Vector2(48, 8), c, 2.4)
	_poly(_pts([Vector2(48, 8), Vector2(52, 2), Vector2(44, 6)]), c)
	_line(Vector2(36, 22), Vector2(41, 27), c, 3.2)
	# 短盾
	_poly(_pts([Vector2(18, 26), Vector2(28, 26), Vector2(28, 40), Vector2(23, 43), Vector2(18, 40)]), c)


static func _cangtou(c: Color) -> void:
	_person(c, 38, 16)
	# 青巾：头上带
	_line(Vector2(34, 13), Vector2(42, 13), c, 2.6)
	# 军旗
	_line(Vector2(12, 8), Vector2(12, 52), c, 2.2)
	_poly(_pts([Vector2(12, 8), Vector2(34, 15), Vector2(12, 24)]), c)


static func _fenji(c: Color) -> void:
	# 敢死冲锋：前倾 + 突刺剑 + 动势线
	_person(c, 24, 16, 6.0)
	_line(Vector2(30, 24), Vector2(56, 20), c, 2.4)
	_poly(_pts([Vector2(56, 20), Vector2(62, 19), Vector2(56, 25)]), c)
	_line(Vector2(4, 20), Vector2(14, 20), c, 1.6)
	_line(Vector2(2, 28), Vector2(12, 28), c, 1.6)
	_line(Vector2(4, 36), Vector2(14, 36), c, 1.6)


static func _porter(c: Color) -> void:
	# 辎重厮徒：挑担两囊
	_person(c, 30, 16, 2.0)
	_line(Vector2(12, 24), Vector2(50, 24), c, 2.2)  # 扁担
	_poly(_pts([Vector2(14, 24), Vector2(24, 24), Vector2(23, 40), Vector2(15, 40)]), c)
	_poly(_pts([Vector2(40, 24), Vector2(50, 24), Vector2(49, 40), Vector2(41, 40)]), c)


static func _cavalry(c: Color) -> void:
	# 胡服骑射：马 + 骑手 + 弓
	var c2 := c
	# 马身
	_poly(_pts([Vector2(14, 34), Vector2(50, 32), Vector2(52, 40), Vector2(12, 42)]), c2)
	_line(Vector2(16, 42), Vector2(14, 54), c2, 2.4)
	_line(Vector2(24, 42), Vector2(22, 54), c2, 2.4)
	_line(Vector2(42, 40), Vector2(44, 54), c2, 2.4)
	_line(Vector2(48, 40), Vector2(52, 54), c2, 2.4)
	# 颈与头
	_poly(_pts([Vector2(48, 34), Vector2(56, 22), Vector2(60, 26), Vector2(52, 38)]), c2)
	# 骑手
	_circle(Vector2(30, 18), 3.4, c2)
	_line(Vector2(30, 21), Vector2(30, 32), c2, 3.4)
	_line(Vector2(30, 26), Vector2(42, 18), c2, 2.0)  # 引弓臂
	_arc(Vector2(46, 18), 10.0, 90, 270, c2, 2.0)     # 弓
	_line(Vector2(34, 18), Vector2(56, 18), c2, 1.4)  # 箭


static func _crossbow(c: Color) -> void:
	# 强弩：弩身 + 弓臂 + 箭
	_poly(_pts([Vector2(8, 30), Vector2(44, 28), Vector2(44, 36), Vector2(8, 38)]), c)
	_arc(Vector2(46, 32), 14.0, 60, 300, c, 2.4)      # 弓臂前张
	_line(Vector2(44, 32), Vector2(60, 32), c, 1.8)   # 箭
	_poly(_pts([Vector2(60, 32), Vector2(64, 30), Vector2(64, 34)]), c)
	_line(Vector2(20, 36), Vector2(14, 50), c, 2.2)   # 悬刀（扳机）


static func _navy(c: Color) -> void:
	# 舟师：战船 + 帆 + 桨
	_poly(_pts([Vector2(6, 38), Vector2(58, 38), Vector2(50, 50), Vector2(14, 50)]), c)
	_line(Vector2(32, 38), Vector2(32, 12), c, 2.2)   # 桅
	_poly(_pts([Vector2(34, 12), Vector2(52, 22), Vector2(34, 30)]), c)  # 帆
	_line(Vector2(20, 44), Vector2(10, 40), c, 1.6)   # 桨
	_line(Vector2(26, 46), Vector2(14, 44), c, 1.6)
	_line(Vector2(6, 56), Vector2(16, 56), c, 1.6)
	_line(Vector2(22, 60), Vector2(34, 60), c, 1.6)


static func _junzi(c: Color) -> void:
	# 越君子军：中央立剑 + 双侧小剑
	_line(Vector2(32, 10), Vector2(32, 50), c, 3.0)
	_poly(_pts([Vector2(32, 6), Vector2(35, 12), Vector2(32, 14), Vector2(29, 12)]), c)
	_line(Vector2(26, 18), Vector2(38, 18), c, 3.0)   # 剑格
	_circle(Vector2(32, 54), 2.6, c, true)            # 剑首环
	_line(Vector2(18, 22), Vector2(10, 44), c, 2.0)
	_line(Vector2(46, 22), Vector2(54, 44), c, 2.0)


static func _engineer(c: Color) -> void:
	# 工兵：云梯 + 锹
	_line(Vector2(14, 10), Vector2(14, 54), c, 2.2)
	_line(Vector2(28, 10), Vector2(28, 54), c, 2.2)
	for i in range(6):
		_line(Vector2(14, 14 + i * 8), Vector2(28, 14 + i * 8), c, 1.8)
	_line(Vector2(44, 54), Vector2(56, 30), c, 2.2)   # 锹柄
	_poly(_pts([Vector2(56, 30), Vector2(62, 22), Vector2(52, 24)]), c)
