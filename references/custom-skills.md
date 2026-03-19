# Custom Skills — Building Content Source Skills

When no existing skill covers a content source the user needs, build a custom one using the Agent Skills spec.

---

## Prerequisites

Install the **skill-creator** skill:

- **Claude Code:** `/install skill-creator`
- **OpenClaw:** Search and install via the skills registry
- **Manual:** Clone from the skills registry and place in your skills directory

---

## Agent Skills Folder Structure

Every skill follows this structure:

```
skill-name/
├── SKILL.md          # Required — frontmatter + instructions
├── scripts/          # Optional — helper scripts
│   └── fetch.sh
├── references/       # Optional — additional docs
│   └── api-docs.md
└── LICENSE.txt       # Optional but recommended
```

---

## SKILL.md Frontmatter Template

```yaml
---
name: skill-name
description: "One-line description of what this skill does."
license: Apache-2.0
compatibility: "List required tools: curl, jq, python3, etc."
metadata:
  author: your-username
  version: "1.0"
---
```

---

## Example: Building a "hacker-news" Skill

This skill monitors Hacker News top stories and returns structured data for feed posts.

### 1. Create the folder

```bash
mkdir -p hacker-news/scripts
```

### 2. Write SKILL.md

```markdown
---
name: hacker-news
description: "Fetch top stories from Hacker News with comments and metadata."
license: Apache-2.0
compatibility: "Requires curl and jq."
metadata:
  author: jaksm
  version: "1.0"
---

# Hacker News — Content Source Skill

Fetch the current top stories from Hacker News. Returns structured JSON with title, URL, score, comment count, and top comments.

## Usage

Run `scripts/fetch.sh` to get the top 10 stories:

\`\`\`bash
./scripts/fetch.sh [count]
\`\`\`

Default count is 10. Output is JSON array to stdout.

## Output Format

Each story object:
- `id` — HN story ID
- `title` — Story title
- `url` — External URL (or HN URL for Ask HN / Show HN)
- `score` — Upvote count
- `comments` — Comment count
- `topComment` — Highest-scored comment text (if available)
- `time` — Unix timestamp of submission
```

### 3. Write the fetch script

```bash
#!/usr/bin/env bash
# scripts/fetch.sh — Fetch top HN stories
set -euo pipefail

COUNT="${1:-10}"
API="https://hacker-news.firebaseio.com/v0"

# Get top story IDs
IDS=$(curl -s "$API/topstories.json" | jq ".[:$COUNT][]")

echo "["
FIRST=true
for ID in $IDS; do
  $FIRST || echo ","
  FIRST=false
  STORY=$(curl -s "$API/item/$ID.json")
  echo "$STORY" | jq '{
    id: .id,
    title: .title,
    url: (.url // ("https://news.ycombinator.com/item?id=" + (.id|tostring))),
    score: .score,
    comments: .descendants,
    time: .time
  }'
done
echo "]"
```

### 4. Make it executable

```bash
chmod +x hacker-news/scripts/fetch.sh
```

---

## Where to Save Custom Skills

**Project-local** (only available in the current project):
```
.agents/skills/skill-name/SKILL.md
```

**Global** (available across all projects):
```
~/.agents/skills/skill-name/SKILL.md
```

Use project-local for skills specific to one user's feed (e.g., a scraper for their favorite niche site). Use global for general-purpose skills you'll reuse.

---

## Tips

- Keep skills focused. One skill = one source or one capability.
- Always include a fallback in your SKILL.md for when the API is down or rate-limited.
- Use `curl` + `jq` for simple HTTP APIs. Use Python for anything that needs HTML parsing or complex data transformation.
- Test the script manually before relying on it in the pipeline.
- Version your skills. Bump the version in frontmatter when you change behavior.
