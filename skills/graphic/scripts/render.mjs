#!/usr/bin/env node
import { execFileSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { homedir } from "node:os";
import { basename, dirname, extname, join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { parseArgs as parseCliArgs } from "node:util";

const PRESETS = {
  "4:5": { width: 800, height: 1000 },
  "1:1": { width: 880, height: 880 },
  "16:9": { width: 1200, height: 675 },
};

function parsePositiveNumber(raw, label) {
  const value = Number(raw);
  if (!Number.isFinite(value) || value <= 0) {
    throw new Error(`Invalid ${label}: expected a positive number, got ${JSON.stringify(raw)}`);
  }
  return value;
}

function parseArgs(argv) {
  const { values, positionals } = parseCliArgs({
    args: argv,
    options: {
      out: { type: "string", short: "o" },
      size: { type: "string" },
      width: { type: "string" },
      height: { type: "string" },
      scale: { type: "string" },
    },
    allowPositionals: true,
    strict: true,
  });

  if (positionals.length === 0) {
    throw new Error("Usage: node render.mjs <input.html> [--out <output.png>] [--size 4:5|1:1|16:9] [--scale 2]");
  }
  if (positionals.length > 1) {
    throw new Error(`Unknown argument: ${positionals[1]}`);
  }

  const args = {
    input: positionals[0],
    output: null,
    width: null,
    height: null,
    scale: 2,
  };

  if (values.out !== undefined) {
    if (values.out.trim() === "") {
      throw new Error("Invalid --out: expected a non-empty output path");
    }
    args.output = values.out;
  }

  if (values.size !== undefined) {
    if (!Object.hasOwn(PRESETS, values.size)) {
      throw new Error(`Unknown --size preset. Use one of: ${Object.keys(PRESETS).join(", ")}`);
    }
    args.width = PRESETS[values.size].width;
    args.height = PRESETS[values.size].height;
  }

  if (values.width !== undefined) {
    args.width = parsePositiveNumber(values.width, "--width");
  }
  if (values.height !== undefined) {
    args.height = parsePositiveNumber(values.height, "--height");
  }
  if (values.scale !== undefined) {
    args.scale = parsePositiveNumber(values.scale, "--scale");
  }

  return args;
}

function readDimensionsFromHtml(html) {
  const widthMatch = html.match(/data-width="([^"]*)"/);
  const heightMatch = html.match(/data-height="([^"]*)"/);
  return {
    width: widthMatch ? parsePositiveNumber(widthMatch[1], "data-width") : 800,
    height: heightMatch ? parsePositiveNumber(heightMatch[1], "data-height") : 1000,
  };
}

function parseChromiumRevision(name) {
  const match = /^chromium-(\d+)$/.exec(name);
  return match ? Number(match[1]) : -1;
}

function findPlaywrightChromium() {
  const cacheDirs = [
    join(homedir(), "Library", "Caches", "ms-playwright"),
    join(homedir(), ".cache", "ms-playwright"),
  ];

  for (const cacheDir of cacheDirs) {
    if (!existsSync(cacheDir)) continue;
    const entries = readdirSync(cacheDir)
      .filter((name) => name.startsWith("chromium-"))
      .sort((a, b) => {
        const diff = parseChromiumRevision(b) - parseChromiumRevision(a);
        return diff !== 0 ? diff : b.localeCompare(a);
      });

    for (const entry of entries) {
      const candidates = [
        join(cacheDir, entry, "chrome-mac-arm64", "Google Chrome for Testing.app", "Contents", "MacOS", "Google Chrome for Testing"),
        join(cacheDir, entry, "chrome-mac-x64", "Google Chrome for Testing.app", "Contents", "MacOS", "Google Chrome for Testing"),
        join(cacheDir, entry, "chrome-linux", "chrome"),
      ];
      for (const candidate of candidates) {
        if (existsSync(candidate)) return candidate;
      }
    }
  }
  return null;
}

function findBrowser() {
  if (process.env.CHROME_PATH && existsSync(process.env.CHROME_PATH)) {
    return process.env.CHROME_PATH;
  }

  const pw = findPlaywrightChromium();
  if (pw) return pw;

  const systemCandidates = [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser",
    "/Applications/Arc.app/Contents/MacOS/Arc",
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser",
  ];

  for (const candidate of systemCandidates) {
    if (existsSync(candidate)) return candidate;
  }

  throw new Error(
    "No Chromium/Chrome binary found. Set CHROME_PATH or install Playwright Chromium (`npx playwright install chromium`).",
  );
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  const inputPath = resolve(args.input);
  if (!existsSync(inputPath)) {
    throw new Error(`Input HTML not found: ${inputPath}`);
  }

  const html = readFileSync(inputPath, "utf8");
  const defaults = readDimensionsFromHtml(html);
  const width = args.width ?? defaults.width;
  const height = args.height ?? defaults.height;
  const scale = args.scale;

  const outputPath = args.output
    ? resolve(args.output)
    : join(dirname(inputPath), `${basename(inputPath, extname(inputPath))}.png`);

  const browser = findBrowser();
  const fileUrl = pathToFileURL(inputPath).href;

  execFileSync(
    browser,
    [
      "--headless=new",
      "--disable-gpu",
      "--hide-scrollbars",
      "--no-first-run",
      "--no-default-browser-check",
      `--window-size=${width},${height}`,
      `--force-device-scale-factor=${scale}`,
      "--virtual-time-budget=3000",
      `--screenshot=${outputPath}`,
      fileUrl,
    ],
    { stdio: ["ignore", "pipe", "pipe"] },
  );

  if (!existsSync(outputPath) || statSync(outputPath).size === 0) {
    throw new Error(`Screenshot was not written to ${outputPath}`);
  }

  console.log(`${outputPath} (${width * scale}x${height * scale})`);
}

main();
