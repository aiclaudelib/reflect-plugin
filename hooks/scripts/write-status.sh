#!/bin/bash
# Stop hook: reads latest session manifest, determines max severity, writes latest-status.json

set -euo pipefail

# Read stdin JSON from Claude Code hook
INPUT=$(cat)

# Check if stop_hook_active is true — if so, this is a recursive call, exit early
STOP_HOOK_ACTIVE=$(echo "$INPUT" | jq -r '.stop_hook_active // false')
if [ "$STOP_HOOK_ACTIVE" = "true" ]; then
  exit 0
fi

SESSIONS_DIR=".reflect/sessions"
STATUS_FILE=".reflect/latest-status.json"

# Fallback to legacy path if new path doesn't exist
if [ ! -d "$SESSIONS_DIR" ]; then
  SESSIONS_DIR="scripts/deep-analysis/output/intermediate"
fi

# Ensure status file parent directory exists
mkdir -p "$(dirname "$STATUS_FILE")"

# Find latest session directory (sorted by name = sorted by date)
LATEST_SESSION=$(ls -1d "$SESSIONS_DIR"/*/ 2>/dev/null | sort -r | head -1)

if [ -z "$LATEST_SESSION" ]; then
  echo '{"exitCode": 0, "maxSeverity": "none", "stats": {"critical": 0, "high": 0, "medium": 0, "low": 0}}' > "$STATUS_FILE"
  exit 0
fi

MANIFEST="$LATEST_SESSION/manifest.json"

if [ ! -f "$MANIFEST" ]; then
  echo '{"exitCode": 5, "maxSeverity": "failure", "stats": {"critical": 0, "high": 0, "medium": 0, "low": 0}}' > "$STATUS_FILE"
  exit 0
fi

# Read severity stats from manifest
CRITICAL=$(jq -r '.stats.bySeverity.critical // 0' "$MANIFEST")
HIGH=$(jq -r '.stats.bySeverity.high // 0' "$MANIFEST")
MEDIUM=$(jq -r '.stats.bySeverity.medium // 0' "$MANIFEST")
LOW=$(jq -r '.stats.bySeverity.low // 0' "$MANIFEST")

# Determine max severity and exit code
if [ "$CRITICAL" -gt 0 ]; then
  MAX_SEVERITY="critical"
  EXIT_CODE=3
elif [ "$HIGH" -gt 0 ]; then
  MAX_SEVERITY="high"
  EXIT_CODE=1
elif [ "$MEDIUM" -gt 0 ]; then
  MAX_SEVERITY="medium"
  EXIT_CODE=0
elif [ "$LOW" -gt 0 ]; then
  MAX_SEVERITY="low"
  EXIT_CODE=0
else
  MAX_SEVERITY="none"
  EXIT_CODE=0
fi

# Write status file
jq -n \
  --argjson exitCode "$EXIT_CODE" \
  --arg maxSeverity "$MAX_SEVERITY" \
  --argjson critical "$CRITICAL" \
  --argjson high "$HIGH" \
  --argjson medium "$MEDIUM" \
  --argjson low "$LOW" \
  '{exitCode: $exitCode, maxSeverity: $maxSeverity, stats: {critical: $critical, high: $high, medium: $medium, low: $low}}' \
  > "$STATUS_FILE"
