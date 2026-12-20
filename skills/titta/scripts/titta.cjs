#!/usr/bin/env node
// titta.cjs: load pages in a real browser and report what a person would hit.
//
// For each URL, width and colour scheme: a full-page screenshot, console errors and warnings,
// uncaught page errors, failed requests and HTTP responses >= 400. Optionally the keyboard
// focus order (--keys). Writes PNGs and report.json to --out and prints a short summary.
//
// Needs the `playwright` package (see SKILL.md for the one-time install). Uses the installed
// Google Chrome when present, so no browser download is needed; falls back to Playwright's
// own Chromium.
//
// Usage:
//   node titta.cjs --url http://127.0.0.1:18090/ [--url …] [--out DIR]
//                  [--widths 320,768,1280] [--schemes light,dark] [--keys 25]
//                  [--wait SELECTOR] [--cookie name=value] [--headed]
//
// Exit code: 0 when nothing failed, 1 when any page had errors, 2 on bad usage.

"use strict";

const fs = require("fs");
const path = require("path");

function parseArgs(argv) {
  const opts = { urls: [], out: "titta-out", widths: [320, 768, 1280], schemes: ["light", "dark"], keys: 0, wait: "", cookies: [], headed: false };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    const next = () => {
      if (i + 1 >= argv.length) usage(`${a} needs a value`);
      return argv[++i];
    };
    switch (a) {
      case "--url": opts.urls.push(next()); break;
      case "--out": opts.out = next(); break;
      case "--widths": opts.widths = next().split(",").map((w) => parseInt(w, 10)).filter((w) => w > 0); break;
      case "--schemes": opts.schemes = next().split(",").filter((s) => s === "light" || s === "dark"); break;
      case "--keys": opts.keys = parseInt(next(), 10) || 0; break;
      case "--wait": opts.wait = next(); break;
      case "--cookie": opts.cookies.push(next()); break;
      case "--headed": opts.headed = true; break;
      case "-h": case "--help": usage(); break;
      default: usage(`unknown argument ${a}`);
    }
  }
  if (opts.urls.length === 0) usage("give at least one --url");
  if (opts.widths.length === 0 || opts.schemes.length === 0) usage("--widths and --schemes need at least one value");
  return opts;
}

function usage(msg) {
  if (msg) process.stderr.write(`titta: ${msg}\n`);
  process.stderr.write("usage: node titta.cjs --url URL [--url URL] [--out DIR] [--widths 320,768,1280] [--schemes light,dark] [--keys N] [--wait SELECTOR] [--cookie name=value] [--headed]\n");
  process.exit(msg ? 2 : 0);
}

function slug(u) {
  const { host, pathname, search } = new URL(u);
  return (host + pathname + search).replace(/[^a-zA-Z0-9]+/g, "-").replace(/^-|-$/g, "").slice(0, 80) || "page";
}

async function launch(chromium, headed) {
  try {
    return await chromium.launch({ channel: "chrome", headless: !headed });
  } catch (_) {
    return await chromium.launch({ headless: !headed });
  }
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  let chromium;
  try {
    ({ chromium } = require("playwright"));
  } catch (_) {
    process.stderr.write("titta: the playwright package is not installed; see the install step in SKILL.md\n");
    process.exit(2);
  }
  fs.mkdirSync(opts.out, { recursive: true });
  const browser = await launch(chromium, opts.headed);
  const report = [];
  let failed = false;

  for (const url of opts.urls) {
    for (const scheme of opts.schemes) {
      for (const width of opts.widths) {
        const context = await browser.newContext({ viewport: { width, height: 900 }, colorScheme: scheme, reducedMotion: "reduce" });
        if (opts.cookies.length) {
          const { origin } = new URL(url);
          await context.addCookies(opts.cookies.map((c) => {
            const eq = c.indexOf("=");
            return { name: c.slice(0, eq), value: c.slice(eq + 1), url: origin };
          }));
        }
        const page = await context.newPage();
        const entry = { url, scheme, width, status: 0, console: [], pageErrors: [], badResponses: [], failedRequests: [], horizontalScroll: false, focusOrder: [], screenshot: "" };

        page.on("console", (m) => {
          if (m.type() === "error" || m.type() === "warning") entry.console.push(`${m.type()}: ${m.text()}`);
        });
        page.on("pageerror", (e) => entry.pageErrors.push(String(e && e.message ? e.message : e)));
        page.on("requestfailed", (r) => entry.failedRequests.push(`${r.method()} ${r.url()}: ${r.failure() ? r.failure().errorText : "failed"}`));
        page.on("response", (r) => {
          if (r.status() >= 400) entry.badResponses.push(`${r.status()} ${r.request().method()} ${r.url()}`);
        });

        try {
          const resp = await page.goto(url, { waitUntil: "networkidle", timeout: 30000 });
          entry.status = resp ? resp.status() : 0;
          if (opts.wait) await page.waitForSelector(opts.wait, { timeout: 10000 });
          entry.horizontalScroll = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth + 1);
          if (opts.keys > 0) {
            for (let k = 0; k < opts.keys; k++) {
              await page.keyboard.press("Tab");
              entry.focusOrder.push(await page.evaluate(() => {
                const el = document.activeElement;
                if (!el || el === document.body) return "(body)";
                const name = (el.getAttribute("aria-label") || el.innerText || el.getAttribute("value") || el.getAttribute("name") || "").trim().replace(/\s+/g, " ").slice(0, 40);
                const visible = getComputedStyle(el).outlineStyle !== "none" || getComputedStyle(el).boxShadow !== "none";
                return `${el.tagName.toLowerCase()}${el.id ? "#" + el.id : ""} "${name}"${visible ? "" : " (no visible focus style)"}`;
              }));
            }
          }
          entry.screenshot = path.join(opts.out, `${slug(url)}-${width}-${scheme}.png`);
          await page.screenshot({ path: entry.screenshot, fullPage: true });
        } catch (e) {
          entry.pageErrors.push(`load: ${e.message.split("\n")[0]}`);
        }

        if (entry.status >= 400 || entry.pageErrors.length || entry.badResponses.length || entry.failedRequests.length || entry.console.some((c) => c.startsWith("error")) || entry.horizontalScroll) {
          failed = true;
        }
        report.push(entry);
        await context.close();
      }
    }
  }
  await browser.close();

  fs.writeFileSync(path.join(opts.out, "report.json"), JSON.stringify(report, null, 2));
  for (const e of report) {
    const problems = [];
    if (e.status >= 400 || e.status === 0) problems.push(`status ${e.status}`);
    if (e.horizontalScroll) problems.push("horizontal scroll");
    for (const list of [e.pageErrors, e.badResponses, e.failedRequests, e.console]) problems.push(...list);
    process.stdout.write(`${problems.length ? "FAIL" : "ok  "}  ${e.width}px ${e.scheme}  ${e.url}\n`);
    for (const p of problems) process.stdout.write(`        ${p}\n`);
    if (e.focusOrder.length) process.stdout.write(`        focus: ${e.focusOrder.join(" → ")}\n`);
  }
  process.stdout.write(`screenshots and report.json in ${opts.out}\n`);
  process.exit(failed ? 1 : 0);
}

main().catch((e) => {
  process.stderr.write(`titta: ${e.stack || e}\n`);
  process.exit(1);
});
