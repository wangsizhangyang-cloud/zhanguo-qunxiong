import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './tests',
  timeout: 300000,
  retries: 2,
  use: {
    actionTimeout: 120000,
    launchOptions: {
      // 无 GPU 环境用 SwiftShader 软件渲染跑 WebGL2（Godot 4 web 需要）
      args: [
        '--use-gl=angle',
        '--use-angle=swiftshader',
        '--enable-unsafe-swiftshader',
      ],
    },
  },
  reporter: [['list']],
});
