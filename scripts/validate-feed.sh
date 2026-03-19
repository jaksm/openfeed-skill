#!/usr/bin/env bash
# validate-feed.sh — Validate feed JSON against schema
# Usage: ./validate-feed.sh <path-to-feed.json>
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <path-to-feed.json>"
  exit 1
fi

FEED_FILE="$1"
ERRORS=0
WARNINGS=0

error() { echo "ERROR: $1"; ERRORS=$((ERRORS + 1)); }
warn() { echo "WARNING: $1"; WARNINGS=$((WARNINGS + 1)); }

# Check file exists
if [ ! -f "$FEED_FILE" ]; then
  error "File not found: $FEED_FILE"
  exit 1
fi

# Check valid JSON
if ! jq empty "$FEED_FILE" 2>/dev/null; then
  error "Invalid JSON"
  exit 1
fi

# Check date field
DATE=$(jq -r '.date // empty' "$FEED_FILE")
if [ -z "$DATE" ]; then
  error "Missing 'date' field"
elif ! echo "$DATE" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
  error "Invalid date format: $DATE (expected YYYY-MM-DD)"
fi

# Check summary
SUMMARY=$(jq -r '.summary // empty' "$FEED_FILE")
if [ -z "$SUMMARY" ]; then
  error "Missing 'summary' object"
else
  SECTIONS_COUNT=$(jq '.summary.sections | length' "$FEED_FILE")
  if [ "$SECTIONS_COUNT" -eq 0 ]; then
    error "summary.sections is empty"
  elif [ "$SECTIONS_COUNT" -gt 6 ]; then
    error "summary.sections has more than 6 items ($SECTIONS_COUNT)"
  fi

  # Validate section postIds reference valid posts
  SECTION_IDS=$(jq -r '.summary.sections[].postId' "$FEED_FILE" 2>/dev/null)
  POST_IDS=$(jq -r '.posts[].id' "$FEED_FILE" 2>/dev/null)
  for SID in $SECTION_IDS; do
    if ! echo "$POST_IDS" | grep -qx "$SID"; then
      error "summary.sections references non-existent postId: $SID"
    fi
  done
fi

# Check posts array
POSTS_COUNT=$(jq '.posts | length' "$FEED_FILE")
if [ "$POSTS_COUNT" -eq 0 ]; then
  error "posts array is empty"
fi

VALID_TYPES="analysis roundup deep-dive list news"

# Validate each post
for i in $(seq 0 $((POSTS_COUNT - 1))); do
  POST_ID=$(jq -r ".posts[$i].id // empty" "$FEED_FILE")
  PREFIX="posts[$i]"
  [ -n "$POST_ID" ] && PREFIX="posts[$i] ($POST_ID)"

  # Required fields
  if [ -z "$POST_ID" ]; then
    error "$PREFIX: missing 'id'"
  fi

  TYPE=$(jq -r ".posts[$i].type // empty" "$FEED_FILE")
  if [ -z "$TYPE" ]; then
    error "$PREFIX: missing 'type'"
  elif ! echo "$VALID_TYPES" | grep -qw "$TYPE"; then
    error "$PREFIX: invalid type '$TYPE' (must be one of: $VALID_TYPES)"
  fi

  TITLE=$(jq -r ".posts[$i].title // empty" "$FEED_FILE")
  if [ -z "$TITLE" ]; then
    error "$PREFIX: missing 'title'"
  fi

  SNIPPET=$(jq -r ".posts[$i].snippet // empty" "$FEED_FILE")
  if [ -z "$SNIPPET" ]; then
    error "$PREFIX: missing 'snippet'"
  fi

  # Content validation
  BODY=$(jq -r ".posts[$i].content.body // empty" "$FEED_FILE")
  if [ -z "$BODY" ]; then
    error "$PREFIX: missing content.body"
  else
    WORD_COUNT=$(echo "$BODY" | wc -w | tr -d ' ')
    if [ "$WORD_COUNT" -lt 150 ]; then
      warn "$PREFIX: content.body is short ($WORD_COUNT words, recommended 150-400)"
    elif [ "$WORD_COUNT" -gt 400 ]; then
      warn "$PREFIX: content.body is long ($WORD_COUNT words, recommended 150-400)"
    fi
  fi

  # Sources
  SOURCES_COUNT=$(jq ".posts[$i].content.sources | length" "$FEED_FILE" 2>/dev/null || echo 0)
  if [ "$SOURCES_COUNT" -lt 2 ]; then
    error "$PREFIX: content.sources has fewer than 2 entries (minimum 2 required)"
  fi

  # Tags
  TAGS_COUNT=$(jq ".posts[$i].tags | length" "$FEED_FILE" 2>/dev/null || echo 0)
  if [ "$TAGS_COUNT" -eq 0 ]; then
    error "$PREFIX: tags array is empty"
  fi

  # Importance
  IMPORTANCE=$(jq ".posts[$i].importance // empty" "$FEED_FILE")
  if [ -z "$IMPORTANCE" ]; then
    error "$PREFIX: missing 'importance'"
  elif [ "$IMPORTANCE" -lt 1 ] || [ "$IMPORTANCE" -gt 5 ]; then
    error "$PREFIX: importance must be 1-5 (got $IMPORTANCE)"
  fi

  # Roundup items check
  if [ "$TYPE" = "roundup" ]; then
    ITEMS_COUNT=$(jq ".posts[$i].content.items | length" "$FEED_FILE" 2>/dev/null || echo 0)
    if [ "$ITEMS_COUNT" -eq 0 ]; then
      error "$PREFIX: roundup post missing items[] array"
    fi
  fi
done

# Check for duplicate post IDs
DUPES=$(jq -r '.posts[].id' "$FEED_FILE" | sort | uniq -d)
if [ -n "$DUPES" ]; then
  error "Duplicate post IDs: $DUPES"
fi

echo ""
echo "Validation complete: $ERRORS error(s), $WARNINGS warning(s)"

if [ "$ERRORS" -gt 0 ]; then
  exit 1
fi

echo "✅ Feed is valid"
exit 0
