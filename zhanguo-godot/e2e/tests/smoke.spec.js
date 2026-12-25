import { test, expect } from '@playwright/test';

// Week 10 E2E 冒烟测试：对线上部署的 WebGL 构建验证
// 运行：cd zhanguo-godot/e2e && npx playwright test

const URLS = {
  'github-pages': 'https://wangsizhangyang-cloud.github.io/zhanguo-qunxiong/boot.html',
  'cloudflare': 'https://zhanguo-godot.zhanguo-godot.workers.dev/',
};

const ASSETS = ['boot.html', 'index3.js', 'index3.wasm', 'index3.pck'];

for (const [name, url] of Object.entries(URLS)) {
  test.describe(name, () => {
    test.use({ viewport: { width: 1440, height: 900 } });

    test('关键资源全部 200', async ({ request }) => {
      for (const f of ASSETS) {
        const resp = await request.get(url + f);
        expect(resp.ok(), `${f} 应为 2xx，实际 ${resp.status()}`).toBeTruthy();
      }
    });

    test('页面加载 0 控制台/页面错误，canvas 出现', async ({ page }) => {
      const errors = [];
      page.on('pageerror', (e) => errors.push(String(e)));
      page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });

      await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 60000 });
      await expect(page.locator('canvas')).toHaveCount(1, { timeout: 30000 });

      // 等引擎启动（wasm + pck 加载完成，进度条消失）
      await page.waitForFunction(
        () => {
          const c = document.querySelector('canvas');
          return c && c.getBoundingClientRect().height > 400;
        },
        { timeout: 180000 }
      );
      await page.waitForTimeout(30000); // 游戏渲染第一帧地图

      expect(errors, `不应有控制台错误: ${errors.join(' | ')}`).toEqual([]);
      await page.screenshot({ path: `screenshots/${name}-loaded.png` });
    });
  });
}
