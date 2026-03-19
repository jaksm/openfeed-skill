#!/usr/bin/env bash
# update-ledger.sh — Merge new entries into ledger and push to repo
# Usage: ./update-ledger.sh <owner/repo> <entries-json-file>
# entries-json-file: JSON array of {title, date, postId, hash}
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "Usage: $0 <owner/repo> <entries-json-file>"
  echo "Example: $0 jaksm/my-feed /tmp/new-entries.json"
  exit 1
fi

REPO="$1"
ENTRIES_FILE="$2"
API_URL="https://api.github.com/repos/$REPO/contents/ledger.json"

if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "ERROR: GITHUB_TOKEN environment variable is not set."
  exit 1
fi

if [ ! -f "$ENTRIES_FILE" ]; then
  echo "ERROR: Entries file not found: $ENTRIES_FILE"
  exit 1
fi

# Validate entries JSON
if ! jq empty "$ENTRIES_FILE" 2>/dev/null; then
  echo "ERROR: Entries file is not valid JSON"
  exit 1
fi

# Fetch current ledger from repo
echo "Fetching current ledger.json..."
RESPONSE=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "$API_URL")

SHA=$(echo "$RESPONSE" | jq -r '.sha // empty')
if [ -z "$SHA" ]; then
  echo "ERROR: Could not fetch ledger.json from repo. Does it exist?"
  exit 1
fi

# Decode current ledger
CURRENT_B64=$(echo "$RESPONSE" | jq -r '.content' | tr -d '\n')
CURRENT_LEDGER=$(echo "$CURRENT_B64" | base64 -d 2>/dev/null || echo "$CURRENT_B64" | base64 -D 2>/dev/null)

# Calculate cutoff date (90 days ago)
if [[ "$(uname)" == "Darwin" ]]; then
  CUTOFF=$(date -v-90d +%Y-%m-%d)
else
  CUTOFF=$(date -d "90 days ago" +%Y-%m-%d)
fi

NOW=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Merge entries, prune old ones, update timestamp
NEW_ENTRIES=$(cat "$ENTRIES_FILE")
UPDATED_LEDGER=$(echo "$CURRENT_LEDGER" | jq \
  --arg cutoff "$CUTOFF" \
  --arg now "$NOW" \
  --argjson new_entries "$NEW_ENTRIES" \
  '{
    entries: ([.entries[] | select(.date >= $cutoff)] + $new_entries),
    lastUpdated: $now
  }')

# Base64 encode
if [[ "$(uname)" == "Darwin" ]]; then
  LEDGER_B64=$(echo -n "$UPDATED_LEDGER" | base64)
else
  LEDGER_B64=$(echo -n "$UPDATED_LEDGER" | base64 -w 0)
fi

# Push updated ledger
echo "Pushing updated ledger.json..."
PUSH_RESPONSE=$(curl -s -X PUT \
  -H "Authorization: token $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "$API_URL" \
  -d "$(jq -n \
    --arg msg "Update ledger" \
    --arg content "$LEDGER_B64" \
    --arg sha "$SHA" \
    '{message: $msg, content: $content, sha: $sha}')")

if echo "$PUSH_RESPONSE" | jq -e '.content.sha' &>/dev/null; then
  ENTRY_COUNT=$(echo "$UPDATED_LEDGER" | jq '.entries | length')
  echo "✅ Ledger updated ($ENTRY_COUNT entries, pruned before $CUTOFF)"
else
  ERROR_MSG=$(echo "$PUSH_RESPONSE" | jq -r '.message // "Unknown error"')
  echo "ERROR: Failed to update ledger. GitHub API response: $ERROR_MSG"
  exit 1
fi
