# Onboarding — First-Time Setup

Follow this sequence exactly when a user asks to set up OpenFeed.

## Step 1: Interview the User

Ask these questions. Do not proceed until you have answers for all required fields.

**Required:**
- **Topics** (3–8): What subjects do you want in your daily feed? Get a name and brief description for each. Ask for priority (1–5, where 5 = most important).
- **Feed name**: What should the feed be called? (e.g., "Morning Briefing", "Tech Pulse")
- **Feed emoji**: Pick a single emoji for the feed (e.g., ⚡, 📡, 🧠)
- **Feed size**: How many posts per day?
  - **Small** → 3 posts (quick glance)
  - **Medium** → 5 posts (balanced daily read) — recommend this as default
  - **Large** → 8 posts (deep coverage)
- **Delivery time**: When do you want to read your feed? (HH:MM, 24h format. Default: 09:00)

**Optional:**
- **Tone**: casual / professional / mixed (default: mixed)
- **Existing sources**: Any specific websites, RSS feeds, YouTube channels, or newsletters to always include?

## Step 2: Create the GitHub Repo

Run `scripts/init-repo.sh` with the user's GitHub username and preferences:

```bash
./scripts/init-repo.sh <owner/repo-name> "<feed-name>" "<feed-emoji>"
```

This creates a private repo with `config.json` and an empty `ledger.json`. After it succeeds, open `config.json` and update it with the user's topics, feed size, posts per day, and agent feed time (delivery time minus 1 hour).

Push the updated config:

```bash
B64=$(base64 < /tmp/config.json)
REPO="owner/repo"
SHA=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/contents/config.json" | jq -r '.sha')
curl -s -X PUT -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/contents/config.json" \
  -d "{\"message\":\"Update config with user preferences\",\"content\":\"$B64\",\"sha\":\"$SHA\"}"
```

## Step 3: Guide PAT Creation

Walk the user through creating a fine-grained Personal Access Token:

1. Go to: **Settings → Developer settings → Fine-grained personal access tokens → Generate new token**
   - Direct link: `https://github.com/settings/personal-access-tokens/new`
2. **Token name:** `OpenFeed App`
3. **Expiration:** 1 year (recommend maximum)
4. **Repository access:** Select "Only select repositories" → choose the feed repo
5. **Permissions:** Contents → **Read-only** (this is the only permission needed)
6. Click **Generate token**
7. Tell the user: **Copy the token now — it will not be shown again.**

## Step 4: Connect the iOS App

Give the user these two values to enter in the OpenFeed iOS app's Connect screen:

- **Repository:** `owner/repo-name` (e.g., `jaksm/my-daily-feed`)
- **Token:** the PAT they just generated

Confirm the user has entered both values successfully before proceeding.

## Step 5: Generate First Feed

Run the full editorial pipeline immediately (see [editorial-pipeline.md](editorial-pipeline.md)). Do not wait for the scheduled time — the user wants to see their feed working right now.

After publishing, tell the user to pull-to-refresh in the app. Confirm they can see today's feed.

## Step 6: Set Up Scheduling

Configure daily automated generation. See [scheduling.md](scheduling.md) for platform-specific instructions.

Set the generation time to `agentFeedTime` from config (delivery time minus 1 hour). This gives enough time for research and generation before the user opens the app.

Confirm scheduling is active and tell the user what to expect:
> "Your feed will be generated daily at [time]. Open the app after [delivery time] to see fresh content."
