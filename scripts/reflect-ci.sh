#!/bin/bash
set -euo pipefail

claude -p "Run /reflect:analyze --all --auto" --output-format json

STATUS_FILE=".reflect/latest-status.json"
if [ -f "$STATUS_FILE" ]; then
  exit $(jq -r '.exitCode' "$STATUS_FILE")
else
  echo "No status file found" >&2
  exit 5
fi
