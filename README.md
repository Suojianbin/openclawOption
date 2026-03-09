# openclawOption

This repository tracks the user-maintained code in `/Users/suojianbin/.openclaw/workspace`.

Why this repo lives in `workspace`:
- OpenClaw upgrades mainly affect `/Users/suojianbin/.openclaw`
- your workflows, skills, scripts, prompts, and project files live in `workspace`
- keeping Git here avoids upgrade noise in your day-to-day commits

What is versioned:
- custom workflows and scripts
- daemon code under `daemons/`
- project content under `projects/`
- custom skills, prompts, and tool glue code
- media and examples needed by your workflows

What is intentionally ignored:
- tokens, cookies, login state, and local machine paths
- logs, memory, session traces, pid files, caches
- temporary publish progress files such as `.last_chunk`
- local binaries downloaded into tool folders

## Setup on another machine

1. Clone this repo into `/Users/yourname/.openclaw/workspace`.
2. Copy the example files from `examples/` into the parent OpenClaw directory and fill in local values.
3. Run `./bin/install_root_wrappers.sh` to recreate the compatibility scripts in `/Users/yourname/.openclaw/`.
4. Run `./bin/install_timeout_alert_poll_launchagent.sh` to install the timeout alert poller directly from `workspace`.
5. Put your Telegram bot token in `/Users/yourname/.openclaw/secrets/telegram.bot.token`.
6. If needed, update absolute paths inside workflow scripts.

## Git workflow

```bash
cd /Users/suojianbin/.openclaw/workspace
git add -A
git commit -m "Describe the change"
git push origin main
```

Or use the helper:

```bash
/Users/suojianbin/.openclaw/workspace/bin/git_push_workspace.sh "Describe the change"
```
