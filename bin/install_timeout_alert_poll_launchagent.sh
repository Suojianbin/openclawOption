#!/bin/zsh
set -euo pipefail

HOME_DIR="${HOME}"
WORKSPACE_DIR="${HOME_DIR}/.openclaw/workspace"
PLIST="${HOME_DIR}/Library/LaunchAgents/ai.timeout-alert-poll.plist"
UID_VALUE="$(id -u)"

mkdir -p "${HOME_DIR}/Library/LaunchAgents" "${WORKSPACE_DIR}/logs"

cat > "${PLIST}" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>ai.timeout-alert-poll</string>

  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/env</string>
    <string>python3</string>
    <string>${WORKSPACE_DIR}/daemons/timeout_alert_poll.py</string>
  </array>

  <key>RunAtLoad</key>
  <true/>

  <key>StartInterval</key>
  <integer>60</integer>

  <key>WorkingDirectory</key>
  <string>${WORKSPACE_DIR}</string>

  <key>StandardOutPath</key>
  <string>${WORKSPACE_DIR}/logs/timeout_alert_poll.stdout.log</string>

  <key>StandardErrorPath</key>
  <string>${WORKSPACE_DIR}/logs/timeout_alert_poll.stderr.log</string>

  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key>
    <string>${HOME_DIR}</string>
    <key>PATH</key>
    <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
  </dict>
</dict>
</plist>
EOF

launchctl bootout "gui/${UID_VALUE}" "${PLIST}" >/dev/null 2>&1 || true
launchctl bootstrap "gui/${UID_VALUE}" "${PLIST}"
launchctl kickstart -k "gui/${UID_VALUE}/ai.timeout-alert-poll" >/dev/null 2>&1 || true

echo "Installed and reloaded ${PLIST}"
