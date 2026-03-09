#!/bin/zsh
set -euo pipefail

ROOT="/Users/suojianbin/.openclaw"
WORKSPACE="$ROOT/workspace"

cat > "$ROOT/reminder_daemon.py" <<'PY'
#!/usr/bin/env python3
import runpy
from pathlib import Path

SCRIPT = Path.home() / ".openclaw" / "workspace" / "daemons" / "reminder_daemon.py"

if __name__ == "__main__":
    runpy.run_path(str(SCRIPT), run_name="__main__")
PY

cat > "$ROOT/timeout_alert_daemon.py" <<'PY'
#!/usr/bin/env python3
import runpy
from pathlib import Path

SCRIPT = Path.home() / ".openclaw" / "workspace" / "daemons" / "timeout_alert_daemon.py"

if __name__ == "__main__":
    runpy.run_path(str(SCRIPT), run_name="__main__")
PY

cat > "$ROOT/timeout_alert_poll.py" <<'PY'
#!/usr/bin/env python3
import runpy
from pathlib import Path

SCRIPT = Path.home() / ".openclaw" / "workspace" / "daemons" / "timeout_alert_poll.py"

if __name__ == "__main__":
    runpy.run_path(str(SCRIPT), run_name="__main__")
PY

chmod +x "$ROOT/reminder_daemon.py" "$ROOT/timeout_alert_daemon.py" "$ROOT/timeout_alert_poll.py"
echo "Installed root wrappers from $WORKSPACE"
