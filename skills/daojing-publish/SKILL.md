---
name: daojing-publish
description: For 帛书道德经 / 道德经任务 / 继续发 / 补发 / 重新发6-10 / 第N章 / 第N批 requests, do not generate chapter text. Immediately run the fixed Xiaohongshu workflow script or its dry-run mode.
---

# daojing-publish Skill

Use this skill whenever the user asks anything like:

- `道德经任务再跑一次`
- `继续发`
- `补发第二章`
- `重新发6-10`
- `看看是不是发6-10`
- `从第一章开始`
- `发第6到10章`

## Hard rules

- Do not invent chapter text.
- Do not create a substitute content file.
- Do not write a second publishing script.
- Do not switch to a "manual creative writing" mode just because the workflow fails.
- Do not use `read` on `/Users/suojianbin/.openclaw/workspace/projects/帛书道德经/道德经全篇.text` for normal preview/publish requests. The workflow script owns parsing.

The only valid execution entrypoint is:

```bash
bash /Users/suojianbin/.openclaw/workspace/workflows/XHS_daojing_daily.sh
```

The only valid content source is:

```text
/Users/suojianbin/.openclaw/workspace/projects/帛书道德经/道德经全篇.text
```

## Required execution flow

1. Before doing anything else for this workflow, either:

- run the workflow script with `exec`, or
- read this skill and then run the workflow script with `exec`

Do not start by reading the chapter source file.

2. If the user is asking what will be posted, use dry run:

```bash
bash /Users/suojianbin/.openclaw/workspace/workflows/XHS_daojing_daily.sh --dry-run
```

3. If the user asks to publish a specific range, use the workflow flags instead of generating content:

```bash
bash /Users/suojianbin/.openclaw/workspace/workflows/XHS_daojing_daily.sh --start-chapter 1 --end-chapter 5
```

Range examples:

```bash
bash /Users/suojianbin/.openclaw/workspace/workflows/XHS_daojing_daily.sh --dry-run --start-chapter 6 --end-chapter 10
bash /Users/suojianbin/.openclaw/workspace/workflows/XHS_daojing_daily.sh --start-chapter 6 --end-chapter 10
```

4. If the user asks to continue from current progress, run the workflow directly:

```bash
bash /Users/suojianbin/.openclaw/workspace/workflows/XHS_daojing_daily.sh
```

5. If the workflow fails, report which class of failure happened:

- script execution failure
- content parse failure
- Xiaohongshu publish failure
- MCP/tool failure

Never collapse all of these into "没配置好".

## Notes

- Respect the workflow's own progress files such as `.last_chunk` and `.pending_chapters`.
- Respect split posts for over-limit chapters; do not manually truncate them.
- If the user explicitly asks to rewrite the copy, that is a separate task and should not reuse this skill flow.
