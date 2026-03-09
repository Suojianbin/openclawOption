import { existsSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const pluginDir = dirname(fileURLToPath(import.meta.url));
const workspaceDir = dirname(dirname(dirname(pluginDir)));
const xhsDir = join(workspaceDir, "tools", "xiaohongshu");
const scripts = {
  start: join(xhsDir, "start_xhs_mcp.sh"),
  status: join(xhsDir, "status_xhs_mcp.sh"),
  stop: join(xhsDir, "stop_xhs_mcp.sh"),
  api: join(xhsDir, "xhs_api_client.py"),
};

function ensurePaths() {
  for (const [name, file] of Object.entries(scripts)) {
    if (!existsSync(file)) {
      throw new Error(`missing ${name} script: ${file}`);
    }
  }
}

function run(command: string, args: string[], timeoutMs = 120000) {
  const result = spawnSync(command, args, {
    encoding: "utf8",
    timeout: timeoutMs,
    env: {
      ...process.env,
      PYTHONIOENCODING: "utf-8",
    },
  });
  if (result.error) {
    throw result.error;
  }
  return {
    stdout: (result.stdout || "").trim(),
    stderr: (result.stderr || "").trim(),
    status: result.status ?? 1,
  };
}

function maybeJson(text: string) {
  if (!text) return null;
  try {
    return JSON.parse(text);
  } catch {
    return null;
  }
}

function asTextPayload(payload: unknown, extras: Record<string, unknown> = {}) {
  const text = typeof payload === "string" ? payload : JSON.stringify(payload, null, 2);
  return {
    content: [{ type: "text" as const, text }],
    details: { payload, ...extras },
  };
}

function normalizeAction(params: Record<string, unknown>) {
  const raw =
    typeof params.action === "string" ? params.action.trim().toLowerCase().replace(/-/g, "_") : "";
  if (raw) return raw;
  if (typeof params.query === "string" || typeof params.keyword === "string") return "search";
  if (typeof params.video === "string" && params.video.trim()) return "publish_video";
  if (
    typeof params.title === "string" ||
    typeof params.content === "string" ||
    (Array.isArray(params.images) && params.images.length > 0)
  ) {
    return "publish";
  }
  return "check_login";
}

function stringArray(value: unknown) {
  if (Array.isArray(value)) {
    return value
      .map((item) => (typeof item === "string" ? item.trim() : ""))
      .filter(Boolean);
  }
  if (typeof value === "string" && value.trim()) return [value.trim()];
  return [];
}

function firstString(...values: unknown[]) {
  for (const value of values) {
    if (typeof value === "string" && value.trim()) return value.trim();
  }
  return "";
}

function ensureService() {
  const start = run("bash", [scripts.start], 30000);
  if (start.status !== 0) {
    throw new Error(start.stderr || start.stdout || "failed to start xiaohongshu MCP service");
  }
  const status = run("bash", [scripts.status], 20000);
  if (status.status !== 0) {
    throw new Error(status.stderr || status.stdout || "xiaohongshu MCP endpoint is unreachable");
  }
  return status;
}

function runApi(subcommand: string[], timeoutMs = 120000) {
  const result = run("python3", [scripts.api, ...subcommand], timeoutMs);
  const parsed = maybeJson(result.stdout);
  return {
    parsed,
    stdout: result.stdout,
    stderr: result.stderr,
    status: result.status,
  };
}

export default function register(api: { registerTool: Function }) {
  api.registerTool({
    name: "xiaohongshu",
    label: "Xiaohongshu",
    description:
      "Operate the local Xiaohongshu publishing service. Supports check_login, status, start, stop, search, publish, publish_video, get_login_qrcode, and save_login_qrcode.",
    parameters: {
      type: "object",
      additionalProperties: false,
      properties: {
        action: {
          type: "string",
          description:
            "Action to run. If omitted, defaults to check_login, or infers publish/search from the provided fields.",
          enum: [
            "status",
            "start",
            "stop",
            "check_login",
            "check-login",
            "get_login_qrcode",
            "get-login-qrcode",
            "save_login_qrcode",
            "save-login-qrcode",
            "search",
            "publish",
            "publish_video",
            "publish-video",
          ],
        },
        title: { type: "string" },
        content: { type: "string" },
        images: {
          type: "array",
          items: { type: "string" },
          description: "Absolute image paths for publish.",
        },
        tags: {
          type: "array",
          items: { type: "string" },
        },
        video: {
          type: "string",
          description: "Absolute video path for publish_video.",
        },
        query: { type: "string" },
        keyword: { type: "string" },
        scheduleAt: { type: "string" },
        schedule_at: { type: "string" },
        out: {
          type: "string",
          description: "Output path used by save_login_qrcode.",
        },
        timeoutSeconds: {
          type: "integer",
          minimum: 5,
          maximum: 600,
        },
      },
    },
    async execute(_toolCallId: string, rawParams: Record<string, unknown>) {
      ensurePaths();

      const params = rawParams || {};
      const action = normalizeAction(params);
      const timeoutSeconds =
        typeof params.timeoutSeconds === "number" && Number.isFinite(params.timeoutSeconds)
          ? params.timeoutSeconds
          : 120;
      const timeoutMs = timeoutSeconds * 1000;

      switch (action) {
        case "status": {
          const status = run("bash", [scripts.status], 20000);
          return asTextPayload(
            {
              status: status.status === 0 ? "ok" : "error",
              stdout: status.stdout,
              stderr: status.stderr,
            },
            { action: "status" },
          );
        }
        case "start": {
          const started = ensureService();
          return asTextPayload(
            {
              status: "ok",
              stdout: started.stdout,
              stderr: started.stderr,
            },
            { action: "start" },
          );
        }
        case "stop": {
          const stopped = run("bash", [scripts.stop], 30000);
          return asTextPayload(
            {
              status: stopped.status === 0 ? "ok" : "error",
              stdout: stopped.stdout,
              stderr: stopped.stderr,
            },
            { action: "stop" },
          );
        }
        case "check_login":
        case "check-login": {
          ensureService();
          const out = runApi(["check-login"], timeoutMs);
          return asTextPayload(out.parsed || out.stdout, { action: "check_login", stderr: out.stderr });
        }
        case "get_login_qrcode":
        case "get-login-qrcode": {
          ensureService();
          const out = runApi(["get-login-qrcode"], timeoutMs);
          return asTextPayload(out.parsed || out.stdout, {
            action: "get_login_qrcode",
            stderr: out.stderr,
          });
        }
        case "save_login_qrcode":
        case "save-login-qrcode": {
          ensureService();
          const outPath = firstString(params.out);
          const args = ["save-login-qrcode"];
          if (outPath) args.push("--out", outPath);
          const out = runApi(args, timeoutMs);
          return asTextPayload(out.parsed || out.stdout, {
            action: "save_login_qrcode",
            stderr: out.stderr,
          });
        }
        case "search": {
          ensureService();
          const keyword = firstString(params.query, params.keyword);
          if (!keyword) throw new Error("query is required for search");
          const out = runApi(["search", keyword], timeoutMs);
          return asTextPayload(out.parsed || out.stdout, { action: "search", stderr: out.stderr });
        }
        case "publish": {
          ensureService();
          const title = firstString(params.title);
          const content = firstString(params.content);
          const images = stringArray(params.images);
          const tags = stringArray(params.tags);
          const scheduleAt = firstString(params.scheduleAt, params.schedule_at);
          if (!title) throw new Error("title is required for publish");
          if (!content) throw new Error("content is required for publish");
          if (images.length === 0) throw new Error("images is required for publish");
          const args = [
            "publish",
            "--title",
            title,
            "--content",
            content,
            "--images",
            JSON.stringify(images),
            "--tags",
            JSON.stringify(tags),
          ];
          if (scheduleAt) args.push("--schedule-at", scheduleAt);
          const out = runApi(args, timeoutMs);
          return asTextPayload(out.parsed || out.stdout, { action: "publish", stderr: out.stderr });
        }
        case "publish_video":
        case "publish-video": {
          ensureService();
          const title = firstString(params.title);
          const content = firstString(params.content);
          const video = firstString(params.video);
          const tags = stringArray(params.tags);
          const scheduleAt = firstString(params.scheduleAt, params.schedule_at);
          if (!title) throw new Error("title is required for publish_video");
          if (!content) throw new Error("content is required for publish_video");
          if (!video) throw new Error("video is required for publish_video");
          const args = [
            "publish-video",
            "--title",
            title,
            "--content",
            content,
            "--video",
            video,
            "--tags",
            JSON.stringify(tags),
          ];
          if (scheduleAt) args.push("--schedule-at", scheduleAt);
          const out = runApi(args, timeoutMs);
          return asTextPayload(out.parsed || out.stdout, {
            action: "publish_video",
            stderr: out.stderr,
          });
        }
        default:
          throw new Error(`unsupported action: ${action}`);
      }
    },
  });
}
