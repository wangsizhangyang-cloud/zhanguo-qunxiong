# 现场演示手册（四层反馈循环）

> 展示顺序：Loop 1 → 2 → 3 →（Loop 4 · 待补：朋友反馈后演示）
> 一句话开场：本项目从史料库出发，经过 agent 计划问答、34 个自动化测试、
> 无头浏览器巡检，最终部署到公网 URL——每一层都有可现场运行的东西。

---

## Loop 1 · Ideation & Schematic
**屏幕展示**：
1. `docs/loop1-goal.md` —— Plan-mode 问答实录（agent 提问 → 用户选择：
   保留回合制 / 国策树+资源条+围城优化 / Godot 版 / 证推断设标注 / 效费第六维 / 停止时间）
2. `docs/demo-schematic.html` —— 双击投屏（agent 生成的 HTML 架构图，
   五层：史料→数据库→游戏系统→自动化测试→部署；同内容 Mermaid 版在 `docs/schematic.md`）
3. `docs/plan.md` —— 原有 Week-10 计划锚点（范围/非目标/检查命令）

**解说要点**：非目标清单防止跑偏（不做多人、不做云同步存档）；
每个关键历史数值必须带「证 / 推断 / 设」标签才能进游戏。

---

## Loop 2 · Automated Test Suite（现场跑 ≈90 秒）
**命令**：`powershell -ExecutionPolicy Bypass -File E:\508fp\_tools\demo_tests.ps1`
（全量 34 个：加 `-Full`，约 25 分钟——建议课前先跑一遍存屏，现场只跑快子集）

**现场跑的 5 个代表项与解说词**：
| 测试 | 类型 | 解说 |
|---|---|---|
| test_focus | 程序逻辑 | 国策树：政点支付、依赖链阻断（未完成「承先君之志」时变法枝被锁） |
| test_school | **历史边界** | 诸子百家门槛：燕国无「法家」→ 变法枝被锁；招揽游士后解锁。出处分级：秦=法兵纵横（证），燕招邹衍（证），塞上戍卒编制（设） |
| test_unit_class | **历史边界** | 特色独占：魏武卒魏国专属（荀子·议兵 证）；类克制数值：骑冲弓工杂 ×1.25（推断） |
| test_mediate_req | 外交逻辑 | 反向斡旋：对称关系键 ±8、金入账、信誉 +2 |
| test_save | 程序逻辑 | 全状态序列化一致：改金/政点/法律/城池归属 → 存 → 换国重置 → 读档逐项相等 |

**证据分级（据 / 推断 / 设）**：每条数值在 `data/units.json` 的 rationale/citations
字段里挂出处——证=原文明载（如「天下之强弓劲弩皆从韩出」→ 韩强弩独占）；
推断=据出土/间接记载拟补（乘广王卒车载强弓）；设=无直接记载的编制细节（塞上戍卒）。

**页面定位器 / 截止规则**：
- Playwright 用 URL+canvas 尺寸断言而非 fragile 选择器（游戏是 canvas，无 DOM 控件）
- 截止规则：内容封顶在「秦并天下」——武将数据含战国至秦末（韩信等归入汉系，
  游戏内不可用因为无汉势力）；结束判定即「初并天下」编年。

---

## Loop 3 · Automatic Browser Loop（现场跑 ≈90 秒）
**命令**：`node E:\508fp\zhanguo-godot\docs\loop3_browser_check.js`
（等价物：`cd zhanguo-godot\e2e && npx playwright test`）

**自动做的事**：
1. 无头 Chromium（SwiftShader 兜底）打开线上 URL
2. 关键资源 200：boot.html / index3.js / index3.wasm / index3.pck
3. 等待引擎启动（canvas 高度 > 400）
4. 自动操作：选秦开局 → 关新手引导 → 点地图缩放 ＋（验证输入活着）
5. 收集 console error / pageerror（要求 0 条）
6. 自动截图两张到 `docs/e2e-shots/`（01 选国界面、02 开局+国策树）

**踩过的坑（讲给听众的彩蛋）**：
- 自动化浏览器无硬件 WebGL → 空项目也只 2.7 FPS → 必须用「事件到达」断言而非像素对比
- headless 模式没有 GUI 输入管线 → test_map_input 必须真窗口跑
- workers.dev 内地被墙 → 已备离线 exe 包

---

## Loop 4 · Friends' Feedback → Regression Test（待补）
用户指示先等一下。占位：
- 原 Week-10 反馈记录在 `docs/user-feedback.md`（两位朋友）
- 收到新反馈后的流程：反馈原文 → 定位根因 → 修复 → **新增一条回归测试锁死** →
  计入 `docs/optimize-log.md`（现有 46 轮记录可作范例）

---

## 公网地址
- 主站：https://zhanguo-godot.zhanguo-godot.workers.dev/
- 镜像：https://wangsizhangyang-cloud.github.io/zhanguo-qunxiong/
- 离线包：`E:\508fp\dist_win\战国群雄_离线版.zip`
