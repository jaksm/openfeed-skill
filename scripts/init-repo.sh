#!/usr/bin/env bash
# init-repo.sh — Create private GitHub repo with initial config and ledger
# Usage: ./init-repo.sh <owner/repo-name> <feed-name> <feed-emoji>
set -euo pipefail

# Cross-platform base64 (no line wrapping)
b64encode() {
  if [[ "$OSTYPE" == "darwin"* ]]; then
    base64
  else
    base64 -w 0
  fi
}

if [ $# -lt 3 ]; then
  echo "Usage: $0 <owner/repo-name> <feed-name> <feed-emoji>"
  echo "Example: $0 jaksm/my-daily-feed \"Morning Pulse\" \"⚡\""
  exit 1
fi

REPO="$1"
FEED_NAME="$2"
FEED_EMOJI="$3"
OWNER="${REPO%%/*}"
REPO_NAME="${REPO##*/}"

# Validate gh auth
if ! gh auth status &>/dev/null; then
  echo "ERROR: gh CLI is not authenticated. Run 'gh auth login' first."
  exit 1
fi

# Check if repo already exists
if gh repo view "$REPO" &>/dev/null; then
  echo "ERROR: Repository $REPO already exists."
  exit 1
fi

# Generate UUID for feedId
if command -v uuidgen &>/dev/null; then
  FEED_ID=$(uuidgen | tr '[:upper:]' '[:lower:]')
elif command -v python3 &>/dev/null; then
  FEED_ID=$(python3 -c "import uuid; print(uuid.uuid4())")
else
  echo "ERROR: No UUID generator found. Install uuidgen or python3."
  exit 1
fi

NOW=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Create private repo
echo "Creating private repository: $REPO"
gh repo create "$REPO" --private --description "OpenFeed — AI-curated daily content feed"

# Generate config.json
CONFIG=$(cat <<EOF
{
  "feedId": "$FEED_ID",
  "feedName": "$FEED_NAME",
  "feedEmoji": "$FEED_EMOJI",
  "feedSize": "medium",
  "postsPerDay": 5,
  "agentFeedTime": "07:00",
  "topics": [],
  "createdAt": "$NOW"
}
EOF
)

# Generate ledger.json
LEDGER=$(cat <<EOF
{
  "entries": [],
  "lastUpdated": "$NOW"
}
EOF
)

# Push config.json via Contents API
echo "Pushing config.json..."
CONFIG_B64=$(echo -n "$CONFIG" | b64encode)
gh api "/repos/$REPO/contents/config.json" \
  --method PUT \
  -f message="Initialize feed config" \
  -f content="$CONFIG_B64" \
  --silent

# Push ledger.json via Contents API
echo "Pushing ledger.json..."
LEDGER_B64=$(echo -n "$LEDGER" | b64encode)
gh api "/repos/$REPO/contents/ledger.json" \
  --method PUT \
  -f message="Initialize dedup ledger" \
  -f content="$LEDGER_B64" \
  --silent

# Create feed/ directory with .gitkeep
echo "Creating feed/ directory..."
GITKEEP_B64=$(echo -n "" | b64encode)
gh api "/repos/$REPO/contents/feed/.gitkeep" \
  --method PUT \
  -f message="Create feed directory" \
  -f content="$GITKEEP_B64" \
  --silent

echo ""
echo "✅ Repository created successfully!"
echo "   URL: https://github.com/$REPO"
echo "   Feed ID: $FEED_ID"
echo ""
echo "Next steps:"
echo "  1. Update config.json with the user's topics"
echo "  2. Create a fine-grained PAT scoped to this repo (Contents: read-only)"
echo "  3. Enter repo name and PAT in the OpenFeed iOS app"
