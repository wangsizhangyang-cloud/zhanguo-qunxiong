# 优化日志（「运行测试，不断优化」循环）

每轮：全量无头回归（`_tools/run_tests.ps1`，带看门狗）→ 截图目检 → 修复/打磨 → 记录。

## 第 1 轮（11-17）
- **修复**：`test_focus` 围城段在低兵力省触发强攻守卫返回（无 `win` 键）导致测试崩溃挂起（拖死整套 20 分钟）。改为选兵力最多的边界省、`<300` 兵则 SKIP。
- **工具**：新增 `_tools/run_tests.ps1` 看门狗测试运行器（180s/个，杀残留进程，抓 SCRIPT ERROR）。
  - 坑：PS 5.1 读无 BOM UTF-8 会把中文注释变乱码吞语句 → 脚本纯 ASCII；`$p.ExitCode` 需先取 `$p.Handle`。

## 第 2 轮
- **目检发现**：地图左上提示被左侧图标列遮挡 → 提示移到固定 64px 起。
- 各页（军队/内政/外交/国策）大字号版面目检通过。

## 第 3 轮
- 无编译警告（`--headless --editor --quit` 0 WARNING）。

## 第 4 轮
- **新增浸泡测试 `tests/test_soak.gd`**：随机自动 40 回合（征兵/调兵/进攻/围城/法律/外交/国策/开发），验证不崩溃、无 NaN、回合推进。首跑 PASS（40 回合，金 87、14 城、2 围城、6 军团）。

## 第 5 轮
- **目检发现**：战术层 62px 格子装不下放大后的字（单位名/补给溢出格子）→ 格子 76px、标签字号回退（12–14px）、body 内边距调整。
- 截图模式关闭新手引导，避免遮挡画面。

## 第 6 轮
- **新增存档系统**（README 规划项）：
  - `scripts/save_game.gd`：完整序列化 statecraft（金粮/政点/法律/政策/条约/记忆/信任/借道…）+ warfare（驻军/军团/围城/盟军/损将）+ focus（已完成/进行中）+ 地图归属 → `user://save.json`。
  - 每回合结束自动存档；选国界面出现「▶ 继续上次战局」；终局「再启一局」清档。
  - 陷阱：`_apply_player` 会把 `_turn` 重置 1 → 读档时先 apply 再恢复回数。
  - 回归测试 `tests/test_save.gd`：改状态→存→切国重置→读档→逐项断言 PASS。
- 全量回归 ALL GREEN（20 个测试）。

## 第 7 轮（部署回归）
- **线上 E2E 抓到真错误**：`Sounds.play` 在场景建立期 `tree.root.add_child()` 被拒（"Parent node is busy setting up children"）→ 改为 call_deferred 入树播放。
- 重新导出 + 两端部署；Cloudflare 全绿，gh-pages 传播期 flaky 后自愈。
- 注意：Playwright 报 "1 flaky" 属 GitHub Pages 传播抖动，非产品缺陷。

## 第 10 轮
- **修复**：围城「强攻/撤围」下拉在每次刷新后丢失选中项 → 记住 `_siege_selected_pid` 并在刷新时恢复 + 连接 item_selected。
- 战报演示块加兵力数字（「1800 兵」）。
- 浸泡测试 3 连跑全 PASS（稳定性确认）。
- 全量回归 ALL GREEN。

## 第 12 轮
- AI 军团兵种映射更新：楚→乘广王卒、燕→塞上戍卒（原错配魏武士）、吴→舟师水军。
- 全量回归 ALL GREEN。

## 第 13 轮（部署）
- 批量部署第 10–12 轮修复；Cloudflare 全绿，gh-pages Fastly 传播期再次 404 抖动（几分钟自愈，直连验证全 200）。
- 结论：gh-pages 镜像的「关键资源 200」测试无法稳定通过 Pages 传播窗口，属环境特性。以后部署后以手动探针为准，或延迟跑 gh 侧 E2E。

## 第 15 轮：背景音乐
- **新增国风战曲 BGM**（`assets/audio/bgm_warStates.wav`，52s 循环，程序合成 `_tools/gen_bgm.mjs`）：
  - 76 BPM / D 宫五声（宫商角徵羽）；四层：战鼓底（1/3 拍重音+四小节滚奏）、古筝琶音（宫-羽-徵-羽和弦进行）、笛旋律（问答式两小节句）、古琴低音散弦；第 8/16 小节编钟点缀。
  - `Sounds.play_music()`：运行时设 `AudioStreamWAV.loop_forward` 无缝循环；选国完成后自动开曲；顶栏 🎵 开关。
  - 全量回归 ALL GREEN，已部署两端并线上验证 0 错误。

## 第 16 轮
- **引导随国而变**：第 0 页 `{国}` 模板替换为所选国名，并按国追加史味开场句（`NATION_TUT_FLAVOR`，13 国各一句，出处《史记》《荀子》《战国策》等）。
- 全量回归 ALL GREEN，已部署两端。

## 第 17 轮：修复线上「图标乱码 / 地图无反应」
- **根因一（乱码）**：Web 子集字体（Noto Sans SC）没有 emoji 字形，所有 emoji 图标在无系统字体回退的浏览器里全变豆腐块——包括左侧图标列、顶栏资源章、缩放按钮。
  - 修复：全部 UI emoji 替换为 CJK 字形（策/省/兵/军/治/交、金/粮/政/民/腐/信、复/音/乐/静、战报「围/陷/撤/破」等）。
- **根因二（字体缺字）**：子集只扫描了 scripts，data JSON 里的城名/邑类（雒邑、王畿、芷阳…）缺字形 → 子集扫描扩到 scripts + data/*.json + project.godot + 常用符号（`_tools/gen_font_subset_list.mjs`），1.0MB。
- **排查记录**：自动化测试浏览器无硬件 WebGL（连空项目都只有 ~2.7 FPS，渲染器显示 "Using Device: WebKit"=软渲染），测试期间地图「无反应」大部分是此假象 + 旧缓存构建窗口（canvas 150px 时点击坐标全错）。真浏览器硬件 WebGL 不受影响。
- 调试代码清除，全量回归 ALL GREEN，两端部署。

## 第 18 轮：诸子百家门槛 + 游士招揽 + 客卿
- **国策树按学派门禁**：每个国策挂所属学派——变法枝=法家、耕战枝=农家、甲兵枝=兵家（军功爵=法家、攻城之械=墨家·公输）、聘问=儒家、远交近攻/间谍=纵横家、称王=法家；学宫无此学派则节点锁定（显示「需X家」）。
- **各国本土学派（历史依据）**：秦=法兵纵横；齐=稷下（儒道阴阳兵）；楚=道；魏=西河（儒法兵）；韩=法（申不害）；赵=法兵（慎到/武灵王）；燕=阴阳（邹衍）；越/吴=兵（范蠡/孙武）；宋=名道（惠施/庄子）；鲁=儒；周=道（老子）；中山=无。
- **招揽游士**：内政页「学宫」区按 250 金 + 10 政点招未立学派，成功率随民心/信誉/外交（燕招法家、秦招农家/墨家等）。
- **招客卿**：300 金 + 15 政点聘他国「游历之士」（履历含改换门庭者，如吴起/商鞅/张仪），成功入招贤馆可派将——即「派谋士可招募」。
- 武将归属本就按 `state` 历史履历锁定（含多国履历者可为效力过的国所用）。
- 回归：`tests/test_school.gd`（门槛/招揽/去重/本土豁免/客卿）+ 全量 24 测试 ALL GREEN；已部署。

## 第 19 轮：地图输入彻底修复（CRITICAL）
- **真根因**：左侧图标列 `rail`（HBoxContainer）是 `map_panel`（PanelContainer）的子控件——**PanelContainer 会把子控件拉伸到整个内容区**，图标列实际盖满整张地图；Container 默认 `mouse_filter=STOP`，把地图所有点击/滚轮/拖动全部吃掉。侧栏按钮是它的子控件所以一直可用——完美解释全部症状（含 web 与桌面）。
- 修复：`rail`/`rail_v` 设 `MOUSE_FILTER_IGNORE`（子按钮不受影响）。
- **测试方法升级**：`tests/test_map_input.gd` 改走真实输入管线（`Input.parse_input_event`→Viewport GUI 路由），并判定「事件到达地图」（province_clicked 信号/zoom/pan）而非特定省份，带重试；**必须以非 headless 运行**（headless 无 DisplayServer 输入管线，之前 runner 全用 --headless 导致假失败/假通过）。
- runner 更新：map_input 例外用真窗口。全量 24 测试 ALL GREEN，两端已部署。

## 第 21 轮
- 引导第 4 页补充学派门槛说明（本土史学自历史，缺者可招揽游士）。
- 全量回归 ALL GREEN，两端部署完成。

## 第 23 轮：兵种图鉴移入资料库，左栏纯游戏流程
- 左栏只留游戏流程：策·国策 / 省·省份 / 军·军队 / 治·内政 / 交·外交。
- **兵种图鉴整体移至资料库**：新增 `战国图鉴/兵种.html`（自足式页面，`_tools/gen_unit_codex.mjs` 从 `data/units.json` 生成）——六维雷达 SVG、八大类徽标、特色独占、类克制、造价与史料出处。
- 游戏内征兵下拉仍显示攻防；`capture_ui` 页序更新；`test_unit_class` 改数据层断言。
- 全量 24 测试 ALL GREEN，两端部署。

## 第 24–25 轮
- 浸泡 3 连跑 PASS（学派系统并入后稳定）。
- **地图悬停 tooltip**（HOI4 式跟随光标）：名称/归属/地形/产出/驻军——信息经 `hover_info_provider` 由 main 注入。
- Web 低功耗模式已关（战报动画不再冻结）。全量回归 ALL GREEN，两端部署。

## 第 26 轮（用户点名三项）
- **战报逐项结算表格化**：战报演示下方新增「逐项结算」表——攻/守方兵力兵种、战力比、克制倍率、地形/关塞、阵型、双方损失、结果（两列对齐）。
- **外交 UI 深化**：①提案卡显示轮次标签（初次/对方反提案·第X轮/我方还价·待答复）、剩余有效回合、条款明细（金/粮/回合/目标）；②外交详情新增「谈判档案」——完整 6 条记忆事件按回合倒序 + 信任增减着色；③调停下拉每国附「调停成功率 %」预估（公式与 mediate 一致）。
- **手动读档**：顶栏「档」按钮——随时恢复最近自动存档（无档/版本不兼容有提示）。
- 全量回归 ALL GREEN（修复 ui_diplomacy 类型推断与一行被并坏的语法），两端部署。

## 第 27 轮
- 外交详情去重（旧「记忆」一行并入谈判档案）。全量 ALL GREEN。

## 第 28 轮
- **反向斡旋（新历史特性）**：两国交恶且我信誉 ≥40 时，AI 会奉金请玩家居中调停（提案卡条款显示金额）；接受→二国关系 +8、我得金/信誉/关系（周天子平晋楚之斡旋原型）。拒绝照常扣关系。
- 新增对称关系存取器 `get_relation_pair/add_relation_pair`；`tests/test_mediate_req.gd` 专项回归。
- 全量 25 测试 ALL GREEN，两端部署。

## 第 29 轮
- 顶栏加「存」手动存档按钮（与「档」读档配对）。全量 ALL GREEN。

## 第 30 轮（最终轮）
- 修复 statecraft 编辑损坏（两处行被并坏致编译失败拖垮全套件）→ 全量 25 测试 ALL GREEN。
- 最终部署完成（Cloudflare Worker + GitHub Pages 镜像），资源探针全 200；gh 侧 E2E 偶发传播抖动照旧。
- **优化循环按用户指示于本轮后停止。**

## 待办池（留给后续）
- ~~战报动画与逐项表联动高亮~~（第 34 轮完成）
- ~~AI 学派加成~~（第 34 轮完成）
- ~~调停外交事件入编年~~（第 35 轮完成：调停/斡旋/称王入史官纪事，结局展示并存档）
- 战报逐项数字用 BBCode 表格化（Godot 版为 Canvas 自绘表，已对齐；Web 原型可选）。
- ~~国策树面板在窄侧栏里的横向滚动体验~~（第 34 轮完成：◀ ▶ 平移 + 滚动条）
- ~~soak 测试纳入 run_tests.ps1 常规轮换~~（已由 runner 自动遍历 test_*.gd）

## 第 31 轮（可读性专项）
- 全字体加粗：桌面 SystemFont font_weight=700（含 battle/map/tactical 画布）；Web 打包 Noto Sans SC Bold 子集（0.73MB）。
- 高对比配色：正文/暗淡字/金字整体提亮，背景压深；20+ 处 BBCode 暗色同步。
- 主题级文字描边（黑 92% 3px）：Label/Button/ItemList/LineEdit/RichTextLabel。
- 全量回归 ALL GREEN，两端部署。

## 第 32 轮（内地访问专项）
- workers.dev / github.io 在内地受域名层限制，非部署问题。
- 交付离线包：dist_win/（zhanguo.exe + zhanguo.pck，Godot 同名 pck 自动加载机制）+ 战国群雄_离线版.zip（88.6MB），已验证可启动。

## 第 33 轮（操作效率/可及性专项，用户点名 6 项）
- **Esc 文明式退栈**：教学 → 战报 → 取消选城 → 收侧栏，一键回地图；新增 `_clear_map_selection()`。
- **结束回合确认 + 防抖**：有未行动军团时 `_request_end_turn()` 先弹确认浮层（可勾「本局不再询问」，本局生效）；600ms 防抖拦空格连按/双击按钮。顶栏按钮改走 `_request_end_turn`。
- **键位提示可见化**：按钮文本/tooltip 标注键位（「下一回合 ▶ [空格]」、rail 页签 键1~5/E/D）；教学第 0/5/6 页补键位；地图左上操作列更新。
- **InputMap 化**：project.godot 新增 `end_turn`（空格/回车/小键盘回车）、`close_overlay`（Esc）、`tab_1`~`tab_5`、`tab_army`（E）、`tab_diplo`（D），`_unhandled_input` 全部改 `is_action_pressed`（原硬编 keycode）。
- **地图 tooltip 延迟 0.25s**：`map_view._hover_t` 计时，扫图不闪烁。
- **战术棋盘**：Tab 键切下一支可动部队（`tactical_battle._unhandled_input`）；Shift+点击强制行进（不触发行进攻击、不自动收兵、保持选中）。
- **回归**：新增 `tests/test_ux_input.gd`（InputMap 注册/Esc 清选/确认门+确认推进/防抖）PASS；全量 26 脚本 ALL GREEN（test_map_input headless 例外照旧，真窗口下由 runner 判定）。

## 第 34 轮（状态一致性 + AI 学派被动 + 战报联动专项）
- **修复：v4 存档补全漏项**（`scripts/save_game.gd`）：
  - 旧 v3 档漏存 `warfare.next_corps_id`——读档后自增 ID 回到 1，新建军团会与旧军团 ID 撞车（`corps_by_id` 命中错误军团）。现读档取「存档值 / 现有最大 ID+1」较大者。
  - 补存 `warfare.shared_vision`、`statecraft.turn_no`、`main._annals`（灭国编年；否则读档后编年丢失、下回合重记且回合号错乱）。仍兼容读取 v3 旧档（缺字段走默认）。
- **修复：非战斗吞并即时结算**（`scripts/ui_diplomacy.gd`）：接受 AI 请降 / 外交页劝降·策反夺最后一城后立即 `_check_annexation()`，即时写入灭国编年并触发结局，无需再等结束回合。
- **AI 本土学派被动加成**（`scripts/statecraft.gd` `ai_school_mods()` / `warfare.gd`）：
  - 学派归属表移至 `Statecraft.NATION_SCHOOLS` 单一来源（国策树门槛与 AI 加成共用；FocusTree 改为引用）。
  - [证] 各国本土学派见注；[设] 折算：法家 金+8%、农家 粮+12%、兵家 攻方战力+5%、儒家 民心+0.10/回合、道家 民心+0.15/回合、阴阳家 民心+0.10/回合、纵横家 AI 提案倾向+25%。接入 AI 经济/民心增长、围城与假道远征攻方战力、AI 提案概率。
  - 外交详情新增「本土学派（被动加成）」一行，玩家可见。
- **战报演示升级**（`scripts/battle_view.gd` + `warfare.gd` + `main.gd`）：
  - 三阶段（接战/交锋/胜负）与「逐项结算」行区间联动高亮：攻守方 → 战力比/克制/地形/阵型 → 损失/结果。
  - 修复 900 高视口下逐项表底部被裁切（战场高度预算 620→clamp(视口-420, 220..560)）。
  - 修复逐项表显示国家代码 `QIN/WEI` → 显示国名「秦/魏」；`_battle` 结果补 `pass_mult`，关塞加成行终于可见；空城接管结果补全字段避免战报空行。
- **国策树窄栏平移**（`main.gd`）：新增 ◀ ▶ 平移按钮 + 提示「滚动条/滚轮」，关闭竖向滚动，切国/开局回到最左。
- **清理死代码**（`main.gd` 3373→3191 行）：移除第 23 轮兵种图鉴移出后遗留的 `_build_unit_tab/_show_unit/_unit_bbcode/_class_counter_text/RadarChart` 与 `_unit_list/_unit_detail_box`（引用已核实为零）。
- **回归**：新增 3 个自检 `test_ai_school`（学派倍率/AI 增长/详情展示）、`test_battle_view`（阶段高亮区间/9 行结算/关塞加成/重置）、`test_annex_diplo`（AI 请降 + 玩家策反最后一城均即时入编年并触发结局）；`test_save` 扩 v4 断言。全量 **29 脚本 ALL GREEN**；截图目检确认战报表不裁切、国策树平移条正常。
- **Web 原型测试**：`战国群雄游戏/tests` theme 9 passed + Playwright 3 passed。
- **部署**：本机 `wrangler whoami` 报 auth token 过期（非交互无法刷新），且 `zhanguo-godot` 无远端可推 gh-pages，故本轮**未重新部署**；待 `wrangler login` 后按 AGENTS 流程导出→gzip→index3→boot.html→推送。

## 第 35 轮（交互细节 + 武将任职清理 + 史官纪事）
- **地图热路径清理**（`scripts/map_view.gd`）：
  - 删除 Web 构建 `_gui_input` 里遗留的每次鼠标事件 `print("MVI=...")`（调试残留，刷控制台/拖性能）。
  - 鼠标离开地图（`mouse_exited`）清空悬停态，tooltip/高亮不再残留；`clear_hover()` 一并清 `_hover_btn/_hover_t`。
  - 省索引改 `_index_by_id` 字典 O(1)（原线性扫描每帧在邻接高亮/信息牌多次调用）；`center_on()` 首帧绘制前先 `_update_layout()` 算基准缩放/偏移。
  - 新增 `tests/test_map_view.gd`（索引一致/悬停清理/首帧 center_on/零尺寸安全）。
- **战术画布字体加粗修正**（`scripts/tactical_battle.gd`）：`_font.font_weight = 700` 原误写在 `setup()` 的 `if atk_roster.is_empty()` 块内，非空 roster 时战术字不加粗；移至 `_ready()` 桌面分支。`test_tactical_extra` 加断言。
- **武将任职清理**（`warfare.gd`、`ui_diplomacy.gd`）：
  - 新增 `Warfare.clear_general_assignment(gname)`：同时清驻军 + 独立军团主将 + 赴任行程；`remove_general()` 复用并清移动力。
  - 外交页策反武将成功后调用之，防 AI 驻军/军团继续挂已投诚武将名号吃加成；`on_action` 后补刷新军队/军团面板。
  - 新增 `tests/test_general_defect.gd`（remove_general / 策反成功清任职 / 调停入纪事）。
- **史官纪事 `_chronicle`**（`main.gd`、`ui_diplomacy.gd`、`save_game.gd`）：
  - 玩家请调停成功、接受 AI 斡旋请求（`mediate_req`）、国策「称王建制 / 帝业之基」告成写入 `{turn, text}`（上限 60 条）。
  - 天下一统 / 社稷倾覆结算新增「史官纪事」段；存档升 **v5** 持久化 `chronicle`（仍兼容 v3/v4 旧档）。
  - `test_save` 扩 v5 断言、`test_ending` 断言纪事段展示。
- **吞并即时结算补齐**（`main.gd`）：军队页「急攻」、战术破城 `_on_tactical_finished`、围城「强攻」`_on_assault_siege` 成功后补 `_check_annexation()`（此前仅地图右键快攻/外交/回合末会判定）；`test_annex_diplo` 增「战术破城夺最后一城」路径。
- **文案/健壮性**：`propose()` 两处英文提示（`already allied/truce`）改中文；`sow()` 校验无此国/已亡；文官产出文案补「政+%/回合」；`recruit()` 删冗余赋值。
- **回归**：全量 **32 脚本 ALL GREEN**（含并行新增的 `test_audio_check.gd`）；Web 原型 theme 9 + E2E 3 全过。

## 第 36 轮（测试隔离 + 数据完整性 + 热路径缓存）
- **修复：自检污染玩家存档 / 并行测试互踩**（`save_game.gd`、`main.gd`）：
  - `--script` 自检模式下 `SaveGame` 自动改用 `user://save_test_<pid>.json`；测试的写/读/清档不再触碰玩家真实 `save.json`（此前 test_save 等会覆盖或误删玩家进度，还曾因另一个测试进程写档导致读档断言失败）。
  - `_on_end_turn` 自动存档在 `--script` 模式跳过，避免每个跑回合的测试产生存档垃圾；`test_save` 加隔离路径断言。
- **性能：热路径 O(1) 缓存**（`warfare.gd`、`statecraft.gd`）：
  - Warfare 建 `_prov_by_id / _unit_by_name / _general_by_name`；Statecraft 建 `_prov_by_id`。原 `_province()`/`unit_data()`/`general_data()` 每次线性扫 87/18/190 条，战斗、围城、UI 刷新反复调用。
- **规则硬化**：`Warfare.move()` 在数据层校验相邻（此前只靠 UI 下拉/右键限制，非相邻可绕过）；`test_warfare` 增缓存/相邻调兵断言。
- **一致性**：外交页调停下拉成功率上限 0.95 → 0.90，与 `Statecraft.mediate()` 实际公式一致（避免显示 92% 实际封顶 90%）。
- **数据完整性**：新增 `tests/test_data_integrity.gd`——87 省 / 18 兵种 / 190 武将 / 47 文官 / 76 城邑 / 16 国策节点交叉引用、唯一键、邻接对称、学派归属、图片存在性全检。
  - 抓到并补生成 3 个缺失兵种图：`assets/units/16–18.png`（代地边骑/乘广王卒/塞上戍卒，程序化剪影图标，含 `.import`），`data/units.json` 的 `img_local` 不再悬空。
- **回归**：全量 **33 脚本 ALL GREEN**（真实存档 mtime 验证未被触碰）。

## 第 37 轮（AI 续都 + 读档健壮性 + 浸泡覆盖）
- **修复：都城陷落后 AI 停摆**（`warfare.gd`）：`_capital_of()` 原来只找 owned+cap，都城被夺后返回空 → `ai_turn` 直接 continue，残余 AI 不再征兵/进攻；改为退守行在（取该国首个城邑），与 `Statecraft._capital_of` 一致。`test_warfare` 增「夺都后仍返回行在」断言。
- **读档健壮性**（`save_game.gd`、`main.gd`）：
  - 读档后刷新当前选城的一站式指令卡/详情（原会显示旧资源与旧归属）。
  - 选国界面「继续上次战局」不再先关闭界面：读档失败（损坏/版本不符）保留选国界面并提示，成功才由 `_apply_player` 关闭。
  - `SaveGame.apply` 改用 `JSON.new().parse()`，损坏档静默返回 false，不再向控制台抛 "Parse JSON failed"。
  - `test_save` 增「损坏存档安全失败」与「v3 旧档删新字段仍可读」断言。
- **浸泡测试覆盖扩展**（`test_soak.gd`）：随机动作 8→13 类，新增强攻/调停、处理 AI 提案/请借道、招揽游士、联姻/索贡/离间、文官任命；3 连跑 40 回合 0 错误（含围城/军团/多国并存）。
- 回归仍为 **33 脚本 ALL GREEN**。

## 第 38 轮（败亡即时判定 + 回归断言强化）
- **修复：回合内失尽诸城不即时判败**（`main.gd`）：败亡检查原只在 `_on_end_turn` 入口与玩家亡国时判定；若 AI 在本回合围城推进中攻陷玩家最后一城，需等到下一次点结束回合才弹「社稷倾覆」。现将玩家无城检查并入 `_check_annexation()`，回合末推进后即时触发败亡结算。
- **`test_defeat` 强化**：原脚本只打印不断言（恒退出 0）；改为显式 PASS/FAIL 退出码断言（结局可见、过秦论/社稷为墟双引文、再启一局按钮），并新增「回合内失尽诸城调 `_check_annexation` 即时败亡」用例。
- 全量 **33 脚本 ALL GREEN**；`capture_ui` 真实 GPU 截图目检：地图悬停/居中/省份面板/战报逐项表/国策树平移条均正常。

## 第 39 轮（指挥边界 + 主将归属 + 还价履约）
- **修复：玩家可越权指挥 AI 盟军军团 / 敌方围城**（`warfare.gd`、`test_campaign.gd`）：
  - `move_corps / disband_corps / merge_corps / assign_corps_general / start_siege_from_corps`（非 AI 内部调用）校验 `_is_player_corps()`；此前从「军队」页选中盟军（AI）军团即可移动/解散/并入/派将/令其围城。
  - `abandon_siege / assault_siege` 校验 `attacker == player`；玩家不能替 AI 撤围或强攻敌方对己围城。
  - `allied_ai_turn` 与 `ai_turn` 内部围城调用显式传 `from_ai=true`；`test_campaign` 增 `AI_CORPS_GUARD_OK / ENEMY_SIEGE_GUARD_OK` 断言并按结果设退出码。
- **修复：同一主将双重任职/加成**（`warfare.gd`）：
  - `create_corps` 建军时主将随军，原城驻军清空 `general`（此前一将同时给城防与军团加成）；并入驻军时主将回归。
  - `ai_turn` AI 出兵远征时同样从原驻军移走主将；新增 `sanitize_player_assignments()` 在外交请降/劝降/策反转入城邑后清除残留的他国主将任职。
  - `test_general_defect` 增主将随军/合并回任/清理敌将断言；`test_annex_diplo` 策反路径校验献城守将任职被清。
- **修复：还价被接受后条款不兑现 / 新条款当回合即扣时**（`statecraft.gd`、`main.gd`）：
  - `_ai_answer_counter` 补 `pass`（收加倍借道金 + 开 `passages_to=6` + 记事件 + 关系）与 `ally_coord`（协同 3 回合 + 共享视野 + 盟军 400 兵增援）两个分支；此前落到 default 只加关系不办事。
  - `advance_turn(turn, warfare=null)`：把协同/借道/承诺倒计时移到本回合提案答复之前，避免新签条款当回合被扣 1 回合；`main._on_end_turn` 传入 `_warfare` 以生成盟军增援。
  - 新增 `tests/test_counter_fulfill.gd`（假道还价兑现 + AI 金变 + 协同还价兑现/3 回合计时/共享视野/400 兵）PASS。
- **回归**：全量 **34 脚本 ALL GREEN**。

## 第 40 轮（费用/名录一致性 + Web 字体子集 + 一键脚本修复）
- **修复：省份快捷卡赠礼费用不符**（`main.gd`）：按钮文本写死「金80」/禁用阈值 80，实际 `Statecraft.gift` 扣 `ACTION_COST["gift"]=100`；改为读 `ACTION_COST`，`test_ux_input` 增 `GIFT_COST_TEXT_OK` 断言锁死金额文案一致。
- **文武分职名录**（`statecraft.gd`）：`nation_generals()` 过滤 `is_official()` 纯文官，不再出现在「策反武将」下拉（避免花 150 金策反到不能统兵的文官）。
- **AI 提案细节**（`ui_diplomacy.gd`）：接受「策反我方武将」提案时从 AI 金库实扣（上限 100，不足按实得）并入账，不再凭空加金；`_quick_tactical` 目标不在邻接列表时直接提示返回，避免误用旧选中目标。
- **Web 字体子集补齐**（`assets/fonts/NotoSansSC-Bold-Sub.otf`）：
  - 旧子集漏 205 个当前脚本/数据字符（含新增 UI 文案）；重跑 `gen_font_subset_list.mjs` + fontTools 重新子集化（769KB→849KB）。
  - 发现两处 Web 必现豆腐块字形：`✦ 同盟中`→`★ 同盟中`、`✕ 关闭`→`× 关闭`（Noto Sans CJK 无此二码位）。
  - `test_data_integrity` 增「字体 cmap 覆盖 scripts+data」静态断言（仅放行 BOM 与 officials 罕见生僻字），以后新增文案缺字会直接红灯提醒重打子集。
- **修复一键回归脚本**（`zhanguo-godot/run_tests.bat`）：`"%~dp0"` 尾部反斜杠被 Windows 命令行当成转义引号导致参数并吞（此前 0/34 全挂）；改用 `"%~dp0."`、`set "GODOT=%~1"`，`test_map_input` 自动不带 `--headless`。实测带显式路径 `34 passed, 0 failed`。
- **回归**：全量 **34 脚本 ALL GREEN**（`run_tests.ps1` 与 `run_tests.bat` 双通道均绿）。

## 第 41 轮（条约约束 + 死国围城 + 敌我军团区分）
- **条约约束 AI**（`warfare.gd`）：新增 `_ai_can_attack_player(nid)`；同盟/互不侵犯期间 AI 不再对玩家发动进攻围城或借道袭邻（此前 AI 无视条约）。
- **签约即解围**（`warfare.cancel_sieges_by` + `ui_diplomacy.gd` + `statecraft._ai_answer_counter`）：同盟/互不侵犯/联姻（含我方还价被接受）成功时解除对方对我方的围城，避免「已签和约仍在攻城」；外交详情显示同盟/互不侵犯剩余回合（`Statecraft.treaty_turns`）。
- **灭国状态清理**（`statecraft.cleanup_annexed_nation`、`main._check_annexation`）：
  - 举国归附/劝降/灭国后清理该国条约、承诺、借道、协同；`siege_tick` 遇攻方已亡国自动解除残存围城，杜绝死国凭围城「复国」（`test_campaign` 增 `DEAD_ATTACKER_SIEGE_OK`）。
- **敌我 AI 军团区分**（`warfare.gd`、`main.gd`）：
  - `ai=true` 原同时用于盟军远征与敌方 AI 围城；`plan_allied_routes/allied_ai_turn` 误把敌军团当盟军，每回合误报「盟军撤离」并删除敌军团。现以 `expedition=true`（`add_allied` 设置）界定盟军；敌军团保留给 `siege_tick` 管理，军队页标「敌」并提示「仅可查看」，解约时直接撤编。
  - `test_campaign` 增 `ENEMY_AI_CORPS_OK`、`AI_TREATY_GUARD_OK`、`CANCEL_SIEGE_OK` 断言；`test_annex_diplo` 校验归附后外交状态清理。
- **字体子集**：新增脚本文案后再次重打 `NotoSansSC-Bold-Sub.otf`（2229 字形，848KB），`test_data_integrity` 字体覆盖断言 PASS（改完字体后需 `--headless --editor --quit` 重新导入 `.godot` 缓存）。
- **回归**：全量 **34 脚本 ALL GREEN**。

## 第 42 轮（UI 状态同步 + 下拉默认项 + 字体再同步）
- **切换国家/读档后国策摘要刷新**（`main.gd`）：`_apply_player` 末尾补 `_refresh_focus()`，避免「政点/已定国策 n/16」沿用旧国数值。
- **跨页签数值一致**（`main.gd`）：抽出 `_refresh_selected_province_panel()`；军队页征兵/调兵/派将、建军、强攻破城后同步刷新「省份」页快捷卡与详情（此前两页签的驻军/主将显示可能不一致）。
- **外交下拉默认项**（`ui_diplomacy.gd`）：目标城池/武将下拉填充后显式 `select(0)`，避免未选中导致点击策反提示「目标城邑已易手」。
- **字体子集**：再次重打（2233 字符，`test_data_integrity` cmap 覆盖断言 PASS）。
- **回归**：全量 **34 脚本 ALL GREEN**。

## 第 43 轮（Web 构建预演 + 存档反馈 + 音频开关状态）
- **Web 构建本地预演**（不部署）：`--export-release "Web"` 导出到临时目录成功（pck 16.2MB）；Playwright + SwiftShader 本地 HTTP（COOP/COEP）加载：**0 控制台/页面错误**、canvas > 400、选国界面中文与新字体子集渲染正常（截图目检）。说明当前代码可直接走 AGENTS 部署流程，仍卡在 `wrangler login` 过期。
- **手动存档反馈**（`main.gd`）：顶栏「存」按钮改为检查 `SaveGame.write()` 结果，写失败提示红字而非假报成功。
- **音频开关状态一致**（`main.gd`、`sounds.gd`）：顶栏静音/音乐按钮初始文本按静态 `Sounds` 状态恢复（重开一局不再显示相反状态）；`play_music()` 在音乐关闭状态下保持 -60dB，不会因重开场景/换曲偷偷恢复音量。
- **参数防御**：`defect_general` 校验空武将名/无此国/已亡国；`remove_general` 忽略空名；AI「策反武将」提案接受时空 target 跳过 `remove_general`。
- **字体覆盖**：新文案后 `test_data_integrity` cmap 断言 PASS；全量 **34 脚本 ALL GREEN**。

## 第 44 轮（还价被拒反提案队列安全）
- **修复：还价被拒时反提案可能丢失/当回合被扣时**（`statecraft.advance_turn`）：`_ai_answer_counter` 拒绝时调用 `make_counter(p)` 会向 `proposal_queue` 追加反提案，而原循环正遍历同一数组；现先备份原队列并把 `proposal_queue` 置空再遍历副本，循环后合并 `kept + fresh` 并限制 4 条。新反提案保留完整 `turns_left=3`，不因边迭代边改数组丢失。
- `test_counter_fulfill` 增第 3 条用例：强制还价被拒 → 回复含「拒绝」、反提案入队为对方 truce 且 `turns_left==3`。
- 字体重打（2236 字符）+ 编辑器重导入；`test_data_integrity` PASS；全量 **34 脚本 ALL GREEN**。

## 第 45 轮（破城主将位置同步 + 测试断言加固）
- **主将位置同步**（`warfare.gd`）：战术破城 `apply_tactical_result`、围城陷落 `siege_tick`、强攻破城 `assault_siege` 三条路径在把主将带入新城后补 `general_loc / general_moves` 更新（此前主将人已在新城、册上仍在旧城，影响后续赴任距离与显示）。
- **UI/交互收尾**（`main.gd`、`ui_diplomacy.gd`）：战术撤退后同步刷新当前选城面板；拒绝提案时先 `erase(p)` 再 `make_counter(p)`，队列满 4 条时也能正常生成反提案。
- **数据清洗**：`officials.json` 与 `_tools/export_godot_officials.mjs` 中一处生僻占位字（U+30BFC）改为正常文本「王铭功」；`test_data_integrity` 字体白名单收紧为仅 BOM。
- **测试加固**：`test_ending.gd`、`test_corps_merge.gd` 由「只打印恒退出 0」改为显式 `PASS/FAIL` 退出码断言。
- **回归**：全量 **34 脚本 ALL GREEN**。

## 第 46 轮（盟军行军 + 背盟时序 + 请盟军费用）
- **修复：盟军 AI 一回合走两格**（`warfare.allied_ai_turn`）：协同行军后原代码仍继续执行「向我方都城方向移动一格」，导致同回合二次移动/覆盖协同走位；现以 `moved_this_step` 守卫，且回都方向按到首都质心距离择优，不再任意选邻城。
- **修复：无效进攻/围城指令也会背盟**（`warfare.attack / start_siege_from_corps`）：原先先 `violate_treaty` 再校验兵力（<100 或超驻军）与目标是否已在围城；现全部条件校验通过后才触发背盟扣信誉。`test_warfare` 增 `INVALID_ATTACK_TREATY_OK` 断言。
- **修复：请盟军刷金漏洞**（`statecraft.aid`）：原实现扣 50 金又让盟友付 80 金入账，每次净赚 30 金还能召 300 盟军；现只扣 `ACTION_COST["aid"]=50`，盟军由 UI `add_allied` 派驻。`test_warfare` 增 `AID_COST_OK` 断言。
- **AI 出兵失败清理**（`warfare.ai_turn`）：围城启动失败时移除空壳 AI 军团并归还主将到原驻军，避免残留无法行动的孤立军团。
- **字体**：按最新脚本/数据重打 `NotoSansSC-Bold-Sub.otf`（2240 字符）并重新导入，cmap 覆盖断言 PASS。
- **回归**：全量 **34 脚本 ALL GREEN**。


## 2026-12-25 · 美术套用（免费资源 PD/CC）

- **游戏内地图**：MapView 缩小视角淡入真实舆图底图（`zhanguo-godot/assets/art/warring_states_map.png`，玖巧仔《战国形势图（前350年）》CC BY-SA；zoom<=0.75 全显 alpha .30，zoom>=1.45 消失）。验证截图 `docs/preview-map-backdrop.png` / `preview-map-normal.png`（脚本 `tests/capture_map_backdrop.gd`）。
- **图鉴站**：`战国图鉴/index.html` 新增「肆·历史舆图」「伍·绣像人物（东周列国志绣像本·PD，含★入库标注：赵武灵王/孟尝君/春申君）」；`兵种.html` 新增「器械版刻·武备志（PD，挂『设』标）」。署名已写入页脚。
- **素材落位**：`战国图鉴/assets/pd/`（17 张）+ `art-concepts/pd/`（原始抓取）；来源与授权表见 `art-concepts/pd-gallery.html`。
- 回归：34 项无头测试 ALL GREEN（加入新 PNG 首次导入期 test_data_integrity 曾瞬时抖动，复跑稳定通过）。

## 2026-12-25 · 续：钢四纸面地图 + 战报卡替代战斗演示

- **MapView 钢四式纸图**：撤掉真实舆图底层（assets/art/warring_states_map.png 已删，图鉴站仍留副本），改为：纸色海面+水纹线、海岸墨线+offset 投影、国土色向纸面淡化(alpha .82)、统一墨线省界/国界、墨点城邑（都城金菱）、省名墨字（选中朱红）、城邑信息牌与缩放按钮纸面化、NoiseTexture2D 纸纹低透明度平铺。见 docs/preview-map-paper.png。
- **战报卡**：新增 scripts/battle_report.gd（HOI4 式静态结算报告：结果印鉴、双方兵力、战力比/克制/地形/阵型、双方损失、战报文三行；点击/Esc 关闭）。main.gd 战斗浮层由 BattleView 演示动画换成 BattleReport，_show_battle_view 签名不变。BattleView 类与其测试保留未删（不再被游戏调用）。见 docs/preview-battle-report.png。
- **字体子集护栏触发**：新注释用字（颗粒铺叠浪露彩晰）超出 Noto 子集，test_data_integrity 拦下；已改写注释用字。教训：写代码注释也要过字体子集。
- 回归：34 项无头测试 ALL GREEN。
