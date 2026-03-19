#!/usr/bin/env bash
# publish-feed.sh — Push feed JSON to GitHub repo via Contents API
# Usage: ./publish-feed.sh <owner/repo> <YYYY-MM-DD> <feed-file-path>
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "Usage: $0 <owner/repo> <YYYY-MM-DD> <feed-file-path>"
  echo "Example: $0 jaksm/my-feed 2026-03-19 /tmp/feed.json"
  exit 1
fi

REPO="$1"
DATE="$2"
FEED_FILE="$3"
API_URL="https://api.github.com/repos/$REPO/contents/feed/${DATE}.json"

# Validate inputs
if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "ERROR: GITHUB_TOKEN environment variable is not set."
  exit 1
fi

if [ ! -f "$FEED_FILE" ]; then
  echo "ERROR: Feed file not found: $FEED_FILE"
  exit 1
fi

if ! echo "$DATE" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
  echo "ERROR: Invalid date format: $DATE (expected YYYY-MM-DD)"
  exit 1
fi

# Validate JSON
if ! jq empty "$FEED_FILE" 2>/dev/null; then
  echo "ERROR: Feed file is not valid JSON"
  exit 1
fi

# Base64 encode the file
if [[ "$(uname)" == "Darwin" ]]; then
  CONTENT_B64=$(base64 -i "$FEED_FILE")
else
  CONTENT_B64=$(base64 -w 0 "$FEED_FILE")
fi

# Check if file already exists (to get SHA for update)
echo "Checking for existing feed at feed/${DATE}.json..."
EXISTING=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "$API_URL")

SHA=$(echo "$EXISTING" | jq -r '.sha // empty')

# Build request payload
if [ -n "$SHA" ]; then
  echo "Existing file found (SHA: ${SHA:0:7}). Updating..."
  PAYLOAD=$(jq -n \
    --arg msg "Update feed for $DATE" \
    --arg content "$CONTENT_B64" \
    --arg sha "$SHA" \
    '{message: $msg, content: $content, sha: $sha}')
else
  echo "No existing file. Creating..."
  PAYLOAD=$(jq -n \
    --arg msg "Feed for $DATE" \
    --arg content "$CONTENT_B64" \
    '{message: $msg, content: $content}')
fi

# Push to repo
RESPONSE=$(curl -s -X PUT \
  -H "Authorization: token $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "$API_URL" \
  -d "$PAYLOAD")

# Check for errors
if echo "$RESPONSE" | jq -e '.content.sha' &>/dev/null; then
  NEW_SHA=$(echo "$RESPONSE" | jq -r '.content.sha')
  echo "✅ Published feed/${DATE}.json (SHA: ${NEW_SHA:0:7})"
else
  ERROR_MSG=$(echo "$RESPONSE" | jq -r '.message // "Unknown error"')
  echo "ERROR: Failed to publish. GitHub API response: $ERROR_MSG"
  exit 1
fi
