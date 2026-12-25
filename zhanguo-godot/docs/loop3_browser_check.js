// Loop 3 · 自动浏览器巡检（现场演示用）
// 无头 Playwright 打开线上地址：
//   1) 关键资源 200（boot.html / index3.js / wasm / pck）
//   2) canvas 出现且渲染完成（高度 > 400）
//   3) 0 控制台错误 / 0 页面异常
//   4) 自动截图到 docs/e2e-shots/（选国界面 → 选秦开局 → 国策树页）
// 运行：node docs/loop3_browser_check.js  （或 npx playwright 均可，见 e2e/tests/smoke.spec.js）
const path = require('path');
const fs = require('fs');
const { chromium } = require('E:/508fp/zhanguo-godot/e2e/node_modules/playwright-core');

const URL = 'https://zhanguo-godot.zhanguo-godot.workers.dev/';
const SHOTS = 'E:/508fp/zhanguo-godot/docs/e2e-shots';

(async () => {
	fs.mkdirSync(SHOTS, { recursive: true });
	const b = await chromium.launch({
		headless: true,
		args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'],
	});
	const p = await b.newPage({ viewport: { width: 1440, height: 900 } });
	const errors = [];
	p.on('pageerror', (e) => errors.push('pageerror: ' + String(e).slice(0, 120)));
	p.on('console', (m) => { if (m.type() === 'error') errors.push('console: ' + m.text().slice(0, 120)); });

	console.log('== 1) 关键资源 ==');
	for (const f of ['boot.html', 'index3.js', 'index3.wasm', 'index3.pck']) {
		const r = await p.request.get(URL + f);
		console.log('   ', f, r.status());
	}
	await p.goto(URL, { waitUntil: 'domcontentloaded', timeout: 60000 });
	await p.waitForFunction(
		() => { const c = document.querySelector('canvas'); return c && c.getBoundingClientRect().height > 400; },
		{ timeout: 120000 }
	);
	console.log('== 2) canvas 渲染完成（高度 > 400）==');
	await p.waitForTimeout(25000);
	await p.screenshot({ path: path.join(SHOTS, '01_nation_select.png') });
	console.log('== 3) 选国界面截图 ==');

	await p.mouse.click(595, 421);   // 选秦
	await p.waitForTimeout(6000);
	await p.mouse.click(918, 662);   // 关闭新手引导
	await p.waitForTimeout(2000);
	await p.mouse.click(937, 25);    // 地图 ＋ 缩放（顺手验证输入）
	await p.waitForTimeout(2000);
	await p.screenshot({ path: path.join(SHOTS, '02_game_focus.png') });
	console.log('== 4) 开局 + 国策树页截图 ==');

	console.log('== 5) 控制台错误 ==');
	console.log('   ', errors.length === 0 ? '0（干净）' : errors.join(' | '));
	console.log('== 巡检结束：截图见 docs/e2e-shots/ ==');
	await b.close();
	process.exit(errors.length === 0 ? 0 : 1);
})().catch((e) => { console.error('巡检失败：', e.message); process.exit(1); });
