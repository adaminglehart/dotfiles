#!/usr/bin/env bun
// Claude Code status line: model, reasoning effort, and context window usage.
// Input schema: https://code.claude.com/docs/en/statusline#available-data
import { readFileSync } from "node:fs";

type EffortLevel = "low" | "medium" | "high" | "xhigh" | "max";

interface StatusInput {
  model: { id: string; display_name: string };
  effort?: { level: EffortLevel };
  thinking: { enabled: boolean };
  context_window: {
    total_input_tokens: number;
    context_window_size: number;
    used_percentage: number | null;
  };
}

// Base ANSI colors follow the terminal theme in light and dark modes.
const reset = "\x1b[0m";
const bold = "\x1b[1m";
const gray = "\x1b[90m";
const red = "\x1b[31m";
const green = "\x1b[32m";
const yellow = "\x1b[33m";
const blue = "\x1b[34m";
const magenta = "\x1b[35m";
const cyan = "\x1b[36m";

const effortColors: Record<EffortLevel, string> = {
  low: green,
  medium: cyan,
  high: yellow,
  xhigh: magenta,
  max: red,
};

function formatTokens(tokens: number): string {
  if (tokens >= 1_000_000) return `${Number((tokens / 1_000_000).toFixed(1))}M`;
  if (tokens >= 1_000) return `${Math.round(tokens / 1_000)}k`;
  return `${tokens}`;
}

const input: StatusInput = JSON.parse(readFileSync(0, "utf8"));
const separator = ` ${gray}·${reset} `;
const segments = [`${bold}${blue}${input.model.display_name}${reset}`];

if (input.effort) {
  segments.push(`${effortColors[input.effort.level]}${input.effort.level}${reset}`);
}
if (!input.thinking.enabled) {
  segments.push(`${gray}thinking off${reset}`);
}

const context = input.context_window;
const percent = Math.round(context.used_percentage ?? 0);
const barWidth = 10;
const filled = Math.min(barWidth, Math.round((percent / 100) * barWidth));
const barColor = percent >= 80 ? red : percent >= 50 ? yellow : green;
segments.push(
  `${barColor}${"█".repeat(filled)}${gray}${"░".repeat(barWidth - filled)}${reset} ` +
    `${barColor}${percent}%${reset} ` +
    `${gray}${formatTokens(context.total_input_tokens)}/${formatTokens(context.context_window_size)}${reset}`,
);

console.log(segments.join(separator));
