# Scheduling — Daily Automated Feed Generation

Set up a daily task that runs the editorial pipeline automatically. The generation should start **1 hour before the user's desired reading time** to allow for research and generation.

Read `agentFeedTime` from `config.json` — this is already set to delivery time minus 1 hour.

---

## OpenClaw

Use the `cron` tool to create a scheduled agent turn:

```json
{
  "schedule": {
    "kind": "cron",
    "expr": "0 7 * * *"
  },
  "payload": {
    "kind": "agentTurn",
    "message": "Generate today's OpenFeed. Follow the editorial pipeline in the openfeed skill: references/editorial-pipeline.md. Repo: owner/repo-name."
  }
}
```

Adjust the cron expression to match `agentFeedTime`. Example: `"0 7 * * *"` = 07:00 daily.

The cron expression uses the agent's configured timezone.

---

## Claude Code

Claude Code has no native scheduling. Use a wrapper script with the system's task scheduler.

Create a generation script:

```bash
#!/usr/bin/env bash
# ~/scripts/openfeed-generate.sh
set -euo pipefail

CLAUDE_CONFIG_DIR=~/.claude claude --print \
  "Generate today's OpenFeed. Follow the editorial pipeline in the openfeed skill: references/editorial-pipeline.md. Repo: owner/repo-name."
```

Then schedule it using launchd (macOS) or cron (Linux) below.

---

## macOS (launchd)

Create a plist at `~/Library/LaunchAgents/com.openfeed.generate.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.openfeed.generate</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>-c</string>
        <string>/Users/USERNAME/scripts/openfeed-generate.sh >> /tmp/openfeed.log 2>&1</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>7</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>/tmp/openfeed-stdout.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/openfeed-stderr.log</string>
</dict>
</plist>
```

Replace `USERNAME` with the actual username. Adjust `Hour` and `Minute` to match `agentFeedTime`.

Load the agent:

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.openfeed.generate.plist
```

To unload:

```bash
launchctl bootout gui/$(id -u)/com.openfeed.generate
```

---

## Linux (cron)

Add a crontab entry:

```bash
crontab -e
```

Add this line (adjust time and paths):

```
0 7 * * * /home/USERNAME/scripts/openfeed-generate.sh >> /tmp/openfeed.log 2>&1
```

Verify with:

```bash
crontab -l
```

---

## Timing Notes

- Feed generation takes 10–30 minutes depending on the number of posts and research depth.
- Start generation at least 1 hour before the user's expected reading time.
- If the agent platform has timeout limits, ensure they accommodate the full pipeline duration.
- If generation fails, the previous day's feed remains available in the app. The user sees stale data, not an error.
