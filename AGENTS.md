# AGENTS.md

这是 `508fp`（战国群雄期末项目）工作区的 agent 规则。

## 静态 / 编译门槛（改完任何代码先跑）

```bash
# Godot 无头回归（34 个自检脚本，全部必须 PASS；test_map_input 需真窗口由 runner 例外处理）
"E:\508fp\_tools\godot-4.7.2\godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path zhanguo-godot --script res://tests/<脚本名>.gd
```

一键方式：`cmd /c zhanguo-godot\run_tests.bat "E:\508fp\_tools\godot-4.7.2\godot\Godot_v4.7.2-stable_win64_console.exe"`
（第 40 轮已修 `%~dp0` 尾部反斜杠引号问题，`test_map_input` 自动改真窗口；也可 `_tools\run_tests.ps1` 看门狗逐项跑。）

## 测试分层

1. **静态门槛（<1s/项）**：上述 Godot 无头脚本（`tests/test_*.gd`，覆盖地图/内政/外交/战斗/战术/结局）。
2. **单元 / 集成**：同一批脚本即集成测试；Web 版数据一致性可对照 `data/*.json`。
   - **Web 原型测试**（配色对比护栏 + 回合流程 E2E）：`cd 战国群雄游戏\tests && npm test`
     - `npm run test:theme`：node --test 解析 `index.html` 的 `:root`，WCAG 对比断言（刺眼配色回歸即失败）
     - `npm run test:e2e`：Playwright（0 控制台错误、选秦开局、空格/按钮结束回合推进、软化为后主题生效）
3. **E2E（部署后）**：`cd zhanguo-godot/e2e && npx playwright test`（0 控制台错误、关键资源 200、canvas 出现）。

## 部署

- **Cloudflare Worker（主）**：`cd zhanguo-godot && npx wrangler deploy`
  - 網址：**https://zhanguo-godot.zhanguo-godot.workers.dev/**
  - `src/index.js` 接管：`/` 302 → `boot.html`（no-store，繞開邊緣緩存舊 html）；`index3.wasm`/`index3.pck` 流式解壓後由邊緣按 Accept-Encoding 自動壓縮
  - 資源名 `index3.*`：**每次 Web 導出後**須（1）gzip `index.wasm`/`index.pck`（2）重命名為 `index3.*`（3）`index.html`→`boot.html` 並修 `executable`/`fileSizes`/script src 引用（png 圖標名不改）
- **GitHub Pages 鏡像**：`deploy-gh/` 為未壓縮原文件 + `index.html` 跳轉入口；推 `gh-pages` 分支。Pages 發佈有 1–5 分鐘 Fastly 傳播窗口，E2E 404 多為傳播抖動。
- `e2e/`、`docs/`、`deploy-gh/`、`dist/` 已加 `.gdignore`，不進導出包（曾致 37MB pck）。

## 规则

- `sources/`（史料 txt）与各 `*.db` 只读，不就地编辑；清洗结果进 JSON/CSV 导出物。
- `dist/`、`deploy-gh/`、`.godot/`、`_tools/` 不提交（见 .gitignore；deploy-gh 通过独立 gh-pages 仓库推送）。
- 关键历史数值改动必须保留「证 / 推断 / 设」出处标签。
- 长自主任务前先读 `docs/plan.md` 的非目标清单。
