---
framework: react
theme: exhibit
title: "四个反馈循环：从 localhost 到公开交付"
routerMode: hash
layout: cover
kicker: Digital Humanities · Week 10 展示
meta: 10 分钟展示
duration: 10min
timer: countdown
---

# 四个反馈循环

战国群雄 · 从 localhost 到公开交付

::by::

构思 → 部署 → 测试 → 玩家反馈

<!--
0:00–0:30 · 30 秒

口播：第 9 周大家看了游戏本身。今天换一个角度：展示让这个项目能走到公开交付的四个反馈循环——构思循环、部署循环、自动测试循环、和真人反馈循环。每个循环都落在仓库里的具体文件上，可以现场打开验证。
-->

---
kicker: 本周路线
---

# 今天的展示路线：每个循环都有实物

<div class="cols">
<div>
<div class="head">四个循环 · 四组实物</div>
<p style="font-size: 24px; line-height: 1.9;">
① <b>构思循环</b> → <code>docs/plan.md</code>（冻结范围）+ <code>docs/schematic.png</code><br/>
② <b>部署循环</b> → 两个公开 https 网址<br/>
③ <b>测试循环</b> → 25脚本 + Playwright 冒烟 + 配色护栏<br/>
④ <b>反馈循环</b> → <code>docs/user-feedback.md</code>：投诉变测试
</p>
</div>
<div class="red">
<div class="head">现场可验证</div>
<p style="font-size: 24px; line-height: 1.9;">
每个循环结束时，仓库里都多出<b>能被机器检查的产物</b>：计划文件、部署 URL、通过的测试、防回归断言。<br/><br/>
循环的终点不是"做完了"，而是"坏不了"。
</p>
</div>
</div>

> 演示顺序即依赖顺序：没冻结范围就不敢部署，没部署就没人测，没人测就没有回归测试。

::foot::

Week 10 instructions：ideation loop / public deploy / automated testing / playtesting

<!--
0:30–1:10 · 40 秒

口播：强调"实物"二字。每个循环不讲感想，只讲它产生了什么文件、什么 URL、什么测试。结尾一句：终点不是做完，而是坏不了。
-->

---
kicker: 循环 ① 构思
---

# 先冻结意图，再让 agent 动手

<div class="cols">
<div>
<div class="head">Plan 模式 → 书面计划 → 架构图</div>
<p style="font-size: 23px; line-height: 1.85;">
切到 <b>Plan 模式（Tab）</b>：让 agent 复述项目范围、历史边界、三个开放问题，答完才许写码。<br/><br/>
共识落进 <code>docs/plan.md</code>：<b>冻结范围 + 非目标清单</b>（教学关/agent 留在原型、水师延后……）。<br/><br/>
再让 agent 生成架构图 <code>docs/schematic.png</code>：四层 + 证据等级上墙。
</p>
</div>
<div class="red">
<div class="head">架构图 · docs/schematic.png</div>
<div class="frame fit" style="padding: 0; border: none;">
<img src="/schematic.png" alt="项目架构与证据等级图" style="width: 100%; height: 420px; object-fit: contain; display: block;" />
</div>
<p style="font-size: 19px; line-height: 1.6; color: #8fa3ad;">四层 + 部署/验证路径 + 据/推断/设标签，全部上墙</p>
</div>
</div>

> 构思循环的产物不是"想法"，是一份 agent 不能越界的合同。

::foot::

现场展示：打开 docs/plan.md 非目标清单；docs/schematic.png

<!--
1:10–2:20 · 70 秒

口播：讲一个真实教训：不写非目标清单，agent 会热心地给你加功能。收尾：构思循环的产物是合同。然后说"架构图单独看一页"翻页。
-->

---
kicker: 循环 ① 构思 · 架构图
---

# 架构图：四层 + 证据等级上墙

<div class="frame fit" style="padding: 0; border: none; margin-top: 6px;">
<img src="/schematic.png" alt="项目架构与证据等级图" style="width: 100%; height: 560px; object-fit: contain; display: block;" />
</div>

> 资料层全据 · 规则层设 · 战略层推断 · 部署与验证路径一目了然

::foot::

指向图中四个 据/推断/设 标签；底部第四格说明 agent 留在原型

<!--
2:20–3:00 · 40 秒

口播：快速走读：左一是资料层，190 将、1215 条带原文战报——全据；左二规则层，公式是我们设计的——设；右二战略层，国策树节点带引文——引文是据，效果是推断；最右下一格：agent 留在原型，没上船。这张图就是论文第 3 节的插图。
-->

---
kicker: 循环 ② 部署
---

# 任何人打开浏览器就能玩

<div class="cols">
<div>
<div class="head">Cloudflare Worker（主）</div>
<p style="font-size: 23px; line-height: 1.85;">
<b>zhanguo-godot.workers.dev</b><br/><br/>
Worker 做三件事：<code>/</code> 302 → no-store 启动页（绕开边缘缓存旧构建）→ 按 Accept-Encoding 边缘压缩流式传输 <code>index3.wasm / index3.pck</code>。<br/><br/>
GitHub Pages 镜像：未压缩原件，双保险。
</p>
</div>
<div class="red">
<div class="head">踩过的坑</div>
<p style="font-size: 23px; line-height: 1.85;">
① 边缘缓存把旧 HTML 发给玩家 → 302 + no-store 解决；<br/>
② 37MB 导出包 → <code>.gdignore</code> 排除 e2e/docs/dist；<br/>
③ API key 永不进浏览器——本项目甚至不需要运行时 API（原型 agent 走本地代理）。
</p>
</div>
</div>

> 部署循环 = 每次改动后重新导出 → 压缩 → 部署 → 用另一个设备打开验证。

<div class="cols">
<div style="text-align:center;">
<div class="head" style="text-align:center;">现场扫码即玩</div>
<div class="frame fit" style="padding: 10px; display:inline-block;">
<img src="/qr-live-url.png" alt="扫码打开游戏" style="width: 220px; height: 220px; display: block;" />
</div>
<p style="font-size: 20px; color:#8fa3ad;">zhanguo-godot.workers.dev</p>
</div>
</div>

::foot::

现场展示：手机/另一台电脑打开 https://zhanguo-godot.zhanguo-godot.workers.dev

<!--
3:00–4:30 · 90 秒

口播：现场用手机打开 URL。讲 302 那个坑：部署了新构建，玩家却拿到旧 HTML——边缘缓存。测试者在另一台设备上玩，这正是第 4 循环的前提。
-->

---
kicker: 循环 ③ 自动测试
---

# 三层测试：机器先于玩家看见回归

<div class="cols">
<div>
<div class="head">第 1–2 层：引擎内</div>
<p style="font-size: 23px; line-height: 1.85;">
<b>25自检脚本</b>（<code>--headless</code> 跑真实引擎）：地图连通、战役、外交、调停、谈判、官员、百家、国策树、战术、关隘、存读档、结局、35 回合 soak。<br/><br/>
提交前全部 PASS，机器先于玩家看见回归。
</p>
</div>
<div class="red">
<div class="head">第 3 层：部署后</div>
<p style="font-size: 23px; line-height: 1.85;">
<b>Playwright 冒烟</b>打两个真实 URL：<br/>
· 四个关键资产全 200<br/>
· 软件渲染（SwiftShader）等到 canvas<br/>
· <b>0 控制台错误</b><br/><br/>
原型另有 WCAG 配色护栏 + 空格结束回合交互测试。
</p>
</div>
</div>

> 历史护栏也进测试：引用可解析、战报带原文、克制关系无环。

::foot::

现场展示：跑 npm test；展示 25 脚本清单

<!--
4:30–6:30 · 120 秒

口播：现场跑一次测试（npm test，约 2 分钟里先跑无头部分）。强调历史护栏和游戏规则用同一套机制验证：引用断了测试会红，地图断了测试也会红。对这门课来说，两者都是"史实出了问题"。
-->

---
kicker: 循环 ④ 玩家反馈
---

# 两份投诉，两道永久测试

<div class="cols">
<div>
<div class="head">投诉 → 修复 → 锁死</div>
<p style="font-size: 23px; line-height: 1.9;">
<b>测试者一：配色刺眼</b><br/>
几分钟后眼睛累 → 调软深底文字对比 → <code>theme-contrast.test.mjs</code>：WCAG AA 断言（正文≥4.5，强调≥3），刺眼配色回归即构建失败。<br/><br/>
<b>测试者二：操作繁琐</b><br/>
调兵/回合确认点击太多 → 精简为合并操作 + 空格热键 → <code>turn-flow.spec.mjs</code>：一键结束回合必须推进回合数，0 控制台错误。
</p>
</div>
<div class="red">
<div class="head">为什么写进测试</div>
<p style="font-size: 23px; line-height: 1.9;">
修 bug 不难，难的是<b> bug 不回来</b>。<br/><br/>
把每条投诉翻译成断言， testers 就变成了永久的守卫——他们免费值夜班。<br/><br/>
完整记录：<code>docs/user-feedback.md</code>（谁、做了什么、坏了什么、怎么修、哪个测试守着）。
</p>
</div>
</div>

> 反馈循环的终点：每条投诉都变成一台永动机哨兵。

::foot::

现场展示：打开 docs/user-feedback.md；跑 theme-contrast 测试

<!--
6:30–8:30 · 120 秒

口播：这是本周最重要的一环。测试者一抱怨配色——我第一反应是"这不是 bug 是口味"，但她的反馈是对的：可读性是设计缺陷不是外观偏好。测试者二抱怨繁琐——空格键原来就有，但藏在大段说明文字里；把它提为一等公民并写测试。金句收尾：testers 变成永久守卫，免费值夜班。
-->

---
kicker: 结语
---

# 之后努力的方向

<div class="cols">
<div>
<div class="head">三个方向</div>
<p style="font-size: 22px; line-height: 1.75;">
<b>① 美术设计</b> —— 现在 190 张人物画风格不统一，界面也有点乱。接下来把画面弄好看，让引文标注看得清楚、但不抢戏。<br/><br/>
<b>② AI 参与别国战略决策</b> —— 现在电脑国家照脚本行动。想用在幽王身上验证过的那套 AI 对话技术，给各国君主当军师——让它们真的会合纵连横，而不是照表演。<br/><br/>
<b>③ 优化操作</b> —— 调兵已经简化过一轮，接下来继续做减法：能一键的不点两下，默认值给聪明点，少一点选择瘫痪。
</p>
</div>
</div>

<div class="cols">
<div style="text-align:center;">
<div class="frame fit" style="padding: 8px; display:inline-block;">
<img src="/qr-live-url.png" alt="扫码打开游戏" style="width: 140px; height: 140px; display: block;" />
</div>
<p style="font-size: 17px; color:#8fa3ad;">扫码试玩 · 有意见现场提（会变成下一个测试）</p>
</div>
</div>

<!--
8:30–9:00 · 30 秒（清单页已删，多出 1 分钟可留给提问或现场扫码）

口播：三个方向用大白话讲——画面要好看、AI 要会玩、操作要更顺。每个都接得住已有循环：美术接证据分级，AI 接记忆契约与输出校验，操作接回归测试。最后请求扫码提意见。
-->
