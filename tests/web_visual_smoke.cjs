const { chromium } = require("playwright");
const sharp = require("sharp");
const http = require("http");
const fs = require("fs");
const path = require("path");

(async () => {
  const root = path.resolve("build");
  const mime = {
    ".html": "text/html; charset=utf-8",
    ".js": "text/javascript; charset=utf-8",
    ".wasm": "application/wasm",
    ".pck": "application/octet-stream",
    ".json": "application/json",
    ".png": "image/png",
    ".svg": "image/svg+xml",
    ".css": "text/css; charset=utf-8"
  };
  const server = http.createServer((req, res) => {
    const requestPath = decodeURIComponent((req.url || "/").split("?")[0]);
    const target = path.resolve(root, "." + (requestPath === "/" ? "/index.html" : requestPath));
    if (target !== root && !target.startsWith(root + path.sep)) {
      res.writeHead(403).end("Forbidden");
      return;
    }
    fs.readFile(target, (error, data) => {
      if (error) {
        res.writeHead(error.code === "ENOENT" ? 404 : 500).end(error.message);
        return;
      }
      res.writeHead(200, {
        "Content-Type": mime[path.extname(target)] || "application/octet-stream",
        "Cross-Origin-Opener-Policy": "same-origin",
        "Cross-Origin-Embedder-Policy": "require-corp"
      });
      res.end(data);
    });
  });
  let browser;
  try {
    await new Promise((resolve, reject) => {
      server.once("error", reject);
      server.listen(8765, "127.0.0.1", resolve);
    });

    browser = await chromium.launch({
      headless: true,
      args: [
        "--no-sandbox",
        "--enable-webgl",
        "--ignore-gpu-blocklist",
        "--use-gl=angle",
        "--use-angle=swiftshader",
        "--enable-unsafe-swiftshader"
      ]
    });
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
    const pageErrors = [];
    const criticalFailures = [];
    page.on("pageerror", error => pageErrors.push(error.message));
    page.on("requestfailed", request => {
      if (request.url().includes(".wasm") || request.url().includes(".pck")) {
        criticalFailures.push(request.url() + " :: " + request.failure()?.errorText);
      }
    });

    await page.goto("http://127.0.0.1:8765/", { waitUntil: "domcontentloaded", timeout: 30000 });
    await page.waitForFunction(() => {
      const canvas = document.querySelector("canvas");
      return canvas && canvas.width > 0 && canvas.height > 0;
    }, null, { timeout: 45000 });
    await page.waitForTimeout(15000);

    const canvas = page.locator("canvas").first();
    const canvasBounds = await canvas.boundingBox();
    if (!canvasBounds || canvasBounds.width < 1 || canvasBounds.height < 1) {
      throw new Error("Game canvas has no visible browser bounds");
    }

    // Capture the actual in-game A/B/C selector states for owner review.
    // Coordinates are relative to the 1280x720 Godot viewport and scaled to
    // the canvas bounds, so this works at the browser smoke-test resolution.
    const reviewDir = path.join(root, "visual-review");
    fs.mkdirSync(reviewDir, { recursive: true });
    const styleButtons = [
      { id: "a", x: 55, y: 130 },
      { id: "b", x: 165, y: 130 },
      { id: "c", x: 277, y: 130 }
    ];
    const reviewCaptures = [];
    for (const style of styleButtons) {
      const clickX = canvasBounds.x + canvasBounds.width * (style.x / 1280);
      const clickY = canvasBounds.y + canvasBounds.height * (style.y / 720);
      await page.mouse.click(clickX, clickY);
      await page.waitForTimeout(1200);
      const capture = await page.screenshot({ type: "png" });
      fs.writeFileSync(path.join(reviewDir, `style-${style.id}.png`), capture);
      reviewCaptures.push(capture);
      console.log(`Captured style ${style.id.toUpperCase()} after click at ${Math.round(clickX)},${Math.round(clickY)}`);
    }
    const thumbnails = await Promise.all(reviewCaptures.map((capture) =>
      sharp(capture).resize(120, 75).removeAlpha().raw().toBuffer()
    ));
    const meanPixelDifference = (a, b) => {
      let difference = 0;
      for (let i = 0; i < a.length; i++) difference += Math.abs(a[i] - b[i]);
      return difference / a.length;
    };
    const diffAB = meanPixelDifference(thumbnails[0], thumbnails[1]);
    const diffAC = meanPixelDifference(thumbnails[0], thumbnails[2]);
    console.log(`A/B/C screenshot mean pixel differences: AB=${diffAB.toFixed(3)}, AC=${diffAC.toFixed(3)}`);
    if (diffAB < 0.15 || diffAC < 0.15) {
      throw new Error("A/B/C selector did not produce distinct in-game environment screenshots");
    }
    fs.writeFileSync(path.join(reviewDir, "index.html"), `<!doctype html>
<html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>SCRAP EMPIRE — A/B/C Environment Review</title>
<style>body{margin:0;padding:24px;background:#171b1d;color:#eee;font:16px system-ui}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:18px}figure{margin:0}img{display:block;width:100%;height:auto;border:1px solid #566;box-shadow:0 8px 24px #0008}figcaption{padding:10px 2px;font-weight:600}</style>
<h1>SCRAP EMPIRE — 环境风格对比</h1><main>
<figure><img src="style-a.png"><figcaption>A · 真实工业风</figcaption></figure>
<figure><img src="style-b.png"><figcaption>B · 明亮现代风</figcaption></figure>
<figure><img src="style-c.png"><figcaption>C · 废旧粗犷风</figcaption></figure>
</main></html>`);
    // A WebGL canvas is continuously repainted, so locator.screenshot() may
    // wait forever for visual stability. Capture the viewport directly and
    // crop the canvas region; page.screenshot() does not require a stable node.
    const viewportImage = await page.screenshot({ type: "png", timeout: 60000 });
    const image = await sharp(viewportImage).extract({
      left: Math.max(0, Math.round(canvasBounds.x)),
      top: Math.max(0, Math.round(canvasBounds.y)),
      width: Math.max(1, Math.min(Math.round(canvasBounds.width), 1440 - Math.max(0, Math.round(canvasBounds.x)))),
      height: Math.max(1, Math.min(Math.round(canvasBounds.height), 900 - Math.max(0, Math.round(canvasBounds.y))))
    }).png().toBuffer();
    const { data, info } = await sharp(image).removeAlpha().raw().toBuffer({ resolveWithObject: true });
    const colors = new Set();
    for (let i = 0; i < data.length; i += 3 * 12) {
      const r = data[i] >> 4;
      const g = data[i + 1] >> 4;
      const b = data[i + 2] >> 4;
      colors.add((r << 8) | (g << 4) | b);
    }
    const stats = await sharp(image).stats();
    const meanStdDev = stats.channels.slice(0, 3).reduce((sum, channel) => sum + channel.stdev, 0) / 3;
    console.log(JSON.stringify({
      canvas: { width: info.width, height: info.height },
      sampledColorBuckets: colors.size,
      meanChannelStdDev: meanStdDev,
      pageErrors,
      criticalFailures
    }, null, 2));

    if (pageErrors.length || criticalFailures.length) {
      throw new Error("Browser runtime errors detected");
    }
    if (colors.size < 40 || meanStdDev < 8) {
      throw new Error("Canvas appears blank or failed to render a visible game scene");
    }
    console.log("Browser visual smoke test passed: rendered canvas contains scene detail.");
  } finally {
    if (browser) await browser.close();
    server.close();
  }
})().catch(error => {
  console.error(error);
  process.exit(1);
});
