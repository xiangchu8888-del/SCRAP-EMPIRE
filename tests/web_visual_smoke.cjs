const { chromium } = require("playwright");
const sharp = require("sharp");
const { spawn } = require("child_process");

(async () => {
  const server = spawn("python3", ["-m", "http.server", "8765", "--directory", "build"], {
    stdio: "inherit"
  });
  let browser;
  try {
    await new Promise((resolve, reject) => {
      const timeout = setTimeout(() => reject(new Error("Local web server did not start")), 10000);
      const probe = () => {
        const req = require("http").get("http://127.0.0.1:8765/", (res) => {
          res.resume();
          clearTimeout(timeout);
          resolve();
        });
        req.on("error", () => setTimeout(probe, 250));
      };
      probe();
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
    const image = await canvas.screenshot();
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
    server.kill("SIGTERM");
  }
})().catch(error => {
  console.error(error);
  process.exit(1);
});
