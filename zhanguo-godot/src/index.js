// zhanguo-godot Worker：dist/ 里 index2.wasm / index2.pck 是原地 gzip 存储以通过
// 25 MiB 资产上限（AGENTS.md 规约）。Workers 静态资产不读 _headers，且经 Worker
// 重组的响应带 Content-Encoding 头时浏览器不会代理解压——因此在边缘流式解压，
// 由 Cloudflare 按客户端 Accept-Encoding 自动再压缩。
export default {
	async fetch(request, env) {
		const url = new URL(request.url);
		// 入口 HTML：绕过边缘资产缓存（'/' 曾缓存旧版 html 导致部署卡住）
		if (url.pathname === "/") {
			return Response.redirect(url.origin + "/boot.html", 302);
		}
		if (url.pathname.endsWith(".html")) {
			const resp = await env.ASSETS.fetch(new Request("https://asset.internal/boot.html"));
			const headers = new Headers(resp.headers);
			headers.set("Cache-Control", "no-store");
			headers.set("Content-Type", "text/html; charset=utf-8");
			return new Response(resp.body, { status: resp.status, headers });
		}
		const response = await env.ASSETS.fetch(request);
		const path = url.pathname;
		if ((path.endsWith(".wasm") || path.endsWith(".pck")) && request.method === "GET" && response.body) {
			const headers = new Headers(response.headers);
			headers.delete("Content-Encoding");
			headers.set("Content-Type", path.endsWith(".wasm") ? "application/wasm" : "application/octet-stream");
			const stream = response.body.pipeThrough(new DecompressionStream("gzip"));
			return new Response(stream, { status: response.status, headers });
		}
		return response;
	},
};
